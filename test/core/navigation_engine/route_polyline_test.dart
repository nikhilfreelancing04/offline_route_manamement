import 'package:driver_navigation_app/core/navigation_engine/geo_math.dart';
import 'package:driver_navigation_app/core/navigation_engine/geo_point.dart';
import 'package:driver_navigation_app/core/navigation_engine/route_polyline.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/synthetic_geometry.dart';

void main() {
  group('GeoMath', () {
    test('one degree of latitude is about 111.2 km', () {
      final d = GeoMath.haversineMeters(
        const GeoPoint(20, 78),
        const GeoPoint(21, 78),
      );
      expect(d, closeTo(111195, 5));
    });

    test('bearing north is 0 and east is about 90', () {
      expect(
        GeoMath.bearingDegrees(offset(0, 0), offset(1000, 0)),
        closeTo(0, 0.01),
      );
      expect(
        GeoMath.bearingDegrees(offset(0, 0), offset(0, 1000)),
        closeTo(90, 0.1),
      );
    });
  });

  group('RoutePolyline', () {
    test('rejects fewer than two points', () {
      expect(() => RoutePolyline([offset(0, 0)]), throwsArgumentError);
    });

    test('length matches the sum of segments', () {
      final line = RoutePolyline(straightNorth());
      expect(line.lengthMeters, closeTo(10000, 1));
      expect(line.cumulativeMeters.first, 0);
    });

    test('projects a point beside the line to chainage and cross-track', () {
      final line = RoutePolyline(straightNorth());
      final p = line.project(offset(3500, 50));
      expect(p.chainageMeters, closeTo(3500, 1));
      expect(p.crossTrackMeters, closeTo(50, 0.5));
      expect(p.segmentIndex, 3);
    });

    test('points before the start or after the end clamp to the ends', () {
      final line = RoutePolyline(straightNorth());
      expect(line.project(offset(-500, 0)).chainageMeters, closeTo(0, 0.01));
      expect(line.project(offset(10500, 0)).chainageMeters, closeTo(10000, 1));
    });

    test('pointAt walks along the line', () {
      final line = RoutePolyline(straightNorth());
      final p = line.pointAt(2500);
      expect(GeoMath.haversineMeters(p, offset(2500, 0)), lessThan(1));
    });

    test('a chainage window picks the correct carriageway of a U-turn', () {
      final line = RoutePolyline(uTurn());
      // Driver on the southbound leg (east side), 1 km from the bottom.
      final driver = offset(1000, 38);

      // Unrestricted search finds the nearest leg: the southbound one.
      final any = line.project(driver);
      expect(any.chainageMeters, greaterThan(5000));

      // Searching only the first 5 km (northbound leg) forces that leg,
      // and the 38 m cross-track reveals the driver is not on it.
      final northbound = line.project(driver, maxChainage: 5000);
      expect(northbound.chainageMeters, closeTo(1000, 1));
      expect(northbound.crossTrackMeters, closeTo(38, 0.5));
    });
  });
}
