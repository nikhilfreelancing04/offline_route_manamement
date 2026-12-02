import '../../../core/error_handling/config_issue.dart';
import '../../../core/navigation_engine/geo_point.dart';
import '../../../core/navigation_engine/route_geometry_codec.dart';
import '../domain/route_bundle.dart';
import '../domain/route_config_validator.dart';
import '../domain/route_stop.dart';
import 'route_config_parser.dart';

/// Reads a text file relative to the data root (`assets/data/`). Returns
/// null when the file does not exist.
abstract interface class RouteConfigSource {
  Future<String?> read(String relativePath);
}

/// Thrown when the route index itself cannot be used, so no route can load.
class RouteIndexException implements Exception {
  const RouteIndexException(this.issues);
  final List<ConfigIssue> issues;

  @override
  String toString() => 'RouteIndexException(${issues.join('; ')})';
}

/// Loads static route configuration and assembles validated [RouteBundle]s.
class RouteRepository {
  RouteRepository(
    this._source, {
    this.parser = const RouteConfigParser(),
    this.validator = const RouteConfigValidator(),
  });

  static const String indexFile = 'routes/index.json';

  final RouteConfigSource _source;
  final RouteConfigParser parser;
  final RouteConfigValidator validator;

  /// Loads every route listed in the index. A route whose definition cannot
  /// be parsed at all is skipped and its issues are returned in [failures].
  Future<RouteLoadResult> loadAll() async {
    final indexSource = await _source.read(indexFile);
    if (indexSource == null) {
      throw const RouteIndexException([
        ConfigIssue.error(indexFile, '', 'file not found'),
      ]);
    }
    final index = parser.parseIndex(indexSource, file: indexFile);
    if (index.hasErrors || index.value == null) {
      throw RouteIndexException(index.issues);
    }

    final bundles = <RouteBundle>[];
    final failures = <ConfigIssue>[];
    for (final routeFile in index.value!.routeFiles) {
      final result = await loadRoute(routeFile);
      if (result.bundle != null) {
        bundles.add(result.bundle!);
      } else {
        failures.addAll(result.issues);
      }
    }
    return RouteLoadResult(bundles, failures);
  }

  /// Loads one route file with its stops and geometry.
  Future<({RouteBundle? bundle, List<ConfigIssue> issues})> loadRoute(
    String routeFile,
  ) async {
    final routeSource = await _source.read(routeFile);
    if (routeSource == null) {
      return (
        bundle: null,
        issues: [ConfigIssue.error(routeFile, '', 'file not found')],
      );
    }
    final routeResult = parser.parseRoute(routeSource, file: routeFile);
    final route = routeResult.value;
    if (route == null || route.routeId.isEmpty || route.stopsFile.isEmpty) {
      return (bundle: null, issues: routeResult.issues);
    }

    final issues = <ConfigIssue>[...routeResult.issues];

    // Stops
    final stopsSource = await _source.read(route.stopsFile);
    var stopsRouteId = route.routeId;
    var stopsVersion = '0';
    List<RouteStop> stops = const [];
    if (stopsSource == null) {
      issues.add(ConfigIssue.error(route.stopsFile, '', 'file not found'));
    } else {
      final stopsResult = parser.parseStops(stopsSource, file: route.stopsFile);
      issues.addAll(stopsResult.issues);
      final value = stopsResult.value;
      if (value != null) {
        stopsRouteId = value.routeId;
        stopsVersion = value.stopsVersion;
        stops = value.stops;
      }
    }

    // Geometry: missing is expected until the company supplies it.
    List<GeoPoint>? geometry;
    final geometryFile = route.geometry.sourceFile;
    if (geometryFile.isNotEmpty) {
      final geometrySource = await _source.read(geometryFile);
      if (geometrySource == null) {
        issues.add(
          ConfigIssue.warning(
            geometryFile,
            '',
            'route geometry not supplied yet; navigation is disabled',
          ),
        );
      } else {
        try {
          geometry = RouteGeometryCodec.parseGeoJson(geometrySource);
        } on RouteGeometryFormatException catch (e) {
          issues.add(ConfigIssue.error(geometryFile, '', e.message));
        }
      }
    }

    final bundle = validator.build(
      route: route,
      routeFile: routeFile,
      stopsFile: route.stopsFile,
      stopsRouteId: stopsRouteId,
      stopsVersion: stopsVersion,
      stops: stops,
      geometry: geometry,
      priorIssues: issues,
    );
    return (bundle: bundle, issues: bundle.issues);
  }
}

class RouteLoadResult {
  const RouteLoadResult(this.routes, this.failures);
  final List<RouteBundle> routes;

  /// Issues from routes that could not be loaded at all.
  final List<ConfigIssue> failures;
}
