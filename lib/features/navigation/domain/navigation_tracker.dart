import '../../../core/gps/location_filter.dart';
import '../../../core/gps/location_fix.dart';
import '../../../core/navigation_engine/route_progress_engine.dart';
import '../../route_stops/domain/route_bundle.dart';
import '../../route_stops/domain/route_stop.dart';

enum GpsState {
  /// Waiting for the first fix.
  searching,

  /// No usable fix for [NavigationTracker.weakAfter].
  weak,
  good,
}

/// A stop still ahead of the driver, measured along the route.
class UpcomingStop {
  const UpcomingStop(this.stop, this.alongRouteMeters);
  final RouteStop stop;

  /// Road distance from the driver; negative once the driver is just past it.
  final double alongRouteMeters;
}

class NavigationSnapshot {
  const NavigationSnapshot({
    required this.gps,
    this.lastFix,
    this.lastRejection,
    this.progress,
    this.upcoming = const [],
    this.speedMps,
    this.lastRawAccuracyMeters,
    this.lastRawFix,
  });

  final GpsState gps;

  /// The most recent fix, accepted or not, so the map can still show
  /// roughly where the phone is while the GPS is too coarse to follow.
  final LocationFix? lastRawFix;

  /// Accuracy of the most recent fix, accepted or not, so the driver can
  /// see when positions arrive but are too coarse (indoors).
  final double? lastRawAccuracyMeters;

  /// Last fix that passed the filter.
  final LocationFix? lastFix;

  /// Why the most recent fix was dropped, if it was.
  final FixRejection? lastRejection;
  final RouteProgress? progress;

  /// Navigable stops ahead, nearest first.
  final List<UpcomingStop> upcoming;

  /// Shown only when the device reports a trustworthy speed.
  final double? speedMps;

  UpcomingStop? get nextStop => upcoming.isEmpty ? null : upcoming.first;
}

/// Turns raw fixes into route progress. Pure Dart: the controller feeds it
/// fixes and clock ticks.
class NavigationTracker {
  NavigationTracker(
    this.bundle, {
    LocationFilter? filter,
    this.weakAfter = const Duration(seconds: 30),
  }) : filter = filter ?? LocationFilter(),
       engine = RouteProgressEngine(
         bundle.polyline!,
         corridorWidthMeters: bundle.definition.corridorWidthMeters,
         offRouteThresholdMeters: bundle.definition.offRouteThresholdMeters,
       ),
       _startedAt = null;

  final RouteBundle bundle;
  final LocationFilter filter;
  final RouteProgressEngine engine;
  final Duration weakAfter;

  DateTime? _startedAt;
  DateTime? _lastGoodAt;
  NavigationSnapshot _snapshot = const NavigationSnapshot(
    gps: GpsState.searching,
  );

  NavigationSnapshot get snapshot => _snapshot;

  void start(DateTime now) {
    _startedAt = now;
    _lastGoodAt = null;
    filter.reset();
    _snapshot = const NavigationSnapshot(gps: GpsState.searching);
  }

  NavigationSnapshot onFix(LocationFix fix, DateTime now) {
    _startedAt ??= now;
    final rejection = filter.check(fix, now: now);
    if (rejection != null) {
      _snapshot = NavigationSnapshot(
        gps: _gpsState(now),
        lastFix: _snapshot.lastFix,
        lastRejection: rejection,
        progress: _snapshot.progress,
        upcoming: _snapshot.upcoming,
        lastRawAccuracyMeters: fix.accuracyMeters,
        lastRawFix: fix,
      );
      return _snapshot;
    }
    _lastGoodAt = now;
    final progress = engine.update(fix.point, fix.time);
    final trustSpeed =
        fix.accuracyMeters < 20 &&
        fix.speedAccuracyMps != null &&
        fix.speedMps != null;
    _snapshot = NavigationSnapshot(
      gps: GpsState.good,
      lastFix: fix,
      progress: progress,
      upcoming: upcomingStops(progress.chainageMeters),
      speedMps: trustSpeed ? fix.speedMps : null,
      lastRawAccuracyMeters: fix.accuracyMeters,
      lastRawFix: fix,
    );
    return _snapshot;
  }

  /// Call periodically so GPS loss is noticed without new fixes.
  NavigationSnapshot tick(DateTime now) {
    final gps = _gpsState(now);
    if (gps != _snapshot.gps) {
      _snapshot = NavigationSnapshot(
        gps: gps,
        lastFix: _snapshot.lastFix,
        lastRejection: _snapshot.lastRejection,
        progress: _snapshot.progress,
        upcoming: _snapshot.upcoming,
        speedMps: gps == GpsState.good ? _snapshot.speedMps : null,
        lastRawAccuracyMeters: _snapshot.lastRawAccuracyMeters,
        lastRawFix: _snapshot.lastRawFix,
      );
    }
    return _snapshot;
  }

  GpsState _gpsState(DateTime now) {
    final since = _lastGoodAt ?? _startedAt ?? now;
    if (now.difference(since) >= weakAfter) return GpsState.weak;
    return _lastGoodAt == null ? GpsState.searching : GpsState.good;
  }

  /// Verified, located, on-corridor stops not yet behind the driver.
  List<UpcomingStop> upcomingStops(double driverChainage) {
    final result = <UpcomingStop>[];
    for (final stop in bundle.stops) {
      final placement = bundle.placements[stop.id];
      if (placement == null ||
          !placement.onCorridor ||
          !bundle.isStopUsable(stop)) {
        continue;
      }
      final along = placement.chainageMeters - driverChainage;
      if (along < -stop.arrivalRadiusMeters) continue;
      result.add(UpcomingStop(stop, along));
    }
    result.sort((a, b) => a.alongRouteMeters.compareTo(b.alongRouteMeters));
    return result;
  }
}
