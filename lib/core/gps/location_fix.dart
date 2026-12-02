import '../navigation_engine/geo_point.dart';

/// One position reported by the device.
class LocationFix {
  const LocationFix({
    required this.point,
    required this.time,
    required this.accuracyMeters,
    this.speedMps,
    this.speedAccuracyMps,
    this.headingDegrees,
    this.isMocked = false,
  });

  final GeoPoint point;
  final DateTime time;

  /// Horizontal accuracy radius (68%).
  final double accuracyMeters;
  final double? speedMps;
  final double? speedAccuracyMps;
  final double? headingDegrees;

  /// True when Android reports the fix as coming from a mock provider.
  final bool isMocked;
}

/// Whether the app may read the location.
enum LocationAccess {
  granted,
  denied,

  /// Denied with "don't ask again"; only the system settings can change it.
  deniedForever,

  /// Only approximate location was allowed (Android 12+); route following
  /// needs precise location.
  approximateOnly,

  /// The phone's location setting is off.
  serviceDisabled,
}
