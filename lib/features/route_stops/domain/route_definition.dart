import '../../../core/navigation_engine/geo_point.dart';

class NamedPlace {
  const NamedPlace({required this.name, this.location});
  final String name;
  final GeoPoint? location;
}

enum GeometryFormat {
  geojson('geojson');

  const GeometryFormat(this.jsonValue);
  final String jsonValue;

  static final Map<String, GeometryFormat> byJsonValue = {
    for (final v in values) v.jsonValue: v,
  };
}

class GeometryReference {
  const GeometryReference({
    required this.sourceFile,
    required this.format,
    required this.sha256,
  });

  /// Path relative to `assets/data/`.
  final String sourceFile;
  final GeometryFormat format;

  /// Optional checksum of the approved geometry file.
  final String? sha256;
}

/// The static route definition (metadata only; geometry lives in its own
/// file referenced by [geometry]).
class RouteDefinition {
  const RouteDefinition({
    required this.schemaVersion,
    required this.routeId,
    required this.routeVersion,
    required this.name,
    required this.description,
    required this.origin,
    required this.destination,
    required this.geometry,
    required this.declaredDistanceMeters,
    required this.stopsFile,
    required this.mapPackageFile,
    required this.corridorWidthMeters,
    required this.offRouteThresholdMeters,
    required this.approved,
    required this.approvedBy,
    required this.approvedAt,
    this.testMode = false,
    this.testModeNote,
    this.createdByDriver = false,
    double? stopCorridorMeters,
  }) : stopCorridorMeters = stopCorridorMeters ?? corridorWidthMeters;

  final int schemaVersion;
  final String routeId;
  final String routeVersion;
  final String name;
  final String? description;
  final NamedPlace origin;
  final NamedPlace destination;
  final GeometryReference geometry;

  /// Distance stated in the file, used only as a cross-check against the
  /// distance computed from the geometry.
  final double? declaredDistanceMeters;
  final String stopsFile;
  final String? mapPackageFile;
  final double corridorWidthMeters;
  final double offRouteThresholdMeters;

  /// How far a stop may sit from the route line and still be on the route.
  /// Wider than [corridorWidthMeters] because businesses are set back from
  /// the carriageway centre line.
  final double stopCorridorMeters;
  final bool approved;
  final String? approvedBy;
  final DateTime? approvedAt;

  /// Field testing with data that is not company-approved: a route from a
  /// routing service and stops located from a public map. The app shows a
  /// TEST DATA warning throughout and must never ship with this on.
  final bool testMode;
  final String? testModeNote;

  /// Created on this phone by the driver from points picked on the map.
  /// The driver's own choice stands in for company approval.
  final bool createdByDriver;
}
