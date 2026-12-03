import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/gps/device_power.dart';
import '../../../core/gps/geolocator_location_source.dart';
import '../../../core/gps/location_filter.dart';
import '../../../core/gps/location_fix.dart';
import '../../../core/gps/location_source.dart';
import '../../../core/navigation_engine/geo_math.dart';
import '../../../core/navigation_engine/geo_point.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/database/app_database.dart';
import '../../journeys/data/journey_repository.dart';
import '../../journeys/domain/journey_stop_state.dart';
import '../../journeys/presentation/journey_providers.dart';
import '../../proximity_alerts/domain/proximity_detector.dart';
import '../../proximity_alerts/domain/stop_notifier.dart';
import '../../route_stops/domain/route_bundle.dart';
import '../domain/navigation_tracker.dart';

final locationSourceProvider = Provider<LocationSource>(
  (ref) => const GeolocatorLocationSource(),
);

final devicePowerProvider = Provider<DevicePower>(
  (ref) => const PlatformDevicePower(),
);

/// Location permission, requested when the app opens so the driver sees
/// the prompt before a journey. Refresh it after changing settings.
final locationAccessProvider = FutureProvider.autoDispose<LocationAccess>(
  (ref) => ref.watch(locationSourceProvider).requestAccess(),
);

/// The phone's live position while a map screen is open (no journey).
final livePositionProvider = StreamProvider.autoDispose<LocationFix>((
  ref,
) async* {
  final access = await ref.watch(locationAccessProvider.future);
  if (access != LocationAccess.granted) return;
  yield* ref.watch(locationSourceProvider).fixes();
});

/// The phone's cached position, shown in grey until a live fix arrives.
/// Only checks permission (never prompts), so it can sit beside a screen
/// that asks for it.
final lastKnownPositionProvider = FutureProvider.autoDispose<LocationFix?>((
  ref,
) async {
  final source = ref.watch(locationSourceProvider);
  if (await source.checkAccess() != LocationAccess.granted) return null;
  return source.lastKnown();
});

/// True when Android's battery optimisation leaves the app alone; null
/// when unknown (not Android).
final backgroundAllowedProvider = FutureProvider.autoDispose<bool?>(
  (ref) => ref.watch(devicePowerProvider).isIgnoringBatteryOptimizations(),
);

/// Mock-location apps are accepted only in debug builds, for desk testing.
final allowMockLocationProvider = Provider<bool>((ref) => kDebugMode);

/// Clock, overridable in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

class NavigationViewState {
  const NavigationViewState({
    this.access,
    this.active = false,
    this.snapshot = const NavigationSnapshot(gps: GpsState.searching),
    this.error,
    this.journeyId,
    this.stopStates = const {},
    this.passedMandatoryStopId,
    this.notificationsAllowed,
    this.alert,
    this.batteryRestricted,
  });

  /// True when Android battery optimisation may stop tracking with the
  /// screen off. Null when unknown.
  final bool? batteryRestricted;

  /// Null until checked.
  final LocationAccess? access;
  final bool active;
  final NavigationSnapshot snapshot;
  final String? error;
  final String? journeyId;
  final Map<String, JourneyStopState> stopStates;

  /// A mandatory stop the driver drove past; the screen asks to confirm.
  final String? passedMandatoryStopId;

  /// False when Android notifications are blocked; alerts then appear only
  /// in the app.
  final bool? notificationsAllowed;

  /// Latest alert, shown in the app as well as in the notification shade.
  final InAppAlert? alert;

  /// Upcoming stops that are not completed, skipped or cancelled.
  List<UpcomingStop> get openUpcoming => [
    for (final u in snapshot.upcoming)
      if (!(stopStates[u.stop.id]?.isFinal ?? false)) u,
  ];

  /// The stop the driver is at, waiting for "Complete stop".
  String? get arrivedStopId {
    for (final e in stopStates.entries) {
      if (e.value == JourneyStopState.arrived) return e.key;
    }
    return null;
  }

  NavigationViewState copyWith({
    LocationAccess? access,
    bool? active,
    NavigationSnapshot? snapshot,
    String? error,
    String? journeyId,
    Map<String, JourneyStopState>? stopStates,
    String? passedMandatoryStopId,
    bool clearPassedMandatory = false,
    bool? notificationsAllowed,
    InAppAlert? alert,
    bool? batteryRestricted,
  }) => NavigationViewState(
    batteryRestricted: batteryRestricted ?? this.batteryRestricted,
    access: access ?? this.access,
    active: active ?? this.active,
    snapshot: snapshot ?? this.snapshot,
    error: error,
    journeyId: journeyId ?? this.journeyId,
    stopStates: stopStates ?? this.stopStates,
    passedMandatoryStopId: clearPassedMandatory
        ? null
        : (passedMandatoryStopId ?? this.passedMandatoryStopId),
    notificationsAllowed: notificationsAllowed ?? this.notificationsAllowed,
    alert: alert ?? this.alert,
  );
}

