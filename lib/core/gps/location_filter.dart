import '../navigation_engine/geo_math.dart';
import 'location_fix.dart';

enum FixRejection { inaccurate, stale, impossibleJump, mocked }

/// Drops fixes that would mislead route progress or stop alerts.
class LocationFilter {
  LocationFilter({
    this.maxAccuracyMeters = 50,
    this.maxAge = const Duration(seconds: 10),
    this.maxSpeedMps = 50,
    this.allowMocked = false,
  });

  final double maxAccuracyMeters;
  final Duration maxAge;

  /// 50 m/s is 180 km/h, faster than any vehicle on the route.
  final double maxSpeedMps;
  final bool allowMocked;

  LocationFix? _last;
  LocationFix? get lastAccepted => _last;

  /// Returns null when [fix] is accepted, else why it was rejected.
  FixRejection? check(LocationFix fix, {required DateTime now}) {
    if (fix.isMocked && !allowMocked) return FixRejection.mocked;
    if (fix.accuracyMeters > maxAccuracyMeters) return FixRejection.inaccurate;
    if (now.difference(fix.time) > maxAge) return FixRejection.stale;
    final last = _last;
    if (last != null) {
      final seconds = fix.time.difference(last.time).inMilliseconds / 1000;
      if (seconds <= 0) return FixRejection.stale;
      final meters = GeoMath.haversineMeters(last.point, fix.point);
      // Allow for both fixes' error before calling the jump impossible.
      final slack = fix.accuracyMeters + last.accuracyMeters;
      if (meters - slack > maxSpeedMps * seconds) {
        return FixRejection.impossibleJump;
      }
    }
    _last = fix;
    return null;
  }

  void reset() => _last = null;
}
