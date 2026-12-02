// Validates the static route and stop configuration without building the app.
//
//   dart run tool/validate_route_data.dart [assets/data]
//
// Exit code 0: no errors (warnings allowed). Exit code 1: errors found.
import 'dart:io';

import 'package:driver_navigation_app/features/offline_maps/data/map_package_repository.dart';
import 'package:driver_navigation_app/features/offline_maps/domain/corridor_planner.dart';
import 'package:driver_navigation_app/features/route_stops/data/file_route_config_source.dart';
import 'package:driver_navigation_app/features/route_stops/data/route_repository.dart';
import 'package:driver_navigation_app/features/route_stops/domain/journey_readiness.dart';

Future<void> main(List<String> args) async {
  final root = args.isEmpty ? 'assets/data' : args.first;
  final source = FileRouteConfigSource(root);
  final repo = RouteRepository(source);
  final packages = MapPackageRepository(source);

  final RouteLoadResult result;
  try {
    result = await repo.loadAll();
  } on RouteIndexException catch (e) {
    e.issues.forEach(stderr.writeln);
    exit(1);
  }

  var errors = result.failures.where((i) => i.isError).length;
  result.failures.forEach(stdout.writeln);

  for (final bundle in result.routes) {
    final d = bundle.definition;
    stdout.writeln('\n${d.name} (${d.routeId} v${d.routeVersion})');
    stdout.writeln(
      '  Geometry: ${bundle.hasGeometry ? '${(bundle.distanceMeters! / 1000).toStringAsFixed(2)} km' : 'not supplied'}',
    );
    stdout.writeln(
      '  Stops: ${bundle.stops.length} (${bundle.verifiedStopCount} usable for alerts)',
    );
    for (final s in bundle.stops) {
      final p = bundle.placements[s.id];
      final where = p == null
          ? 'not placed'
          : 'km ${(p.chainageMeters / 1000).toStringAsFixed(2)}, ${p.crossTrackMeters.round()} m off line';
      stdout.writeln(
        '    ${s.sequence ?? '-'}. ${s.name} [${s.verificationStatus.jsonValue}] $where',
      );
    }
    for (final i in bundle.issues) {
      stdout.writeln('  $i');
    }
    errors += bundle.issues.where((i) => i.isError).length;

    final pkg = await packages.load(d);
    for (final i in pkg.issues) {
      stdout.writeln('  $i');
    }
    errors += pkg.issues.where((i) => i.isError).length;
    final line = bundle.polyline;
    if (pkg.package == null) {
      stdout.writeln('  Offline map: no valid map package');
    } else if (line == null) {
      stdout.writeln('  Offline map: package ok, waiting for geometry to plan');
    } else {
      final plan = const CorridorPlanner().plan(line, pkg.package!);
      stdout.writeln(
        '  Offline map: ${plan.regions.length} areas, ${plan.tileCount} tiles, '
        'about ${(plan.estimatedBytes / 1048576).toStringAsFixed(0)} MB',
      );
    }

    final readiness = JourneyReadiness.evaluate(bundle);
    stdout.writeln(
      '  Journey can start: ${readiness.canStartJourney ? 'yes' : 'no'}',
    );
    for (final b in readiness.blockers) {
      stdout.writeln('    - ${b.check.label}: ${b.detail ?? ''}');
    }
  }

  stdout.writeln('\n$errors error(s).');
  exit(errors == 0 ? 0 : 1);
}
