import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../proximity_alerts/domain/proximity_detector.dart';
import '../../route_stops/domain/route_bundle.dart';
import '../domain/journey_stop_state.dart';

/// Journey persistence: stop states, stop events and the notification log.
/// Every state change and its notification record happen in one
/// transaction, and the unique (journey, stop, type) key on notification
/// events makes a duplicate alert impossible, even after a restart.
class JourneyRepository {
  JourneyRepository(this.db, {math.Random? random})
    : _random = random ?? math.Random.secure();

  final AppDatabase db;
  final math.Random _random;

  String _newId(String prefix, DateTime now) =>
      '${prefix}_${now.microsecondsSinceEpoch.toRadixString(36)}'
      '${_random.nextInt(1 << 30).toRadixString(36)}';

  /// The open journey of [bundle]'s route, or a new one. An open journey of
  /// another route is cancelled first, since only one may be open.
  Future<JourneyRow> startOrResume(RouteBundle bundle, {DateTime? now}) {
    final t = now ?? DateTime.now();
    return db.transaction(() async {
      final open = await db.openJourney();
      if (open != null) {
        if (open.routeId == bundle.definition.routeId &&
            open.routeVersion == bundle.definition.routeVersion &&
            open.stopsVersion == bundle.stopsVersion) {
          if (open.status != JourneyStatus.active) {
            await (db.update(
              db.journeys,
            )..where((j) => j.id.equals(open.id))).write(
              const JourneysCompanion(
                status: Value(JourneyStatus.active),
                pausedAt: Value(null),
              ),
            );
          }
          return (await journey(open.id))!;
        }
        await _end(open.id, JourneyStatus.cancelled, t);
      }

      final id = _newId('journey', t);
      await db
          .into(db.journeys)
          .insert(
            JourneysCompanion.insert(
              id: id,
              routeId: bundle.definition.routeId,
              routeVersion: bundle.definition.routeVersion,
              stopsVersion: bundle.stopsVersion,
              status: JourneyStatus.active,
              startedAt: t,
            ),
          );
      var index = 0;
      for (final stop in bundle.stops) {
        index++;
        final placement = bundle.placements[stop.id];
        if (!bundle.isStopUsable(stop) ||
            placement == null ||
            !placement.onCorridor) {
          continue;
        }
        await db
            .into(db.journeyStops)
            .insert(
              JourneyStopsCompanion.insert(
                journeyId: id,
                stopId: stop.id,
                sequence: stop.sequence ?? index,
                stopChainageM: placement.chainageMeters,
                state: StopState.pending,
                updatedAt: t,
              ),
            );
      }
      return (await journey(id))!;
    });
  }

  /// The journey that is still open (active or paused), if any.
  Future<JourneyRow?> openJourney() => db.openJourney();

  /// Ended and open journeys, newest first.
  Future<List<JourneySummary>> history({int limit = 50}) async {
    final rows =
        await (db.select(db.journeys)
              ..orderBy([(j) => OrderingTerm.desc(j.startedAt)])
              ..limit(limit))
            .get();
    final out = <JourneySummary>[];
    for (final j in rows) {
      final stopRows = await stops(j.id);
      int count(String state) => stopRows.where((s) => s.state == state).length;
      out.add(
        JourneySummary(
          journey: j,
          totalStops: stopRows.length,
          completedStops: count(StopState.completed),
          skippedStops: count(StopState.skipped),
        ),
      );
    }
    return out;
  }

  Future<List<StopEventRow>> stopEvents(String journeyId) =>
      (db.select(db.stopEvents)
            ..where((e) => e.journeyId.equals(journeyId))
            ..orderBy([(e) => OrderingTerm.asc(e.id)]))
          .get();

  Future<List<NotificationEventRow>> notifications(String journeyId) =>
      (db.select(db.notificationEvents)
            ..where((e) => e.journeyId.equals(journeyId))
            ..orderBy([(e) => OrderingTerm.asc(e.createdAt)]))
          .get();

  /// Appends a position to the journey's breadcrumb log.
  Future<void> logPosition(
    String journeyId, {
    required double latitude,
    required double longitude,
    required double accuracyMeters,
    double? speedMps,
    double? bearingDegrees,
    double? chainageMeters,
    double? crossTrackMeters,
    required DateTime recordedAt,
  }) => db
      .into(db.positionLog)
      .insert(
        PositionLogCompanion.insert(
          journeyId: journeyId,
          latitude: latitude,
          longitude: longitude,
          accuracyM: accuracyMeters,
          speedMps: Value(speedMps),
          bearingDeg: Value(bearingDegrees),
          chainageM: Value(chainageMeters),
          crossTrackM: Value(crossTrackMeters),
          recordedAt: recordedAt,
          accepted: true,
        ),
      );

  Future<int> positionCount(String journeyId) async {
    final count = db.positionLog.id.count();
    final q = db.selectOnly(db.positionLog)
      ..addColumns([count])
      ..where(db.positionLog.journeyId.equals(journeyId));
    return (await q.getSingle()).read(count) ?? 0;
  }

  /// Deletes breadcrumbs older than [maxAge]; journeys and stop records are
  /// kept.
  Future<int> pruneOldPositions({
    Duration maxAge = const Duration(days: 30),
    DateTime? now,
  }) => db.prunePositionLog(maxAge, now: now);

  Future<JourneyRow?> journey(String id) =>
      (db.select(db.journeys)..where((j) => j.id.equals(id))).getSingleOrNull();

