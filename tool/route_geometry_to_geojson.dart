// Converts supplied route geometry to the GeoJSON the app reads.
//
//   dart run tool/route_geometry_to_geojson.dart <input> <output.geojson>
//       [--polyline-precision=5|6]
//
// <input> may be a .gpx file, a .geojson/.json file (re-validated and
// normalised), or a text file holding one encoded polyline.
// Prints the point count, length, start and end for review.
import 'dart:io';

import 'package:driver_navigation_app/core/navigation_engine/geo_point.dart';
import 'package:driver_navigation_app/core/navigation_engine/route_geometry_codec.dart';
import 'package:driver_navigation_app/core/navigation_engine/route_polyline.dart';

Future<void> main(List<String> args) async {
  final positional = args.where((a) => !a.startsWith('--')).toList();
  if (positional.length != 2) {
    stderr.writeln(
      'Usage: dart run tool/route_geometry_to_geojson.dart '
      '<input> <output.geojson> [--polyline-precision=5|6]',
    );
    exit(64);
  }
  final precisionArg = args.firstWhere(
    (a) => a.startsWith('--polyline-precision='),
    orElse: () => '--polyline-precision=5',
  );
  final precision = int.parse(precisionArg.split('=').last);

  final input = File(positional[0]);
  final output = File(positional[1]);
  final source = await input.readAsString();
  final lower = input.path.toLowerCase();

  final List<GeoPoint> points;
  try {
    if (lower.endsWith('.gpx')) {
      points = RouteGeometryCodec.parseGpx(source);
    } else if (lower.endsWith('.geojson') || lower.endsWith('.json')) {
      points = RouteGeometryCodec.parseGeoJson(source);
    } else {
      points = RouteGeometryCodec.decodePolyline(
        source.trim(),
        precision: precision,
      );
    }
  } on RouteGeometryFormatException catch (e) {
    stderr.writeln('Could not read ${input.path}: ${e.message}');
    exit(1);
  }

  final outside = points.where((p) => !IndiaBounds.contains(p)).length;
  if (outside > 0) {
    stderr.writeln(
      '$outside point(s) are outside India. If this is an '
      'encoded polyline, try --polyline-precision=6.',
    );
    exit(1);
  }

  final line = RoutePolyline(points);
  await output.writeAsString(
    RouteGeometryCodec.toGeoJson(
      points,
      properties: {'source_file': input.uri.pathSegments.last},
    ),
  );
  stdout
    ..writeln('Wrote ${output.path}')
    ..writeln('  points: ${points.length}')
    ..writeln('  length: ${(line.lengthMeters / 1000).toStringAsFixed(3)} km')
    ..writeln('  start:  ${line.start.latitude}, ${line.start.longitude}')
    ..writeln('  end:    ${line.end.latitude}, ${line.end.longitude}')
    ..writeln('Review the line on a map before setting "approved": true.');
}
