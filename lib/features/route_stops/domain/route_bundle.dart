import '../../../core/error_handling/config_issue.dart';
import '../../../core/navigation_engine/route_polyline.dart';
import 'route_definition.dart';
import 'route_stop.dart';

/// Where a stop sits on the route line.
class StopPlacement {
  const StopPlacement({
    required this.chainageMeters,
    required this.crossTrackMeters,
    required this.onCorridor,
  });

  /// Metres from the route start.
  final double chainageMeters;

  /// Distance from the stop's navigation point to the route line.
  final double crossTrackMeters;

  /// Whether the stop is within the route's corridor width.
  final bool onCorridor;
}

/// A route with its stops and geometry, loaded and validated together.
class RouteBundle {
  const RouteBundle({
    required this.definition,
    required this.stops,
    required this.stopsVersion,
    required this.polyline,
    required this.placements,
    required this.issues,
  });

  final RouteDefinition definition;

  /// Stops in display order: by confirmed sequence, then by chainage, then
  /// by file order.
  final List<RouteStop> stops;
  final String stopsVersion;

  /// Null until the approved route geometry file is supplied and valid.
  final RoutePolyline? polyline;

  /// Placement per stop id; only stops with coordinates and geometry.
  final Map<String, StopPlacement> placements;
  final List<ConfigIssue> issues;

  bool get hasGeometry => polyline != null;
  bool get hasErrors => issues.any((i) => i.isError);

  /// Route length from geometry; null until geometry exists.
  double? get distanceMeters => polyline?.lengthMeters;

  /// Stops that may drive alerts: verified, located from a public map while
  /// the route is in test mode, or placed by the driver on their own route.
  bool isStopUsable(RouteStop s) =>
      s.navigationPoint != null &&
      (s.isVerified ||
          (definition.testMode &&
              s.verificationStatus == VerificationStatus.mapSourced) ||
          (definition.createdByDriver &&
              s.verificationStatus == VerificationStatus.driverPlaced));

  int get verifiedStopCount => stops.where(isStopUsable).length;

  /// Along-route distance between consecutive placed stops, keyed by the
  /// later stop's id. Only where both stops have placements.
  Map<String, double> get distanceFromPreviousStop {
    final result = <String, double>{};
    StopPlacement? previous;
    for (final s in stops) {
      final p = placements[s.id];
      if (p == null) continue;
      if (previous != null) {
        result[s.id] = p.chainageMeters - previous.chainageMeters;
      }
      previous = p;
    }
    return result;
  }
}
