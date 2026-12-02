// SYNTHETIC test geometry. These points are arbitrary positions chosen for
// arithmetic convenience. They are NOT the Baner–Khed Shivapur route or any
// real stop, and must never be copied into assets/data.
import 'dart:math' as math;

import 'package:driver_navigation_app/core/navigation_engine/geo_math.dart';
import 'package:driver_navigation_app/core/navigation_engine/geo_point.dart';

const double synthLat = 20.0;
const double synthLng = 78.0;

/// Metres per degree of latitude on the mean-radius sphere.
final double metersPerDegLat = GeoMath.earthRadiusMeters * math.pi / 180;

/// Point offset from the synthetic origin by [north]/[east] metres.
GeoPoint offset(double north, double east) {
  final dLat = north / metersPerDegLat;
  final dLng = east / (metersPerDegLat * math.cos(synthLat * math.pi / 180));
  return GeoPoint(synthLat + dLat, synthLng + dLng);
}

/// A straight 10 km line heading north.
List<GeoPoint> straightNorth({
  double lengthMeters = 10000,
  int segments = 10,
}) => [
  for (var i = 0; i <= segments; i++) offset(lengthMeters * i / segments, 0),
];

/// A divided-road style U-turn: 5 km north, 40 m east, 5 km south.
/// The two legs run 40 m apart like opposite carriageways.
List<GeoPoint> uTurn() => [
  offset(0, 0),
  offset(5000, 0),
  offset(5000, 40),
  offset(0, 40),
];
