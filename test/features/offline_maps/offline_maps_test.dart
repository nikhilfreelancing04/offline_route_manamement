import 'dart:io';

import 'package:driver_navigation_app/core/navigation_engine/route_polyline.dart';
import 'package:driver_navigation_app/features/offline_maps/data/map_package_parser.dart';
import 'package:driver_navigation_app/features/offline_maps/domain/corridor_planner.dart';
import 'package:driver_navigation_app/features/offline_maps/domain/map_package.dart';
import 'package:driver_navigation_app/features/offline_maps/domain/offline_map_service.dart';
import 'package:driver_navigation_app/features/route_map/domain/route_map_data.dart';
import 'package:driver_navigation_app/features/route_stops/domain/route_bundle.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_offline_tile_store.dart';
import '../../support/synthetic_geometry.dart';
import '../route_stops/route_repository_test.dart' show load;

MapPackage pkg({
  String version = '1',
  int maxTiles = 1000,
  double chunk = 10000,
}) => MapPackage(
  routeId: 'synthetic',
  packageVersion: version,
  styleUrl: 'https://tiles.example.test/style.json',
  overview: const ZoomBand(minZoom: 6, maxZoom: 10, bufferMeters: 5000),
  corridor: const ZoomBand(minZoom: 11, maxZoom: 14, bufferMeters: 1500),
  chunkLengthMeters: chunk,
  maxTilesPerRegion: maxTiles,
  estimatedBytesPerTile: 40000,
  maxParallelRequests: 4,
);