class InAppAlert {
  const InAppAlert(this.serial, this.title, this.body);
  final int serial;
  final String title;
  final String body;
}

/// Follows the driver along one route while the navigation screen is open,
/// records the journey and raises stop alerts. GPS stops when the screen
/// closes; background tracking comes in Phase 8.
final navigationControllerProvider = NotifierProvider.autoDispose
    .family<NavigationController, NavigationViewState, RouteBundle>(
      NavigationController.new,
    );

class NavigationController extends Notifier<NavigationViewState> {
  NavigationController(this.bundle);

  final RouteBundle bundle;
  StreamSubscription<LocationFix>? _sub;
  Timer? _ticker;
  final ProximityDetector _detector = ProximityDetector();
  Map<String, TrackedStop> _tracked = {};
  Future<void> _queue = Future.value();
  int _alertSerial = 0;
  double _travelled = 0;
  GeoPoint? _lastPoint;
  DateTime? _lastSavedAt;
  DateTime? _lastLoggedAt;
  bool _wasOffRoute = false;
  GpsState _lastGps = GpsState.searching;

  @override
  NavigationViewState build() {
    ref.onDispose(_stopTracking);
    return const NavigationViewState();
  }

  LocationSource get _source => ref.read(locationSourceProvider);
  JourneyRepository get _journeys => ref.read(journeyRepositoryProvider);
  StopNotifier get _notifier => ref.read(stopNotifierProvider);
  DateTime _now() => ref.read(clockProvider)();

