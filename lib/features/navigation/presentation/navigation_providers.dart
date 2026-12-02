import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/gps/geolocator_location_source.dart';
import '../../../core/gps/location_filter.dart';
import '../../../core/gps/location_fix.dart';
import '../../../core/gps/location_source.dart';
import '../../route_stops/domain/route_bundle.dart';
import '../domain/navigation_tracker.dart';

final locationSourceProvider = Provider<LocationSource>(
  (ref) => const GeolocatorLocationSource(),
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
  });

  /// Null until checked.
  final LocationAccess? access;
  final bool active;
  final NavigationSnapshot snapshot;
  final String? error;

  NavigationViewState copyWith({
    LocationAccess? access,
    bool? active,
    NavigationSnapshot? snapshot,
    String? error,
  }) => NavigationViewState(
    access: access ?? this.access,
    active: active ?? this.active,
    snapshot: snapshot ?? this.snapshot,
    error: error,
  );
}

/// Follows the driver along one route while the navigation screen is open.
/// GPS stops when the screen closes; background tracking comes in Phase 8.
final navigationControllerProvider = NotifierProvider.autoDispose
    .family<NavigationController, NavigationViewState, RouteBundle>(
      NavigationController.new,
    );

class NavigationController extends Notifier<NavigationViewState> {
  NavigationController(this.bundle);

  final RouteBundle bundle;
  StreamSubscription<LocationFix>? _sub;
  Timer? _ticker;

  @override
  NavigationViewState build() {
    ref.onDispose(_stopTracking);
    return const NavigationViewState();
  }

  LocationSource get _source => ref.read(locationSourceProvider);
  DateTime _now() => ref.read(clockProvider)();

  /// Asks for location if needed and starts following the route.
  Future<void> start() async {
    if (bundle.polyline == null) {
      state = state.copyWith(error: 'Route geometry is not supplied yet.');
      return;
    }
    final access = await _source.requestAccess();
    if (!ref.mounted) return;
    state = state.copyWith(access: access);
    if (access != LocationAccess.granted || state.active) return;

    final tracker = NavigationTracker(
      bundle,
      filter: LocationFilter(allowMocked: ref.read(allowMockLocationProvider)),
    )..start(_now());
    state = state.copyWith(active: true, snapshot: tracker.snapshot);
    _sub = _source.fixes().listen(
      (fix) {
        if (!ref.mounted) return;
        state = state.copyWith(snapshot: tracker.onFix(fix, _now()));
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
    });
  }

  Future<void> stop() async {
    _stopTracking();
    state = state.copyWith(active: false);
  }

  Future<void> openSettings() async {
    if (state.access == LocationAccess.serviceDisabled) {
      await _source.openLocationSettings();
    } else {
      await _source.openAppSettings();
    }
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
