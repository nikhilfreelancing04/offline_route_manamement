import 'package:driver_navigation_app/core/navigation_engine/route_geometry_codec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseGeoJson', () {
    const line =
        '{"type":"LineString","coordinates":[[78.0,20.0],[78.01,20.02]]}';

    test('reads a bare LineString in lon/lat order', () {
      final pts = RouteGeometryCodec.parseGeoJson(line);
      expect(pts, hasLength(2));
      expect(pts.first.latitude, 20.0);
      expect(pts.first.longitude, 78.0);
    });

    test('reads a Feature and a FeatureCollection', () {
      final feature = '{"type":"Feature","properties":{},"geometry":$line}';
      final fc = '{"type":"FeatureCollection","features":[$feature]}';
      expect(RouteGeometryCodec.parseGeoJson(feature), hasLength(2));
      expect(RouteGeometryCodec.parseGeoJson(fc), hasLength(2));
    });

    test('rejects a collection with two lines', () {
      final feature = '{"type":"Feature","geometry":$line}';
      final fc = '{"type":"FeatureCollection","features":[$feature,$feature]}';
      expect(
        () => RouteGeometryCodec.parseGeoJson(fc),
        throwsA(isA<RouteGeometryFormatException>()),
      );
    });

    test('rejects MultiLineString, single points and bad JSON', () {
      for (final bad in [
        '{"type":"MultiLineString","coordinates":[]}',
        '{"type":"LineString","coordinates":[[78.0,20.0]]}',
        '{"type":"LineString","coordinates":[[78.0]]}',
        'not json',
      ]) {
        expect(
          () => RouteGeometryCodec.parseGeoJson(bad),
          throwsA(isA<RouteGeometryFormatException>()),
          reason: bad,
        );
      }
    });

    test('round-trips through toGeoJson', () {
      final pts = RouteGeometryCodec.parseGeoJson(line);
      final again = RouteGeometryCodec.parseGeoJson(
        RouteGeometryCodec.toGeoJson(pts),
      );
      expect(again, pts);
    });
  });

  group('parseGpx', () {
    test('reads track points across segments', () {
      const gpx = '''<?xml version="1.0"?>
<gpx version="1.1"><trk><trkseg>
<trkpt lat="20.0" lon="78.0"><ele>500</ele></trkpt>
<trkpt lon='78.001' lat='20.001'/>
</trkseg><trkseg><trkpt lat="20.002" lon="78.002"></trkpt></trkseg></trk></gpx>''';
      final pts = RouteGeometryCodec.parseGpx(gpx);
      expect(pts, hasLength(3));
      expect(pts[1].latitude, 20.001);
      expect(pts[1].longitude, 78.001);
    });

    test('falls back to route points', () {
      const gpx =
          '<gpx><rte><rtept lat="20" lon="78"/><rtept lat="20.1" lon="78.1"/></rte></gpx>';
      expect(RouteGeometryCodec.parseGpx(gpx), hasLength(2));
    });

    test('rejects a GPX with no points', () {
      expect(
        () => RouteGeometryCodec.parseGpx('<gpx></gpx>'),
        throwsA(isA<RouteGeometryFormatException>()),
      );
    });
  });

  group('decodePolyline', () {
    test('decodes the reference example from the polyline algorithm spec', () {
      final pts = RouteGeometryCodec.decodePolyline(
        r'_p~iF~ps|U_ulLnnqC_mqNvxq`@',
      );
      expect(pts, hasLength(3));
      expect(pts[0].latitude, closeTo(38.5, 1e-9));
      expect(pts[0].longitude, closeTo(-120.2, 1e-9));
      expect(pts[2].latitude, closeTo(43.252, 1e-9));
      expect(pts[2].longitude, closeTo(-126.453, 1e-9));
    });

    test('rejects a truncated string', () {
      expect(
        () => RouteGeometryCodec.decodePolyline('_p~iF~ps|U_'),
        throwsA(isA<RouteGeometryFormatException>()),
      );
    });
  });
}
