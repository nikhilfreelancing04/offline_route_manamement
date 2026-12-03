import 'dart:convert';

import '../../../core/error_handling/config_issue.dart';
import '../domain/route_definition.dart';
import '../domain/route_stop.dart';
import 'json_field_reader.dart';

/// Schema versions this build understands.
const int supportedRouteSchemaVersion = 1;
const int supportedStopsSchemaVersion = 1;

/// Outcome of parsing one file: the value when usable, plus every issue.
class ParseResult<T> {
  const ParseResult(this.value, this.issues);
  final T? value;
  final List<ConfigIssue> issues;
  bool get hasErrors => issues.any((i) => i.isError);
}

class RouteIndex {
  const RouteIndex(this.routeFiles);
  final List<String> routeFiles;
}

class StopsFile {
  const StopsFile({
    required this.schemaVersion,
    required this.routeId,
    required this.stopsVersion,
    required this.stops,
  });
  final int schemaVersion;
  final String routeId;
  final String stopsVersion;
  final List<RouteStop> stops;
}

/// Parses the static JSON configuration. Never throws for bad content: all
/// problems are returned as [ConfigIssue]s with file and JSON path.
class RouteConfigParser {
  const RouteConfigParser();

  ParseResult<RouteIndex> parseIndex(String source, {required String file}) {
    final root = _decode(source, file);
    if (root.value == null) return ParseResult(null, root.issues);
    final r = JsonFieldReader(root.value!, file: file);
    _checkSchema(r, supportedRouteSchemaVersion);
    final routes = r.json['routes'];
    final files = <String>[];
    if (routes is List && routes.every((e) => e is String)) {
      files.addAll(routes.cast<String>());
      if (files.isEmpty) r.error('routes', 'must list at least one route file');
    } else {
      r.error('routes', 'must be an array of file paths');
    }
    return _result(RouteIndex(files), r);
  }

  ParseResult<RouteDefinition> parseRoute(
    String source, {
    required String file,
  }) {
    final root = _decode(source, file);
    if (root.value == null) return ParseResult(null, root.issues);
    final r = JsonFieldReader(root.value!, file: file);
    final schema = _checkSchema(r, supportedRouteSchemaVersion);

    NamedPlace place(String key) {
      final o = r.object(key);
      if (o == null) return const NamedPlace(name: '');
      return NamedPlace(
        name: o.requiredString('name'),
        location: o.optionalLatLng(),
      );
    }

    final g = r.object('geometry');
    final geometry = GeometryReference(
      sourceFile: g?.requiredString('source_file') ?? '',
      format:
          g?.enumValue('source_format', GeometryFormat.byJsonValue) ??
          GeometryFormat.geojson,
      sha256: g?.optionalString('sha256'),
    );
    if (g != null) {
      final order = g.optionalString('coordinate_order');
      if (order != null && order != 'lon_lat') {
        g.error(
          'coordinate_order',
          'must be "lon_lat" (GeoJSON order); convert the file first',
        );
      }
    }

    final route = RouteDefinition(
      schemaVersion: schema,
      routeId: r.requiredString('route_id'),
      routeVersion: r.requiredString('route_version'),
      name: r.requiredString('name'),
      description: r.optionalString('description'),
      origin: place('origin'),
      destination: place('destination'),
      geometry: geometry,
      declaredDistanceMeters: r.optionalDouble('distance_meters'),
      stopsFile: r.requiredString('stops_file'),
      mapPackageFile: r.optionalString('map_package_file'),
      corridorWidthMeters: r.doubleOr('corridor_width_meters', 60),
      offRouteThresholdMeters: r.doubleOr('off_route_threshold_meters', 75),
      approved: r.boolOr('approved', false),
      approvedBy: r.optionalString('approved_by'),
      approvedAt: r.optionalDateTime('approved_at'),
      testMode: r.boolOr('test_mode', false),
      testModeNote: r.optionalString('test_mode_note'),
      createdByDriver: r.boolOr('created_by_driver', false),
      stopCorridorMeters: r.optionalDouble('stop_corridor_meters'),
    );
    return _result(route, r);
  }

  ParseResult<StopsFile> parseStops(String source, {required String file}) {
    final root = _decode(source, file);
    if (root.value == null) return ParseResult(null, root.issues);
    final r = JsonFieldReader(root.value!, file: file);
    final schema = _checkSchema(r, supportedStopsSchemaVersion);

    final d = r.object('defaults', required: false);
    final defNotify = d?.doubleOr('notification_radius_meters', 1000) ?? 1000;
    final defArrive = d?.doubleOr('arrival_radius_meters', 100) ?? 100;
    final defEnabled = d?.boolOr('notification_enabled', true) ?? true;

    final stops = <RouteStop>[];
    for (final s in r.objectList('stops')) {
      final access = s.object('access_point', required: false);
      stops.add(
        RouteStop(
          id: s.requiredString('id'),
          name: s.requiredString('name'),
          category: s.enumValue('category', StopCategory.byJsonValue),
          location: s.optionalLatLng(),
          accessPoint: StopAccessPoint(
            location: access?.optionalLatLng(),
            sideOfRoad: access?.optionalEnumValue(
              'side_of_road',
              SideOfRoad.byJsonValue,
            ),
          ),
          address: s.optionalString('address'),
          description: s.optionalString('description'),
          sequence: s.optionalInt('sequence'),
          notificationEnabled: s.boolOr('notification_enabled', defEnabled),
          notificationRadiusMeters: s.doubleOr(
            'notification_radius_meters',
            defNotify,
          ),
          arrivalRadiusMeters: s.doubleOr('arrival_radius_meters', defArrive),
          mandatory: s.boolOr('mandatory', false),
          instructions: s.optionalString('instructions'),
          verificationStatus: s.enumValue(
            'verification_status',
            VerificationStatus.byJsonValue,
            fallback: VerificationStatus.unverified,
          ),
          verifiedBy: s.optionalString('verified_by'),
          verifiedAt: s.optionalDateTime('verified_at'),
        ),
      );
    }

    return _result(
      StopsFile(
        schemaVersion: schema,
        routeId: r.requiredString('route_id'),
        stopsVersion: r.optionalString('stops_version') ?? '0',
        stops: List.unmodifiable(stops),
      ),
      r,
    );
  }

  int _checkSchema(JsonFieldReader r, int supported) {
    final v = r.requiredInt('schema_version');
    if (v != 0 && v != supported) {
      r.error(
        'schema_version',
        'version $v is not supported by this app (expected $supported)',
      );
    }
    return v;
  }

  ParseResult<Map<String, dynamic>> _decode(String source, String file) {
    try {
      final decoded = jsonDecode(source);
      if (decoded is Map<String, dynamic>) {
        return ParseResult(decoded, const []);
      }
      return ParseResult(null, [
        ConfigIssue.error(file, '', 'root must be a JSON object'),
      ]);
    } on FormatException catch (e) {
      return ParseResult(null, [
        ConfigIssue.error(file, '', 'invalid JSON: ${e.message}'),
      ]);
    }
  }

  ParseResult<T> _result<T>(T value, JsonFieldReader r) =>
      ParseResult(value, List.unmodifiable(r.issues));
}
