import 'dart:convert';

import 'package:driver_navigation_app/core/navigation_engine/geo_point.dart';
import 'package:driver_navigation_app/core/navigation_engine/route_geometry_codec.dart';
import 'package:driver_navigation_app/features/route_stops/data/file_route_config_source.dart';
import 'package:driver_navigation_app/features/route_stops/data/route_repository.dart';
import 'package:driver_navigation_app/features/route_stops/domain/journey_readiness.dart';
import 'package:driver_navigation_app/features/route_stops/domain/route_bundle.dart';
import 'package:driver_navigation_app/features/route_stops/domain/route_stop.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/synthetic_geometry.dart';

class MemorySource implements RouteConfigSource {
  MemorySource(this.files);
  final Map<String, String> files;
  @override
  Future<String?> read(String relativePath) async => files[relativePath];
}

Map<String, dynamic> routeJson({bool approved = true}) => {
  'schema_version': 1,
  'route_id': 'synthetic',
  'route_version': '1.0.0',
  'name': 'Synthetic route',
  'origin': {'name': 'A', 'latitude': null, 'longitude': null},
  'destination': {'name': 'B', 'latitude': null, 'longitude': null},
  'geometry': {
    'source_file': 'routes/synthetic.geojson',
    'source_format': 'geojson',
    'coordinate_order': 'lon_lat',
  },
  'stops_file': 'stops/synthetic_stops.json',
  'corridor_width_meters': 60,
  'approved': approved,
};

Map<String, dynamic> stopJson(
  String id, {
  GeoPoint? at,
  int? sequence,
  bool verified = true,
  bool mandatory = false,
  num notify = 1000,
  num arrive = 100,
}) => {
  'id': id,
  'name': 'Stop $id',
  'category': 'fuel_station',
  'latitude': at?.latitude,
  'longitude': at?.longitude,
  'sequence': sequence,
  'notification_radius_meters': notify,
  'arrival_radius_meters': arrive,
  'mandatory': mandatory,
  'verification_status': verified ? 'verified' : 'unverified',
};

Future<RouteBundle> load({
  Map<String, dynamic>? route,
  required List<Map<String, dynamic>> stops,
  List<GeoPoint>? geometry,
}) async {
  final files = {
    'routes/index.json': jsonEncode({
      'schema_version': 1,
      'routes': ['routes/synthetic.json'],
    }),
    'routes/synthetic.json': jsonEncode(route ?? routeJson()),
    'stops/synthetic_stops.json': jsonEncode({
      'schema_version': 1,
      'route_id': 'synthetic',
      'stops': stops,
    }),
    if (geometry != null)
      'routes/synthetic.geojson': RouteGeometryCodec.toGeoJson(geometry),
  };
  final result = await RouteRepository(MemorySource(files)).loadAll();
  expect(result.failures, isEmpty);
  return result.routes.single;
}

