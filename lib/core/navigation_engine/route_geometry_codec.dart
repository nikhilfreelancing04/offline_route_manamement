import 'dart:convert';

import 'geo_point.dart';

/// Thrown when supplied route geometry cannot be read.
class RouteGeometryFormatException implements Exception {
  const RouteGeometryFormatException(this.message);
  final String message;

  @override
  String toString() => 'RouteGeometryFormatException: $message';
}

/// Reads and writes the route geometry formats the company may supply.
///
/// The app itself only reads GeoJSON. GPX and encoded polylines are converted
/// to GeoJSON offline with `tool/route_geometry_to_geojson.dart`, so the
/// approved geometry is stored in one auditable format.
class RouteGeometryCodec {
  const RouteGeometryCodec._();

  /// Parses a GeoJSON `LineString`, a `Feature` holding one, or a
  /// `FeatureCollection` holding exactly one LineString feature.
  /// Coordinates are `[longitude, latitude]` per RFC 7946.
  static List<GeoPoint> parseGeoJson(String source) {
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException catch (e) {
      throw RouteGeometryFormatException('Invalid JSON: ${e.message}');
    }
    if (decoded is! Map<String, dynamic>) {
      throw const RouteGeometryFormatException(
        'GeoJSON root must be an object',
      );
    }
    final geometry = _extractLineString(decoded);
    final coords = geometry['coordinates'];
    if (coords is! List) {
      throw const RouteGeometryFormatException(
        'LineString "coordinates" must be an array',
      );
    }
    final points = <GeoPoint>[];
    for (var i = 0; i < coords.length; i++) {
      final c = coords[i];
      if (c is! List || c.length < 2 || c[0] is! num || c[1] is! num) {
        throw RouteGeometryFormatException(
          'coordinates[$i] must be [longitude, latitude]',
        );
      }
      final p = GeoPoint((c[1] as num).toDouble(), (c[0] as num).toDouble());
      if (!p.isValidWgs84) {
        throw RouteGeometryFormatException(
          'coordinates[$i] is outside valid WGS84 range',
        );
      }
      points.add(p);
    }
    if (points.length < 2) {
      throw const RouteGeometryFormatException(
        'LineString needs at least 2 coordinates',
      );
    }
    return points;
  }

  static Map<String, dynamic> _extractLineString(Map<String, dynamic> json) {
    switch (json['type']) {
      case 'LineString':
        return json;
      case 'Feature':
        final g = json['geometry'];
        if (g is Map<String, dynamic>) return _extractLineString(g);
        throw const RouteGeometryFormatException('Feature has no geometry');
      case 'FeatureCollection':
        final features = json['features'];
        if (features is! List) {
          throw const RouteGeometryFormatException(
            'FeatureCollection "features" must be an array',
          );
        }
        final lines = features
            .whereType<Map<String, dynamic>>()
            .where(
              (f) =>
                  f['geometry'] is Map &&
                  (f['geometry'] as Map)['type'] == 'LineString',
            )
            .toList();
        if (lines.length != 1) {
          throw RouteGeometryFormatException(
            'FeatureCollection must contain exactly one LineString '
            'feature, found ${lines.length}',
          );
        }
        return _extractLineString(lines.single);
      default:
        throw RouteGeometryFormatException(
          'Unsupported GeoJSON type "${json['type']}". '
          'Supply one continuous LineString.',
        );
    }
  }

  /// Extracts points from a GPX track (`trkpt`) or, if none, a route
  /// (`rtept`). Multiple track segments are joined in file order.
  static List<GeoPoint> parseGpx(String source) {
    List<GeoPoint> collect(String tag) {
      final element = RegExp('<$tag\\b([^>]*)>', caseSensitive: false);
      final latAttr = RegExp(r'''\blat\s*=\s*["']([^"']+)["']''');
      final lonAttr = RegExp(r'''\blon\s*=\s*["']([^"']+)["']''');
      final result = <GeoPoint>[];
      for (final m in element.allMatches(source)) {
        final attrs = m.group(1)!;
        final lat = double.tryParse(latAttr.firstMatch(attrs)?.group(1) ?? '');
        final lon = double.tryParse(lonAttr.firstMatch(attrs)?.group(1) ?? '');
        if (lat == null || lon == null) {
          throw RouteGeometryFormatException(
            '<$tag> #${result.length + 1} is missing lat/lon',
          );
        }
        result.add(GeoPoint(lat, lon));
      }
      return result;
    }

    var points = collect('trkpt');
    if (points.isEmpty) points = collect('rtept');
    if (points.length < 2) {
      throw const RouteGeometryFormatException(
        'GPX must contain at least 2 <trkpt> or <rtept> points',
      );
    }
    return points;
  }

  /// Decodes a Google-style encoded polyline. [precision] is 5 for most
  /// services and 6 for OSRM/Valhalla "polyline6".
  static List<GeoPoint> decodePolyline(String encoded, {int precision = 5}) {
    final factor = _pow10(precision);
    final points = <GeoPoint>[];
    var index = 0, lat = 0, lng = 0;
    int next() {
      var result = 0, shift = 0, b = 0;
      do {
        if (index >= encoded.length) {
          throw const RouteGeometryFormatException(
            'Encoded polyline ended unexpectedly',
          );
        }
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      return (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
    }

    while (index < encoded.length) {
      lat += next();
      lng += next();
      points.add(GeoPoint(lat / factor, lng / factor));
    }
    if (points.length < 2) {
      throw const RouteGeometryFormatException(
        'Encoded polyline must contain at least 2 points',
      );
    }
    return points;
  }

  /// Serialises points as a GeoJSON Feature with a LineString geometry.
  static String toGeoJson(
    List<GeoPoint> points, {
    Map<String, Object?> properties = const {},
  }) {
    final feature = {
      'type': 'Feature',
      'properties': properties,
      'geometry': {
        'type': 'LineString',
        'coordinates': [
          for (final p in points) [p.longitude, p.latitude],
        ],
      },
    };
    return const JsonEncoder.withIndent('  ').convert(feature);
  }

  static int _pow10(int n) {
    var v = 1;
    for (var i = 0; i < n; i++) {
      v *= 10;
    }
    return v;
  }
}