  /// Asks for location if needed, opens the journey and starts following.
  Future<void> start() async {
    if (bundle.polyline == null) {
      state = state.copyWith(error: 'Route geometry is not supplied yet.');
      return;
    }
    final access = await _source.requestAccess();
    if (!ref.mounted) return;
    state = state.copyWith(access: access);
    if (access != LocationAccess.granted || state.active) return;

    bool allowed;
    try {
      await _notifier.initialize();
      allowed = await _notifier.requestPermission();
    } on Exception {
      allowed = false;
    }

    final journey = await _journeys.startOrResume(bundle, now: _now());
    final rows = await _journeys.stops(journey.id);
    if (!ref.mounted) return;
    _tracked = _trackedStops(rows);
    _travelled = journey.distanceTravelledM;

    final tracker = NavigationTracker(
      bundle,
      filter: LocationFilter(allowMocked: ref.read(allowMockLocationProvider)),
    )..start(_now());
    if (journey.lastChainageM > 0) {
      tracker.engine.resumeAt(journey.lastChainageM);
    }
    state = state.copyWith(
      active: true,
      snapshot: tracker.snapshot,
      journeyId: journey.id,
      stopStates: {for (final t in _tracked.values) t.stopId: t.state},
      notificationsAllowed: allowed,
    );
    unawaited(checkBattery());
    _sub = _source
        .fixes(
          keepRunningInBackground: true,
          notificationTitle: 'Journey active',
          notificationText: bundle.definition.name,
        )
        .listen(
          (fix) {
            if (!ref.mounted) return;
            final snap = tracker.onFix(fix, _now());
            state = state.copyWith(snapshot: snap);
            if (snap.lastRejection == null) _onAcceptedFix(fix, snap);
          },
          onError: (Object e) {
            if (!ref.mounted) return;
            state = state.copyWith(error: 'Location error: $e');
          },
        );
    _ticker = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!ref.mounted) return;
      final snap = tracker.tick(_now());
      if (!identical(snap, state.snapshot)) {
        state = state.copyWith(snapshot: snap);
      }
      _watchGps(snap.gps);
    });
  }

  Map<String, TrackedStop> _trackedStops(List<JourneyStopRow> rows) {
    final byId = {for (final s in bundle.stops) s.id: s};
    final out = <String, TrackedStop>{};
    for (final r in rows) {
      final stop = byId[r.stopId];
      final point = stop?.navigationPoint;
      if (stop == null || point == null) continue;
      out[r.stopId] = TrackedStop(
        stopId: r.stopId,
        sequence: r.sequence,
        chainageMeters: r.stopChainageM,
        point: point,
        state: JourneyStopState.fromDb(r.state),
        mandatory: stop.mandatory,
        notificationEnabled: stop.notificationEnabled,
        notificationRadiusMeters: stop.notificationRadiusMeters,
        arrivalRadiusMeters: stop.arrivalRadiusMeters,
      );
    }
    return out;
  }

  void _onAcceptedFix(LocationFix fix, NavigationSnapshot snap) {
    final progress = snap.progress;
    if (progress == null) return;
    final last = _lastPoint;
    if (last != null) _travelled += GeoMath.haversineMeters(last, fix.point);
    _lastPoint = fix.point;

    if (progress.isOffRoute != _wasOffRoute) {
      _wasOffRoute = progress.isOffRoute;
      if (progress.isOffRoute) {
        _systemAlert(
          'Off route',
          'You are ${progress.crossTrackMeters.round()} m from the route. '
              'Stop alerts pause until you are back on it.',
        );
      }
    }
    _watchGps(snap.gps);

    final journeyId = state.journeyId;
    if (journeyId == null) return;
    final now = _now();
    if (_lastSavedAt == null ||
        now.difference(_lastSavedAt!) >= const Duration(seconds: 10)) {
      _lastSavedAt = now;
      _enqueue(
        () => _journeys.saveProgress(
          journeyId,
          chainageMeters: progress.chainageMeters,
          distanceTravelledMeters: _travelled,
        ),
      );
    }

    if (_lastLoggedAt == null ||
        now.difference(_lastLoggedAt!) >= const Duration(seconds: 5)) {
      _lastLoggedAt = now;
      _enqueue(
        () => _journeys.logPosition(
          journeyId,
          latitude: fix.point.latitude,
          longitude: fix.point.longitude,
          accuracyMeters: fix.accuracyMeters,
          speedMps: fix.speedMps,
          bearingDegrees: fix.headingDegrees,
          chainageMeters: progress.chainageMeters,
          crossTrackMeters: progress.crossTrackMeters,
          recordedAt: fix.time,
        ),
      );
    }

    // Alerts follow the route; while off route they would be guesses.
    if (progress.isOffRoute) return;
    final transitions = _detector.evaluate(
      stops: _tracked.values,
      driverChainage: progress.chainageMeters,
      position: fix.point,
    );
    for (final t in transitions) {
      _enqueue(() => _apply(journeyId, t, fix.accuracyMeters, now));
    }
  }

  Future<void> _apply(
    String journeyId,
    StopTransition t,
    double accuracy,
    DateTime now,
  ) async {
    final stop = bundle.stops.firstWhere((s) => s.id == t.stopId);
    if (t.kind == TransitionKind.passedMandatory) {
      if (ref.mounted) state = state.copyWith(passedMandatoryStopId: t.stopId);
      return;
    }
    final (title, body) = switch (t.kind) {
      TransitionKind.approach => (
        'Upcoming Route Stop',
        '${stop.name} is ${Formatters.distance(t.alongRouteMeters)} ahead '
            'on your route.${_extra(stop.instructions)}',
      ),
      TransitionKind.arrival => (
        'Arrived: ${stop.name}',
        'Tap Complete stop in the app when done.${_extra(stop.instructions)}',
      ),
      _ => ('Stop skipped', '${stop.name} was passed and skipped.'),
    };
    final notify = await _journeys.applyTransition(
      journeyId,
      bundle.definition.routeId,
      t,
      title: title,
      body: body,
      fixAccuracyMeters: accuracy,
      now: now,
    );
    _setStopState(t.stopId, t.to);
    if (!notify) return;
    try {
      await _notifier.showStopAlert(
        id: notificationIdFor('$journeyId/${t.stopId}/${t.kind.name}'),
        title: title,
        body: body,
        payload: jsonEncode({
          'route_id': bundle.definition.routeId,
          'journey_id': journeyId,
          'stop_id': t.stopId,
        }),
      );
    } on Exception {
      // The in-app alert below still reaches the driver.
    }
    if (ref.mounted) {
      state = state.copyWith(alert: InAppAlert(++_alertSerial, title, body));
    }
  }

  static String _extra(String? instructions) =>
      instructions == null || instructions.isEmpty ? '' : ' $instructions';

  void _setStopState(String stopId, JourneyStopState s) {
    final t = _tracked[stopId];
    if (t != null) _tracked[stopId] = t.withState(s);
    if (ref.mounted) {
      state = state.copyWith(stopStates: {...state.stopStates, stopId: s});
    }
  }

  void _watchGps(GpsState gps) {
    if (gps == _lastGps) return;
    _lastGps = gps;
    if (gps == GpsState.weak) {
      _systemAlert(
        'GPS signal lost',
        'Position is not updating. Stop alerts resume when GPS returns.',
      );
    }
  }

  void _systemAlert(String title, String body) {
    _enqueue(() async {
      try {
        await _notifier.showSystemAlert(
          id: notificationIdFor('system/$title'),
          title: title,
          body: body,
        );
      } on Exception {
        // Shown in the app banner anyway.
      }
    });
  }

  void _enqueue(Future<void> Function() job) {
    _queue = _queue.then((_) => job()).catchError((Object e) {
      if (ref.mounted) state = state.copyWith(error: 'Could not save: $e');
    });
  }

  Future<void> completeStop(String stopId) async {
    final id = state.journeyId;
    if (id == null) return;
    if (await _journeys.completeStop(id, stopId, now: _now())) {
      _setStopState(stopId, JourneyStopState.completed);
    }
  }

  Future<void> skipStop(String stopId, {required String reason}) async {
    final id = state.journeyId;
    if (id == null) return;
    if (await _journeys.skipStop(id, stopId, reason: reason, now: _now())) {
      _setStopState(stopId, JourneyStopState.skipped);
    }
    if (ref.mounted && state.passedMandatoryStopId == stopId) {
      state = state.copyWith(clearPassedMandatory: true);
    }
  }

  void dismissPassedMandatory() {
    state = state.copyWith(clearPassedMandatory: true);
  }

  /// Ends the journey: completed at the destination, otherwise cancelled.
  Future<void> end({required bool completed}) async {
    final id = state.journeyId;
    _stopTracking();
    await _queue;
    if (id != null) {
      await _journeys.endJourney(id, completed: completed, now: _now());
    }
    _refreshJourneyLists();
    if (ref.mounted) state = state.copyWith(active: false);
  }

  /// Stops GPS but keeps the journey open, so it resumes next time.
  Future<void> stop() async {
    _stopTracking();
    await _queue;
    _refreshJourneyLists();
    if (ref.mounted) state = state.copyWith(active: false);
  }

  /// Settings key: when Android's background prompt was last shown.
  static const batteryPromptKey = 'battery_prompt_shown_at';

  /// How long to wait before asking again after the driver declined.
  static const batteryPromptInterval = Duration(days: 7);

  /// Battery savers (MIUI included) can stop tracking with the screen off.
  /// Instead of a warning on the journey screen, show Android's own
  /// "let app always run in background" prompt: on the first journey, then
  /// at most once a week while it is still declined.
  Future<void> checkBattery() async {
    final power = ref.read(devicePowerProvider);
    final ignoring = await power.isIgnoringBatteryOptimizations();
    if (!ref.mounted || ignoring == null) return;
    state = state.copyWith(batteryRestricted: !ignoring);
    if (ignoring) return;
    final db = ref.read(appDatabaseProvider);
    final now = _now();
    final last = DateTime.tryParse(await db.setting(batteryPromptKey) ?? '');
    if (last != null && now.difference(last) < batteryPromptInterval) return;
    await db.setSetting(batteryPromptKey, now.toUtc().toIso8601String());
    await power.requestExemption();
  }

  Future<void> openBatterySettings() =>
      ref.read(devicePowerProvider).openBatterySettings();

  Future<void> openSettings() async {
    if (state.access == LocationAccess.serviceDisabled) {
      await _source.openLocationSettings();
    } else {
      await _source.openAppSettings();
    }
  }

  void _refreshJourneyLists() {
    if (!ref.mounted) return;
    ref.invalidate(openJourneyProvider);
    ref.invalidate(journeyHistoryProvider);
  }

  void _stopTracking() {
    _sub?.cancel();
    _sub = null;
    _ticker?.cancel();
    _ticker = null;
  }
}

