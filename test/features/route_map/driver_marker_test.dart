import 'package:driver_navigation_app/core/gps/location_fix.dart';
import 'package:driver_navigation_app/core/navigation_engine/geo_math.dart';
import 'package:driver_navigation_app/core/navigation_engine/geo_point.dart';
import 'package:driver_navigation_app/core/navigation_engine/route_polyline.dart';
import 'package:driver_navigation_app/core/navigation_engine/route_progress_engine.dart';
import 'package:driver_navigation_app/features/navigation/domain/driver_marker_for.dart';
import 'package:driver_navigation_app/features/navigation/domain/navigation_tracker.dart';
import 'package:driver_navigation_app/features/route_map/domain/driver_marker.dart';
import 'package:driver_navigation_app/features/route_map/domain/route_map_data.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/synthetic_geometry.dart';

final now = DateTime.utc(2026, 12, 2, 10);

LocationFix fix(
  GeoPoint p, {
  double accuracy = 8,
  double? speed,
  double? heading,
  Duration age = Duration.zero,
}) => LocationFix(
  point: p,
  time: now.subtract(age),
  accuracyMeters: accuracy,
  speedMps: speed,
  headingDegrees: heading,
);

RouteProgress progressAt(
  RoutePolyline route,
  double chainage, {
  bool offRoute = false,
}) => RouteProgress(
  chainageMeters: chainage,
  crossTrackMeters: 0,
  remainingMeters: route.lengthMeters - chainage,
  snappedPoint: route.pointAt(chainage),
  isOffRoute: offRoute,
  atDestination: false,
);

void main() {
  final route = RoutePolyline(straightNorth());

  group('RoutePolyline helpers', () {
    test('bearingAt follows the line direction', () {
      expect(route.bearingAt(2500), closeTo(0, 0.5));
      final east = RoutePolyline([offset(0, 0), offset(0, 1000)]);
      expect(east.bearingAt(10), closeTo(90, 0.5));
    });

    test('pointsUpTo ends exactly at the chainage', () {
      expect(route.pointsUpTo(0), isEmpty);
      final pts = route.pointsUpTo(2500);
      expect(pts.first, route.start);
      expect(pts.length, 4); // 0, 1000, 2000, 2500
      expect(
        GeoMath.haversineMeters(pts.last, route.pointAt(2500)),
        lessThan(0.01),
      );
    });

    test('travelled line is empty before moving and a line after', () {
      expect(RouteMapData.travelledLine(route, null)['features'], isEmpty);
      expect(RouteMapData.travelledLine(null, 500)['features'], isEmpty);
      final f = RouteMapData.travelledLine(route, 1500)['features'] as List;
      expect(f.single['geometry']['type'], 'LineString');
    });
  });

  group('DriverMarker.fromFix', () {
    test('fresh accurate fix is good, coarse or old is uncertain', () {
      final p = offset(0, 0);
      expect(
        DriverMarker.fromFix(fix(p), now: now).quality,
        DriverMarkerQuality.good,
      );
      expect(
        DriverMarker.fromFix(fix(p, accuracy: 120), now: now).quality,
        DriverMarkerQuality.uncertain,
      );
      expect(
        DriverMarker.fromFix(
          fix(p, age: const Duration(minutes: 1)),
          now: now,
        ).quality,
        DriverMarkerQuality.uncertain,
      );
      final known = DriverMarker.fromFix(fix(p), now: now, lastKnown: true);
      expect(known.quality, DriverMarkerQuality.lastKnown);
      expect(known.iconName, 'driver-dot-grey');
    });

    test('GPS heading is ignored when nearly stationary', () {
      final p = offset(0, 0);
      expect(
        DriverMarker.fromFix(
          fix(p, speed: 0.3, heading: 80),
          now: now,
        ).headingDegrees,
        isNull,
      );
      final moving = DriverMarker.fromFix(
        fix(p, speed: 12, heading: 80),
        now: now,
      );
      expect(moving.headingDegrees, 80);
      expect(moving.iconName, 'driver-arrow');
    });

    test('accuracy ring radius is metres converted to zoom-22 pixels', () {
      final m = DriverMarker(point: offset(0, 0), accuracyMeters: 20);
      final props =
          (m.toGeoJson()['features'] as List).single['properties'] as Map;
      final px = props['accuracy_px22'] as double;
      // ~0.0175 m per pixel at zoom 22 and latitude 20.
      expect(px, closeTo(20 / 0.01754, 20));
    });
  });

  group('driverMarkerFor', () {
    test('nothing known draws nothing', () {
      expect(
        driverMarkerFor(
          const NavigationSnapshot(gps: GpsState.searching),
          now: now,
        ),
        isNull,
      );
    });

    test('last known position is shown in grey before any fix', () {
      final m = driverMarkerFor(
        const NavigationSnapshot(gps: GpsState.searching),
        lastKnown: fix(offset(100, 0), age: const Duration(hours: 1)),
        now: now,
      )!;
      expect(m.quality, DriverMarkerQuality.lastKnown);
      expect(m.point, offset(100, 0));
    });

    test('rejected coarse fixes still show a faded puck', () {
      final raw = fix(offset(300, 20), accuracy: 400);
      final m = driverMarkerFor(
        NavigationSnapshot(
          gps: GpsState.searching,
          lastRawFix: raw,
          lastRawAccuracyMeters: 400,
        ),
        lastKnown: fix(offset(0, 0)),
        now: now,
      )!;
      expect(m.quality, DriverMarkerQuality.uncertain);
      expect(m.point, raw.point);
      expect(m.accuracyMeters, 400);
    });

    test('on route: puck snapped, arrow along route, raw fix beside it', () {
      final f = fix(offset(2000, 25), speed: 0.5);
      final m = driverMarkerFor(
        NavigationSnapshot(
          gps: GpsState.good,
          lastFix: f,
          lastRawFix: f,
          progress: progressAt(route, 2000),
        ),
        route: route,
        now: now,
      )!;
      expect(
        GeoMath.haversineMeters(m.point, route.pointAt(2000)),
        lessThan(1),
      );
      expect(m.headingDegrees, closeTo(0, 0.5));
      expect(m.rawPoint, f.point);
      expect(m.quality, DriverMarkerQuality.good);
    });

    test('raw fix hidden when it sits on the puck', () {
      final f = fix(route.pointAt(2000));
      final m = driverMarkerFor(
        NavigationSnapshot(
          gps: GpsState.good,
          lastFix: f,
          lastRawFix: f,
          progress: progressAt(route, 2000),
        ),
        route: route,
        now: now,
      )!;
      expect(m.rawPoint, isNull);
    });

    test('off route: puck at the real fix, no route arrow', () {
      final f = fix(offset(2000, 400));
      final m = driverMarkerFor(
        NavigationSnapshot(
          gps: GpsState.weak,
          lastFix: f,
          lastRawFix: f,
          progress: progressAt(route, 2000, offRoute: true),
        ),
        route: route,
        now: now,
      )!;
      expect(m.point, f.point);
      expect(m.headingDegrees, isNull);
      expect(m.rawPoint, isNull);
      expect(m.quality, DriverMarkerQuality.uncertain);
    });
  });
}