void main() {
  group('MapPackageParser', () {
    test('the shipped package parses without issues', () {
      const file = 'map_packages/baner_khed_shivapur_map.json';
      final result = const MapPackageParser().parse(
        File('assets/data/$file').readAsStringSync(),
        file: file,
      );
      expect(result.issues, isEmpty);
      final p = result.value!;
      expect(p.routeId, 'baner_khed_shivapur');
      expect(p.styleUrl, startsWith('https://'));
      expect(p.maxParallelRequests, lessThanOrEqualTo(4));
      expect(p.corridor.maxZoom, 14);
    });

    test('rejects http style, inverted zoom and too many tiles', () {
      final result = const MapPackageParser().parse('''
{"schema_version":1,"route_id":"r","package_version":"1",
 "style_url":"http://x/style.json",
 "overview":{"min_zoom":10,"max_zoom":6},
 "corridor":{"min_zoom":11,"max_zoom":14},
 "limits":{"max_tiles_per_region":5000,"max_parallel_requests":8}}
''', file: 'p.json');
      final paths = result.issues.where((i) => i.isError).map((i) => i.path);
      expect(
        paths,
        containsAll([
          'style_url',
          'overview',
          'limits.max_tiles_per_region',
          'limits.max_parallel_requests',
        ]),
      );
    });

    test('invalid JSON is an error, not a crash', () {
      final result = const MapPackageParser().parse('{', file: 'p.json');
      expect(result.value, isNull);
      expect(result.issues.single.isError, isTrue);
    });
  });

  group('CorridorPlanner', () {
    test('tile count at zoom 0 is one tile for any box', () {
      expect(CorridorPlanner.tileCount(GeoBounds.india, 0, 0), 1);
    });

    test('plans an overview plus corridor regions within the tile limit', () {
      final route = RoutePolyline(straightNorth(lengthMeters: 40000));
      final plan = const CorridorPlanner().plan(route, pkg(maxTiles: 25));

      expect(plan.regions.first.key, 'overview');
      expect(plan.regions.first.minZoom, 6);
      final corridor = plan.regions.skip(1).toList();
      expect(corridor, isNotEmpty);
      for (final r in corridor) {
        expect(r.tileCount, lessThanOrEqualTo(25), reason: r.key);
        expect(r.minZoom, 11);
        expect(r.maxZoom, 14);
      }
      expect(corridor.first.key, 'corridor-01');
      expect(plan.estimatedBytes, plan.tileCount * 40000);
    });

    test('corridor regions cover every route point with the buffer', () {
      final points = uTurn();
      final plan = const CorridorPlanner().plan(
        RoutePolyline(points),
        pkg(maxTiles: 200, chunk: 2000),
      );
      final corridor = plan.regions.skip(1);
      for (final p in points) {
        final inside = corridor.any(
          (r) =>
              p.latitude >= r.bounds.southWest.latitude &&
              p.latitude <= r.bounds.northEast.latitude &&
              p.longitude >= r.bounds.southWest.longitude &&
              p.longitude <= r.bounds.northEast.longitude,
        );
        expect(inside, isTrue, reason: '$p');
      }
    });

    test('a smaller tile limit gives more, smaller regions', () {
      final route = RoutePolyline(straightNorth(lengthMeters: 40000));
      final big = const CorridorPlanner().plan(route, pkg(maxTiles: 3000));
      final small = const CorridorPlanner().plan(route, pkg(maxTiles: 25));
      expect(small.regions.length, greaterThan(big.regions.length));
    });
  });

  group('OfflineMapService', () {
    late FakeOfflineTileStore store;
    late RouteBundle bundle;

    setUp(() async {
      store = FakeOfflineTileStore();
      bundle = await load(
        geometry: straightNorth(lengthMeters: 20000),
        stops: [],
      );
    });

    OfflineMapService service({int? free}) =>
        OfflineMapService(store: store, storage: FakeDeviceStorage(free));

    test('unavailable without package or geometry', () async {
      final noPkg = await service().status(bundle, null);
      expect(noPkg.state, OfflineMapState.unavailable);

      final noGeometry = await load(stops: []);
      final s = await service().status(noGeometry, pkg());
      expect(s.state, OfflineMapState.unavailable);
      expect(s.message, contains('geometry'));
    });

    test('downloads every planned region and ends ready', () async {
      final updates = <OfflineMapStatus>[];
      final result = await service().download(
        bundle,
        pkg(),
        onStatus: updates.add,
      );

      final plan = result.plan!;
      expect(result.state, OfflineMapState.ready);
      expect(result.completedRegions, plan.regions.length);
      expect(result.progress, 1);
      expect(store.downloadedKeys, plan.regions.map((r) => r.key));
      expect(store.configured!.parallel, 4);
      expect(store.configured!.userAgent, contains('DriverNavigationApp'));
      expect(updates.first.state, OfflineMapState.downloading);
      expect(updates.last.state, OfflineMapState.ready);
      // Progress never goes backwards.
      for (var i = 1; i < updates.length - 1; i++) {
        expect(
          updates[i].progress,
          greaterThanOrEqualTo(updates[i - 1].progress),
        );
      }
      // Regions carry metadata used to find them again.
      final meta = store.regions.values.first.metadata;
      expect(meta['route_id'], 'synthetic');
      expect(meta['package_version'], '1');
    });

    test('resume skips complete regions and redoes interrupted ones', () async {
      final plan = service().planFor(bundle, pkg())!;
      final keys = plan.regions.map((r) => r.key).toList();
      store.seed({
        'route_id': 'synthetic',
        'package_version': '1',
        'region_key': keys[0],
      });
      final interrupted = store.seed({
        'route_id': 'synthetic',
        'package_version': '1',
        'region_key': keys[1],
      }, complete: false);

      final before = await service().status(bundle, pkg());
      expect(before.state, OfflineMapState.partial);
      expect(before.completedRegions, 1);

      final result = await service().download(bundle, pkg(), onStatus: (_) {});
      expect(result.state, OfflineMapState.ready);
      expect(store.downloadedKeys, keys.skip(1));
      expect(store.deleted, [interrupted]);
    });

    test(
      'a new package version marks the map outdated and replaces it',
      () async {
        final old = store.seed({
          'route_id': 'synthetic',
          'package_version': '0',
          'region_key': 'overview',
        });
        final other = store.seed({
          'route_id': 'another_route',
          'package_version': '0',
          'region_key': 'overview',
        });
        expect(
          (await service().status(bundle, pkg())).state,
          OfflineMapState.outdated,
        );

        await service().download(bundle, pkg(), onStatus: (_) {});
        expect(store.deleted, contains(old));
        expect(store.regions.keys, contains(other), reason: 'other route kept');
      },
    );

    test('refuses to start without enough free storage', () async {
      expect(
        () =>
            service(free: 10 * 1024 * 1024)
                .download(bundle, pkg(), onStatus: (_) {}),
        throwsA(isA<InsufficientStorageException>()),
      );
      expect(store.downloadedKeys, isEmpty);
    });

    test(
      'a failed region surfaces a friendly message and keeps the rest',
      () async {
        final plan = service().planFor(bundle, pkg())!;
        store.failKeys.add(plan.regions[1].key);

        await expectLater(
          service().download(bundle, pkg(), onStatus: (_) {}),
          throwsA(
            isA<OfflineDownloadFailed>().having(
              (e) => e.friendlyMessage,
              'friendlyMessage',
              contains('No internet'),
            ),
          ),
        );
        final s = await service().status(bundle, pkg());
        expect(s.state, OfflineMapState.partial);
        expect(s.completedRegions, 1);
      },
    );

    test('cancel stops a download that is in progress', () async {
      final svc = service();
      final plan = svc.planFor(bundle, pkg())!;
      store.stallKeys.add(plan.regions[1].key);

      final future = svc.download(bundle, pkg(), onStatus: (_) {});
      await pumpEventQueue();
      expect(store.downloadedKeys, hasLength(2));
      final cancelled = expectLater(
        future,
        throwsA(isA<OfflineDownloadCancelled>()),
      );
      await svc.cancel();
      await cancelled;
      expect(store.paused, hasLength(1));
    });

    test('reports a download that stops making progress', () async {
      final svc = OfflineMapService(
        store: store,
        storage: FakeDeviceStorage(),
        stallAfter: const Duration(milliseconds: 60),
      );
      store.stallKeys.add('overview');
      final updates = <OfflineMapStatus>[];
      final future = svc.download(bundle, pkg(), onStatus: updates.add);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(updates.last.stalled, isTrue);
      final cancelled = expectLater(
        future,
        throwsA(isA<OfflineDownloadCancelled>()),
      );
      await svc.cancel();
      await cancelled;
    });

    test('delete removes only this route', () async {
      store.seed({'route_id': 'synthetic', 'package_version': '1'});
      final other = store.seed({'route_id': 'x', 'package_version': '1'});
      await service().delete('synthetic');
      expect(store.regions.keys, [other]);
    });
  });
}