  Future<List<JourneyStopRow>> stops(String journeyId) =>
      (db.select(db.journeyStops)
            ..where((s) => s.journeyId.equals(journeyId))
            ..orderBy([(s) => OrderingTerm.asc(s.sequence)]))
          .get();

  /// Applies a detected transition. Returns true when a notification should
  /// be posted: the state changed and no event of this type was recorded
  /// for the stop in this journey before.
  Future<bool> applyTransition(
    String journeyId,
    String routeId,
    StopTransition t, {
    required String title,
    required String body,
    double? fixAccuracyMeters,
    DateTime? now,
  }) {
    if (t.kind == TransitionKind.passedMandatory) return Future.value(false);
    final at = now ?? DateTime.now();
    return db.transaction(() async {
      final changed = await _setState(
        journeyId,
        t.stopId,
        from: t.from,
        to: t.to,
        trigger: 'AUTO',
        now: at,
      );
      if (!changed) return false;
      final type = switch (t.kind) {
        TransitionKind.approach => NotificationEventType.approach,
        TransitionKind.arrival => NotificationEventType.arrival,
        _ => null,
      };
      if (type == null) return false;
      return db.tryRecordNotification(
        NotificationEventsCompanion.insert(
          id: _newId('ntf', at),
          journeyId: journeyId,
          routeId: routeId,
          stopId: Value(t.stopId),
          type: type,
          title: title,
          body: body,
          distanceAlongRouteM: Value(t.alongRouteMeters),
          fixAccuracyM: Value(fixAccuracyMeters),
          createdAt: at,
        ),
      );
    });
  }

  /// Driver marks an arrived stop as done.
  Future<bool> completeStop(String journeyId, String stopId, {DateTime? now}) =>
      _setState(
        journeyId,
        stopId,
        from: JourneyStopState.arrived,
        to: JourneyStopState.completed,
        trigger: 'DRIVER',
        now: now ?? DateTime.now(),
      );

  /// Driver skips a stop that is not final yet.
  Future<bool> skipStop(
    String journeyId,
    String stopId, {
    required String reason,
    DateTime? now,
  }) async {
    final row =
        await (db.select(db.journeyStops)..where(
              (s) => s.journeyId.equals(journeyId) & s.stopId.equals(stopId),
            ))
            .getSingleOrNull();
    if (row == null) return false;
    final from = JourneyStopState.fromDb(row.state);
    if (from.isFinal) return false;
    return _setState(
      journeyId,
      stopId,
      from: from,
      to: JourneyStopState.skipped,
      trigger: 'DRIVER',
      now: now ?? DateTime.now(),
      skippedReason: reason,
    );
  }

  Future<void> saveProgress(
    String journeyId, {
    required double chainageMeters,
    required double distanceTravelledMeters,
  }) => (db.update(db.journeys)..where((j) => j.id.equals(journeyId))).write(
    JourneysCompanion(
      lastChainageM: Value(chainageMeters),
      distanceTravelledM: Value(distanceTravelledMeters),
    ),
  );

  /// Ends a journey; stops not yet final become CANCELLED.
  Future<void> endJourney(
    String journeyId, {
    required bool completed,
    DateTime? now,
  }) => db.transaction(
    () => _end(
      journeyId,
      completed ? JourneyStatus.completed : JourneyStatus.cancelled,
      now ?? DateTime.now(),
    ),
  );

  Future<void> _end(String journeyId, String status, DateTime now) async {
    for (final s in await stops(journeyId)) {
      final state = JourneyStopState.fromDb(s.state);
      if (state.isFinal) continue;
      await _setState(
        journeyId,
        s.stopId,
        from: state,
        to: JourneyStopState.cancelled,
        trigger: 'AUTO',
        now: now,
      );
    }
    await (db.update(db.journeys)..where((j) => j.id.equals(journeyId))).write(
      JourneysCompanion(status: Value(status), endedAt: Value(now)),
    );
  }

  Future<bool> _setState(
    String journeyId,
    String stopId, {
    required JourneyStopState from,
    required JourneyStopState to,
    required String trigger,
    required DateTime now,
    String? skippedReason,
  }) async {
    final updated =
        await (db.update(db.journeyStops)..where(
              (s) =>
                  s.journeyId.equals(journeyId) &
                  s.stopId.equals(stopId) &
                  s.state.equals(from.dbValue),
            ))
            .write(
              JourneyStopsCompanion(
                state: Value(to.dbValue),
                updatedAt: Value(now),
                notifiedAt: to == JourneyStopState.notified
                    ? Value(now)
                    : const Value.absent(),
                arrivedAt: to == JourneyStopState.arrived
                    ? Value(now)
                    : const Value.absent(),
                completedAt: to == JourneyStopState.completed
                    ? Value(now)
                    : const Value.absent(),
                skippedReason: skippedReason == null
                    ? const Value.absent()
                    : Value(skippedReason),
              ),
            );
    if (updated == 0) return false;
    await db
        .into(db.stopEvents)
        .insert(
          StopEventsCompanion.insert(
            journeyId: journeyId,
            stopId: stopId,
            fromState: from.dbValue,
            toState: to.dbValue,
            trigger: trigger,
            createdAt: now,
          ),
        );
    return true;
  }
}

class JourneySummary {
  const JourneySummary({
    required this.journey,
    required this.totalStops,
    required this.completedStops,
    required this.skippedStops,
  });
  final JourneyRow journey;
  final int totalStops;
  final int completedStops;
  final int skippedStops;
}