/// GPS check without a route: permission, accuracy and fix rate.
class GpsCheckState {
  const GpsCheckState({
    this.access,
    this.lastFix,
    this.fixCount = 0,
    this.lastRejection,
  });
  final LocationAccess? access;
  final LocationFix? lastFix;
  final int fixCount;
  final FixRejection? lastRejection;
}

final gpsCheckProvider =
    NotifierProvider.autoDispose<GpsCheckController, GpsCheckState>(
      GpsCheckController.new,
    );

class GpsCheckController extends Notifier<GpsCheckState> {
  StreamSubscription<LocationFix>? _sub;

  @override
  GpsCheckState build() {
    ref.onDispose(() => _sub?.cancel());
    return const GpsCheckState();
  }

  Future<void> start() async {
    final source = ref.read(locationSourceProvider);
    final access = await source.requestAccess();
    if (!ref.mounted) return;
    state = GpsCheckState(access: access);
    if (access != LocationAccess.granted) return;
    await _sub?.cancel();
    final filter = LocationFilter(
      allowMocked: ref.read(allowMockLocationProvider),
    );
    _sub = source.fixes().listen((fix) {
      if (!ref.mounted) return;
      final rejection = filter.check(fix, now: ref.read(clockProvider)());
      state = GpsCheckState(
        access: access,
        lastFix: fix,
        fixCount: state.fixCount + 1,
        lastRejection: rejection,
      );
    });
  }

  Future<void> openSettings() async {
    final source = ref.read(locationSourceProvider);
    if (state.access == LocationAccess.serviceDisabled) {
      await source.openLocationSettings();
    } else {
      await source.openAppSettings();
    }
  }
}