void main() {
  group('bundled placeholder data', () {
    test(
      'test data loads with no errors and is clearly marked as test data',
      () async {
        final result = await RouteRepository(
          FileRouteConfigSource('assets/data'),
        ).loadAll();
        final bundle = result.routes.single;

        expect(
          bundle.issues.where((i) => i.isError),
          isEmpty,
          reason: bundle.issues.join('\n'),
        );
        expect(bundle.definition.routeId, 'baner_khed_shivapur');
        expect(bundle.hasGeometry, isTrue);

        // Test data only: nothing may claim to be company-verified.
        expect(bundle.definition.approved, isFalse);
        expect(bundle.definition.testMode, isTrue);
        expect(bundle.stops.where((s) => s.isVerified), isEmpty);
        for (final s in bundle.stops.where((s) => s.location != null)) {
          expect(s.verificationStatus, VerificationStatus.mapSourced);
          expect(
            s.description,
            matches(RegExp('OpenStreetMap|locator')),
            reason: '${s.name} must name the source of its coordinates',
          );
        }
        // Stops not found in public data stay without coordinates.
        expect(
          bundle.stops.where((s) => s.location == null).map((s) => s.id),
          containsAll([
            'stop_shivray_food_mall',
            'stop_maharashtra_food_flavours',
          ]),
        );

        // Journeys run only because of test mode.
        final readiness = JourneyReadiness.evaluate(bundle);
        expect(readiness.canStartJourney, isTrue);
        final withoutTestMode = await load(
          route: routeJson(approved: false),
          geometry: bundle.polyline!.points,
          stops: [],
        );
        expect(
          JourneyReadiness.evaluate(withoutTestMode).canStartJourney,
          isFalse,
        );
      },
    );
  });

  group('validation', () {
    test(
      'verified stop on the corridor is placed by chainage and alerts',
      () async {
        final bundle = await load(
          geometry: straightNorth(),
          stops: [
            stopJson('b', at: offset(7000, 20), sequence: 2),
            stopJson('a', at: offset(2000, -15), sequence: 1),
          ],
        );
        expect(
          bundle.issues.where((i) => i.isError),
          isEmpty,
          reason: bundle.issues.join('\n'),
        );
        expect(bundle.stops.map((s) => s.id), ['a', 'b']);
        expect(bundle.placements['a']!.chainageMeters, closeTo(2000, 1));
        expect(bundle.distanceFromPreviousStop['b'], closeTo(5000, 2));
        expect(JourneyReadiness.evaluate(bundle).canStartJourney, isTrue);
      },
    );

    test('verified stop far from the route line is an error', () async {
      final bundle = await load(
        geometry: straightNorth(),
        stops: [stopJson('far', at: offset(3000, 300), sequence: 1)],
      );
      expect(bundle.placements['far']!.onCorridor, isFalse);
      expect(
        bundle.issues.any((i) => i.isError && i.path == 'stops[0]'),
        isTrue,
      );
    });

    test('verified stop without coordinates is an error', () async {
      final bundle = await load(stops: [stopJson('x', sequence: 1)]);
      expect(
        bundle.issues.any(
          (i) => i.isError && i.message.contains('no latitude/longitude'),
        ),
        isTrue,
      );
    });

    test('mandatory unverified stop blocks the journey', () async {
      final bundle = await load(
        geometry: straightNorth(),
        stops: [
          stopJson('ok', at: offset(1000, 0), sequence: 1),
          stopJson('m', verified: false, mandatory: true),
        ],
      );
      final readiness = JourneyReadiness.evaluate(bundle);
      expect(readiness.canStartJourney, isFalse);
      expect(readiness.blockers.single.check, ReadinessCheck.mandatoryStops);
    });

    test('unapproved route blocks the journey', () async {
      final bundle = await load(
        route: routeJson(approved: false),
        geometry: straightNorth(),
        stops: [stopJson('a', at: offset(1000, 0), sequence: 1)],
      );
      expect(JourneyReadiness.evaluate(bundle).blockers.map((b) => b.check), [
        ReadinessCheck.routeApproved,
      ]);
    });

    test('reports duplicate ids, duplicate sequences and bad radii', () async {
      final bundle = await load(
        geometry: straightNorth(),
        stops: [
          stopJson('a', at: offset(1000, 0), sequence: 1),
          stopJson('a', at: offset(2000, 0), sequence: 2),
          stopJson('c', at: offset(8000, 0), sequence: 2, notify: 50),
          stopJson('d', at: offset(9000, 0), sequence: 4, arrive: 1500),
        ],
      );
      final messages = bundle.issues.map((i) => i.toString()).join('\n');
      expect(messages, contains('duplicate id "a"'));
      expect(messages, contains('duplicate sequence 2'));
      expect(messages, contains('notification_radius_meters'));
      expect(messages, contains('must be smaller than notification_radius'));
      expect(messages, contains('arrival_radius_meters: must be between'));
    });

    test(
      'warns when sequence disagrees with position along the route',
      () async {
        final bundle = await load(
          geometry: straightNorth(),
          stops: [
            stopJson('first', at: offset(6000, 0), sequence: 1),
            stopJson('second', at: offset(2000, 0), sequence: 2),
          ],
        );
        expect(
          bundle.issues.any(
            (i) => !i.isError && i.message.contains('lies before'),
          ),
          isTrue,
        );
        // Display order follows the confirmed sequence.
        expect(bundle.stops.map((s) => s.id), ['first', 'second']);
      },
    );

    test('swapped latitude/longitude is caught', () async {
      final bundle = await load(
        stops: [
          {...stopJson('s', sequence: 1), 'latitude': 78.0, 'longitude': 20.0},
        ],
      );
      expect(bundle.issues.any((i) => i.message.contains('swapped')), isTrue);
    });

    test('corrupted stops JSON is reported, not thrown', () async {
      final files = {
        'routes/index.json':
            '{"schema_version":1,"routes":["routes/synthetic.json"]}',
        'routes/synthetic.json': jsonEncode(routeJson()),
        'stops/synthetic_stops.json': '{"schema_version": 1, "stops": [',
      };
      final result = await RouteRepository(MemorySource(files)).loadAll();
      final bundle = result.routes.single;
      expect(bundle.hasErrors, isTrue);
      expect(bundle.stops, isEmpty);
      expect(JourneyReadiness.evaluate(bundle).canStartJourney, isFalse);
    });

    test('unsupported schema version is an error', () async {
      final bundle = await load(
        route: {...routeJson(), 'schema_version': 99},
        stops: const [],
      );
      expect(bundle.issues.any((i) => i.path == 'schema_version'), isTrue);
    });
  });
}
