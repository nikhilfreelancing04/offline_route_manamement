import '../../../core/navigation_engine/geo_point.dart';

/// A road route between waypoints.
class RoadRoute {
  const RoadRoute({
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
  });

  final List<GeoPoint> points;
  final double distanceMeters;
  final double durationSeconds;
}

/// Why no road route could be calculated, in words for the driver.
class RoadRouteException implements Exception {
  const RoadRouteException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Calculates a driving route along roads. Needs internet, so it is used
/// only while creating or editing a route; the result is saved and journeys
/// run offline.
abstract interface class RoadRouter {
  Future<RoadRoute> route(List<GeoPoint> waypoints);
}
