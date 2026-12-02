import 'package:driver_navigation_app/core/database/app_database.dart';
import 'package:driver_navigation_app/features/journeys/data/journey_repository.dart';
import 'package:driver_navigation_app/features/journeys/domain/journey_stop_state.dart';
import 'package:driver_navigation_app/features/proximity_alerts/domain/proximity_detector.dart';
import 'package:driver_navigation_app/features/route_stops/domain/route_bundle.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/synthetic_geometry.dart';
import '../route_stops/route_repository_test.dart' show load, stopJson;

StopTransition approach(String id) => StopTransition(
  stopId: id,
  from: JourneyStopState.pending,
  to: JourneyStopState.notified,
  kind: TransitionKind.approach,
  alongRouteMeters: 975,
);

void main() {
  late AppDatabase db;
  late JourneyRepository repo;
  late RouteBundle bundle;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = JourneyRepository(db);
    bundle = await load(
      geometry: straightNorth(),
      stops: [
        stopJson('a', at: offset(3000, 20), sequence: 1),
        stopJson('b', at: offset(6000, 20), sequence: 2),
        stopJson('unverified', at: offset(4000, 20), verified: false),
      ],
    );
  });
  tearDown(() => db.close());

  test('starts a journey with only navigable stops, then resumes it', () async {
    final j = await repo.startOrResume(bundle);
    expect(j.status, JourneyStatus.active);
    final stops = await repo.stops(j.id);
    expect(stops.map((s) => s.stopId), ['a', 'b']);
    expect(stops.every((s) => s.state == StopState.pending), isTrue);

    final again = await repo.startOrResume(bundle);
    expect(again.id, j.id);
  });

  test('an approach alert is recorded once, even if detected again', () async {
    final j = await repo.startOrResume(bundle);
    Future<bool> apply() => repo.applyTransition(
      j.id,
      'synthetic',
      approach('a'),
      title: 't',
      body: 'b',
    );
    expect(await apply(), isTrue);
    expect(await apply(), isFalse, reason: 'state already NOTIFIED');

    // Even if the stop state were reset, the unique key blocks a repeat.
    await db.customStatement(
      "UPDATE journey_stops SET state = 'PENDING' WHERE stop_id = 'a'",
    );
    expect(await apply(), isFalse, reason: 'notification already logged');

    final events = await db.select(db.notificationEvents).get();
    expect(events, hasLength(1));
    final log = await db.select(db.stopEvents).get();
    expect(log.first.fromState, StopState.pending);
    expect(log.first.trigger, 'AUTO');
  });

  test('complete, skip and end journey', () async {
    final j = await repo.startOrResume(bundle);
    await repo.applyTransition(
      j.id,
      'synthetic',
      const StopTransition(
        stopId: 'a',
        from: JourneyStopState.pending,
        to: JourneyStopState.arrived,
        kind: TransitionKind.arrival,
        alongRouteMeters: 10,
      ),
      title: 't',
      body: 'b',
    );
    expect(await repo.completeStop(j.id, 'a'), isTrue);
    expect(await repo.completeStop(j.id, 'a'), isFalse);

    await repo.endJourney(j.id, completed: false);
    final ended = await repo.journey(j.id);
    expect(ended!.status, JourneyStatus.cancelled);
    expect(ended.endedAt, isNotNull);
    final states = {for (final s in await repo.stops(j.id)) s.stopId: s.state};
    expect(states, {'a': StopState.completed, 'b': StopState.cancelled});

    // A new journey can start after the old one ended.
    final next = await repo.startOrResume(bundle);
    expect(next.id, isNot(j.id));
  });

  test('driver skip records the reason', () async {
    final j = await repo.startOrResume(bundle);
    expect(await repo.skipStop(j.id, 'b', reason: 'closed'), isTrue);
    final b = (await repo.stops(j.id)).firstWhere((s) => s.stopId == 'b');
    expect(b.state, StopState.skipped);
    expect(b.skippedReason, 'closed');
  });

  test('saves progress for resuming', () async {
    final j = await repo.startOrResume(bundle);
    await repo.saveProgress(
      j.id,
      chainageMeters: 1234,
      distanceTravelledMeters: 1300,
    );
    final again = await repo.startOrResume(bundle);
    expect(again.lastChainageM, 1234);
    expect(again.distanceTravelledM, 1300);
  });

  test('history lists journeys newest first with stop counts', () async {
    final first = await repo.startOrResume(
      bundle,
      now: DateTime.utc(2026, 1, 1, 8),
    );
    await repo.skipStop(first.id, 'a', reason: 'closed');
    await repo.endJourney(first.id, completed: true);
    final second = await repo.startOrResume(
      bundle,
      now: DateTime.utc(2026, 1, 2, 8),
    );

    final h = await repo.history();
    expect(h.map((s) => s.journey.id), [second.id, first.id]);
    expect(h.last.totalStops, 2);
    expect(h.last.skippedStops, 1);
    expect(h.last.journey.status, JourneyStatus.completed);
    expect((await repo.openJourney())!.id, second.id);
  });

  test('logs positions and prunes old ones', () async {
    final j = await repo.startOrResume(bundle);
    final now = DateTime.utc(2026, 3, 1);
    for (final age in [40, 10, 1]) {
      await repo.logPosition(
        j.id,
        latitude: synthLat,
        longitude: synthLng,
        accuracyMeters: 5,
        recordedAt: now.subtract(Duration(days: age)),
      );
    }
    expect(await repo.positionCount(j.id), 3);
    expect(await repo.pruneOldPositions(now: now), 1);
    expect(await repo.positionCount(j.id), 2);
  });
}
