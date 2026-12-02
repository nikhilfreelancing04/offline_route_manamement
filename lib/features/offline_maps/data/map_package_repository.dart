import '../../../core/error_handling/config_issue.dart';
import '../../route_stops/data/route_repository.dart';
import '../../route_stops/domain/route_definition.dart';
import '../domain/map_package.dart';
import 'map_package_parser.dart';

/// Result of loading a route's map package.
class MapPackageLoad {
  const MapPackageLoad(this.package, this.issues);
  final MapPackage? package;
  final List<ConfigIssue> issues;

  bool get hasErrors => issues.any((i) => i.isError);
}

/// Loads the map package a route definition points to.
class MapPackageRepository {
  const MapPackageRepository(
    this._source, {
    this.parser = const MapPackageParser(),
  });

  final RouteConfigSource _source;
  final MapPackageParser parser;

  Future<MapPackageLoad> load(RouteDefinition route) async {
    final file = route.mapPackageFile;
    if (file == null || file.isEmpty) {
      return const MapPackageLoad(null, []);
    }
    final source = await _source.read(file);
    if (source == null) {
      return MapPackageLoad(null, [
        ConfigIssue.error(file, '', 'file not found'),
      ]);
    }
    final result = parser.parse(source, file: file);
    final issues = [...result.issues];
    final pkg = result.value;
    if (pkg != null && pkg.routeId != route.routeId) {
      issues.add(
        ConfigIssue.error(
          file,
          'route_id',
          'is "${pkg.routeId}" but the route is "${route.routeId}"',
        ),
      );
    }
    final ok = pkg != null && !issues.any((i) => i.isError);
    return MapPackageLoad(ok ? pkg : null, List.unmodifiable(issues));
  }
}
