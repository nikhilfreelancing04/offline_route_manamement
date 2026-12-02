import 'dart:math' as math;

import 'geo_point.dart';

/// Geodesy helpers. Distances in metres.
class GeoMath {
  const GeoMath._();

  /// Mean Earth radius (IUGG), metres.
  static const double earthRadiusMeters = 6371008.8;

  static double toRadians(double degrees) => degrees * math.pi / 180.0;

  /// Great-circle distance using the haversine formula.
  static double haversineMeters(GeoPoint a, GeoPoint b) {
    final lat1 = toRadians(a.latitude);
    final lat2 = toRadians(b.latitude);
    final dLat = lat2 - lat1;
    final dLon = toRadians(b.longitude - a.longitude);
    final h =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(dLon / 2), 2);
    return 2 * earthRadiusMeters * math.asin(math.min(1.0, math.sqrt(h)));
  }

  /// Initial bearing from [a] to [b] in degrees, 0..360.
  static double bearingDegrees(GeoPoint a, GeoPoint b) {
    final lat1 = toRadians(a.latitude);
    final lat2 = toRadians(b.latitude);
    final dLon = toRadians(b.longitude - a.longitude);
    final y = math.sin(dLon) * math.cos(lat2);
    final x =
        math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
    final deg = math.atan2(y, x) * 180.0 / math.pi;
    return (deg + 360.0) % 360.0;
  }
}
