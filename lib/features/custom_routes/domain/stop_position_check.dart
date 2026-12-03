import '../../../core/navigation_engine/geo_point.dart';
import '../../../core/navigation_engine/route_polyline.dart';

/// Where a point the driver tapped sits relative to their route.
class StopPositionCheck {
  const StopPositionCheck({
    required this.distanceFromRouteMeters,
    required this.chainageMeters,
    required this.nearestRoutePoint,
    required this.corridorMeters,
  });

  factory StopPositionCheck.of(
    RoutePolyline route,
    GeoPoint point, {
    required double corridorMeters,
  }) {
    final p = route.project(point);
    return StopPositionCheck(
      distanceFromRouteMeters: p.crossTrackMeters,
      chainageMeters: p.chainageMeters,
      nearestRoutePoint: p.snappedPoint,
      corridorMeters: corridorMeters,
    );
  }

  final double distanceFromRouteMeters;

  /// Metres from the route start.
  final double chainageMeters;
  final GeoPoint nearestRoutePoint;
  final double corridorMeters;

  /// Only stops this close to the route line alert during a journey.
  bool get onRoute => distanceFromRouteMeters <= corridorMeters;
}
