import 'dart:convert';

import '../../../core/map/map_config.dart';
import '../../route_stops/domain/route_stop.dart';
import '../domain/custom_route_draft.dart';

/// Presents a driver's route as the same JSON files that bundled routes use,
/// so one parser and validator checks both and nothing downstream needs to
/// know where a route came from.
abstract final class CustomRouteFiles {
  static const String prefix = 'custom/';

  static String routeFile(String routeId) => '$prefix$routeId/route.json';
  static String stopsFile(String routeId) => '$prefix$routeId/stops.json';
  static String geometryFile(String routeId) => '$prefix$routeId/route.geojson';
  static String mapPackageFile(String routeId) => '$prefix$routeId/map.json';

  /// Corridor values match the bundled route's.
  static const double corridorWidthMeters = 60;
  static const double offRouteThresholdMeters = 75;
  static const double stopCorridorMeters = 150;

  /// The route id and file kind for a path under [prefix], or null.
  static ({String routeId, String file})? parsePath(String path) {
    if (!path.startsWith(prefix)) return null;
    final rest = path.substring(prefix.length);
    final slash = rest.indexOf('/');
    if (slash <= 0) return null;
    return (routeId: rest.substring(0, slash), file: rest.substring(slash + 1));
  }

  static String routeJson(CustomRouteDraft d) => _encode({
    'schema_version': 1,
    'route_id': d.routeId,
    'route_version': 'driver-${d.revision}',
    'name': d.name,
    'description': d.via.isEmpty
        ? 'Created on this phone'
        : 'Created on this phone, via ${d.via.length} point(s)',
    'origin': d.start.toJson(),
    'destination': d.destination.toJson(),
    'geometry': {
      'source_file': geometryFile(d.routeId),
      'source_format': 'geojson',
      'coordinate_order': 'lon_lat',
      'sha256': null,
    },
    'distance_meters': null,
    'stops_file': stopsFile(d.routeId),
    'map_package_file': mapPackageFile(d.routeId),
    'corridor_width_meters': corridorWidthMeters,
    'off_route_threshold_meters': offRouteThresholdMeters,
    'stop_corridor_meters': stopCorridorMeters,
    'approved': false,
    'approved_by': null,
    'approved_at': null,
    'created_by_driver': true,
  });

  static String stopsJson(CustomRouteDraft d) => _encode({
    'schema_version': 1,
    'route_id': d.routeId,
    'stops_version': 'driver-${d.revision}',
    'stops': [
      for (final s in d.stops)
        {
          'id': s.id,
          'name': s.name,
          'category': s.category.jsonValue,
          'latitude': s.point.latitude,
          'longitude': s.point.longitude,
          'address': null,
          'description': 'Placed on the map by the driver',
          // Order comes from the position along the route.
          'sequence': null,
          'notification_enabled': s.notificationEnabled,
          'notification_radius_meters': s.notificationRadiusMeters,
          'arrival_radius_meters': s.arrivalRadiusMeters,
          'mandatory': s.mandatory,
          'instructions': s.instructions,
          'verification_status': VerificationStatus.driverPlaced.jsonValue,
          'verified_by': null,
          'verified_at': null,
        },
    ],
  });

  /// Same zoom bands and limits as the bundled route's map package. The
  /// revision makes an earlier download show as out of date after an edit.
  static String mapPackageJson(CustomRouteDraft d) => _encode({
    'schema_version': 1,
    'route_id': d.routeId,
    'package_version': 'driver-${d.revision}',
    'style_url': MapConfig.styleUrl,
    'overview': {'min_zoom': 6, 'max_zoom': 10, 'buffer_meters': 5000},
    'corridor': {
      'min_zoom': 11,
      'max_zoom': 14,
      'buffer_meters': 1500,
      'chunk_length_meters': 10000,
    },
    'limits': {
      'max_tiles_per_region': 1000,
      'estimated_bytes_per_tile': 40000,
      'max_parallel_requests': 4,
    },
  });

  static String _encode(Map<String, dynamic> json) => jsonEncode(json);
}
