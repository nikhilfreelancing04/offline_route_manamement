import 'package:driver_navigation_app/features/route_map/domain/route_map_data.dart';
import 'package:driver_navigation_app/features/route_stops/data/file_route_config_source.dart';
import 'package:driver_navigation_app/features/route_stops/data/route_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/synthetic_geometry.dart';
import '../route_stops/route_repository_test.dart' show load, stopJson;

void main() {
  test(
    'route without geometry draws nothing and falls back to India view',
    () async {
      final data = RouteMapData.fromBundle(await load(stops: [stopJson('a')]));

      expect(data.hasGeometry, isFalse);
      expect(data.bounds, isNull);
      expect(data.cameraBounds, same(GeoBounds.india));
      expect(data.routeLine['features'], isEmpty);
      expect(data.stops['features'], isEmpty);
      expect(data.placedStopCount, 0);
    },
  );

  test('bundled test route draws its line and located stops', () async {
    final result = await RouteRepository(FileRouteConfigSource('assets/data'))
        .loadAll();
    final data = RouteMapData.fromBundle(result.routes.single);
    expect(data.hasGeometry, isTrue);
    expect(data.placedStopCount, 7);
  });

  test(
    'route line, endpoints and stops become GeoJSON in lon/lat order',
    () async {
      final bundle = await load(
        geometry: straightNorth(),
        stops: [
          stopJson('a', at: offset(2000, 30), sequence: 1),
          stopJson('b', at: offset(5000, 500), sequence: 2),
        ],
      );
      final data = RouteMapData.fromBundle(bundle);

      final line = (data.routeLine['features'] as List).single as Map;
      final coords = (line['geometry'] as Map)['coordinates'] as List;
      expect(coords.first, [synthLng, synthLat]);
      expect(coords, hasLength(11));

      final endpoints = data.endpoints['features'] as List;
      expect(endpoints.map((f) => (f as Map)['properties']['kind']), [
        'origin',
        'destination',
      ]);

      final stops = data.stops['features'] as List;
      expect(stops, hasLength(2));
      final a = (stops[0] as Map)['properties'] as Map;
      final b = (stops[1] as Map)['properties'] as Map;
      expect(a['label'], '1. Stop a');
      expect(a['on_corridor'], isTrue);
      expect(b['on_corridor'], isFalse, reason: '500 m off the line');
      expect(a['category'], 'fuel_station');

      // Bounds include the off-line stop.
      expect(
        data.bounds!.northEast.longitude,
        closeTo(offset(0, 500).longitude, 1e-9),
      );
    },
  );
}
