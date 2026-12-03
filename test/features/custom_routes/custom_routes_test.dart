import 'dart:io';

import 'package:driver_navigation_app/core/database/app_database.dart';
import 'package:driver_navigation_app/core/navigation_engine/geo_point.dart';
import 'package:driver_navigation_app/features/custom_routes/data/custom_route_files.dart';
import 'package:driver_navigation_app/features/custom_routes/data/osrm_road_router.dart';
import 'package:driver_navigation_app/features/custom_routes/domain/custom_route_draft.dart';
import 'package:driver_navigation_app/features/custom_routes/domain/road_router.dart';
import 'package:driver_navigation_app/features/custom_routes/presentation/custom_route_providers.dart';
import 'package:driver_navigation_app/features/journeys/data/journey_repository.dart';
import 'package:driver_navigation_app/features/journeys/presentation/journey_providers.dart';
import 'package:driver_navigation_app/features/navigation/presentation/navigation_providers.dart';
import 'package:driver_navigation_app/features/offline_maps/presentation/offline_map_providers.dart';
import 'package:driver_navigation_app/features/route_stops/domain/journey_readiness.dart';
import 'package:driver_navigation_app/features/route_stops/domain/route_stop.dart';
import 'package:driver_navigation_app/features/route_stops/presentation/route_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_offline_tile_store.dart';
import '../../support/synthetic_geometry.dart';
import '../route_stops/route_repository_test.dart' show MemorySource;

/// Returns a straight 10 km road north of the first waypoint.
class FakeRoadRouter implements RoadRouter {
  int calls = 0;
  RoadRouteException? fail;

  @override
  Future<RoadRoute> route(List<GeoPoint> waypoints) async {
    calls++;
    if (fail != null) throw fail!;
    final pts = straightNorth();
    return RoadRoute(points: pts, distanceMeters: 10000, durationSeconds: 900);
  }
}

/// A bundled index with no routes would fail to parse, so tests serve one
/// small company route next to the driver's.
Map<String, String> bundledFiles() => {
  'routes/index.json': '{"schema_version":1,"routes":["routes/c.json"]}',
  'routes/c.json': CustomRouteFiles.routeJson(draft('company'))
      .replaceAll('"created_by_driver":true', '"created_by_driver":false'),
};

CustomRouteDraft draft(String id, {List<CustomStop> stops = const []}) =>
    CustomRouteDraft(
      routeId: id,
      name: 'Depot to Yard',
      start: PickedPlace(name: 'Depot', point: offset(0, 0)),
      destination: PickedPlace(name: 'Yard', point: offset(10000, 0)),
      stops: stops,
    );

CustomStop stop(
  String id,
  double north,
  double east, {
  bool mandatory = false,
}) => CustomStop(
  id: id,
  name: 'Stop $id',
  category: StopCategory.fuelStation,
  point: offset(north, east),
  mandatory: mandatory,
);

void main() {
  final now = DateTime.utc(2026, 12, 3, 6);

  group('OSRM response', () {
    test('parses the line in lat/lng order with distance and time', () {
      final r = OsrmRoadRouter.parseResponse(200, '''
        {"code":"Ok","routes":[{"distance":1234.5,"duration":120,
          "geometry":{"type":"LineString","coordinates":[[73.8,18.5],[73.81,18.51]]}}]}
      ''');
      expect(r.points.first, const GeoPoint(18.5, 73.8));
      expect(r.distanceMeters, 1234.5);
      expect(r.durationSeconds, 120);
    });

    test('explains when no road connects the points', () {
      expect(
        () => OsrmRoadRouter.parseResponse(200, '{"code":"NoRoute"}'),
        throwsA(
          isA<RoadRouteException>().having(
            (e) => e.message,
            'message',
            contains('No road'),
          ),
        ),
      );
      expect(
        () => OsrmRoadRouter.parseResponse(502, 'Bad gateway'),
        throwsA(isA<RoadRouteException>()),
      );
    });
  });

  test('draft survives a JSON round trip', () {
    final d = draft(
      'r1',
      stops: [stop('a', 2000, 10, mandatory: true)],
    ).copyWith(via: [offset(5000, 0)]);
    final back = CustomRouteDraft.fromJson(d.toJson());
    expect(back.name, d.name);
    expect(back.via.single, d.via.single);
    expect(back.stops.single.mandatory, isTrue);
    expect(back.stops.single.point, d.stops.single.point);
  });

  group('with a database', () {
    late AppDatabase db;
    late ProviderContainer container;
    late FakeRoadRouter router;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      router = FakeRoadRouter();
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          journeyRepositoryProvider.overrideWithValue(JourneyRepository(db)),
          routeConfigSourceProvider.overrideWithValue(
            MemorySource(bundledFiles()),
          ),
          roadRouterProvider.overrideWithValue(router),
          clockProvider.overrideWithValue(() => now),
          offlineTileStoreProvider.overrideWithValue(FakeOfflineTileStore()),
          deviceStorageProvider.overrideWithValue(FakeDeviceStorage()),
        ],
      );
    });
    tearDown(() async {
      container.dispose();
      await db.close();
    });

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test(
      'a saved driver route loads like a bundled one and is ready',
      () async {
        final store = container.read(customRouteStoreProvider);
        await store.save(
          draft(
            'mine',
            stops: [stop('near', 3000, 40), stop('far', 6000, 900)],
          ),
          geometry: straightNorth(),
          now: now,
        );
        final routes = await container.read(routesProvider.future);
        expect(routes.routes.map((r) => r.definition.routeId), [
          'company',
          'mine',
        ]);
        final mine = routes.routes.last;
        expect(mine.definition.createdByDriver, isTrue);
        expect(mine.hasErrors, isFalse, reason: mine.issues.join('\n'));
        expect(mine.placements['near']!.onCorridor, isTrue);
        expect(mine.placements['far']!.onCorridor, isFalse);
        expect(mine.isStopUsable(mine.stops.first), isTrue);

        final readiness = JourneyReadiness.evaluate(mine);
        expect(readiness.canStartJourney, isTrue);

        // Its map package is served too, so the offline map can download.
        final pkg = await container.read(mapPackageProvider('mine').future);
        expect(pkg.package?.packageVersion, 'driver-1');
      },
    );

    test('a driver-placed stop never alerts on a company route', () async {
      final company = (await container.read(routesProvider.future))
          .routes
          .single;
      expect(company.definition.createdByDriver, isFalse);
      const s = RouteStop(
        id: 'x',
        name: 'x',
        category: StopCategory.fuelStation,
        location: GeoPoint(20, 78),
        accessPoint: StopAccessPoint(),
        address: null,
        description: null,
        sequence: null,
        notificationEnabled: true,
        notificationRadiusMeters: 1000,
        arrivalRadiusMeters: 100,
        mandatory: false,
        instructions: null,
        verificationStatus: VerificationStatus.driverPlaced,
        verifiedBy: null,
        verifiedAt: null,
      );
      expect(company.isStopUsable(s), isFalse);
    });

    test(
      'route editor: tap start and destination, route, save, select',
      () async {
        final provider = routeEditorProvider(null);
        final sub = container.listen(provider, (_, _) {});
        final c = container.read(provider.notifier);
        expect(container.read(provider).target, PickTarget.start);

        c.pick(offset(0, 0));
        expect(container.read(provider).target, PickTarget.destination);
        expect(router.calls, 0);
        c.pick(offset(10000, 0));
        await settle();
        var s = container.read(provider);
        expect(s.target, PickTarget.via);
        expect(router.calls, 1);
        expect(s.road, isNotNull);
        expect(s.effectiveName, 'Start to Destination');
        expect(s.canSave, isTrue);

        // A via point goes between start and destination.
        c.pick(offset(5000, 50));
        await settle();
        expect(container.read(provider).via, hasLength(1));
        expect(router.calls, 2);

        c.setName('Morning run');
        final id = await c.save();
        expect(id, s.routeId);
        final stored = await container.read(customRouteStoreProvider).load(id!);
        expect(stored!.draft.name, 'Morning run');
        expect(stored.draft.via, hasLength(1));
        expect(await db.setting(selectedRouteKey), id);
        final primary = await container.read(primaryRouteProvider.future);
        expect(primary!.definition.routeId, id);
        sub.close();
      },
    );

    test('route editor: shows the router error and cannot save', () async {
      router.fail = const RoadRouteException('No internet.');
      final provider = routeEditorProvider(null);
      final sub = container.listen(provider, (_, _) {});
      final c = container.read(provider.notifier)
        ..pick(offset(0, 0))
        ..pick(offset(10000, 0));
      await settle();
      final s = container.read(provider);
      expect(s.routeError, 'No internet.');
      expect(s.canSave, isFalse);
      expect(await c.save(), isNull);
      sub.close();
    });

    test('stop editor adds, edits and removes stops, saved at once', () async {
      await container
          .read(customRouteStoreProvider)
          .save(draft('mine'), geometry: straightNorth(), now: now);
      final provider = stopEditorProvider('mine');
      final sub = container.listen(provider, (_, _) {});
      await settle();
      final c = container.read(provider.notifier);

      final check = c.check(offset(4000, 500))!;
      expect(check.onRoute, isFalse);
      expect(check.distanceFromRouteMeters, closeTo(500, 2));
      expect(check.chainageMeters, closeTo(4000, 2));

      final s = c.newStopAt(check.nearestRoutePoint);
      expect(await c.upsert(s), isTrue);
      expect(await c.upsert(s.copyWith(name: 'Fuel')), isTrue);
      var stored = await container.read(customRouteStoreProvider).load('mine');
      expect(stored!.draft.stops.single.name, 'Fuel');
      expect(stored.draft.revision, 3);

      final bundle = await container.read(routeByIdProvider('mine').future);
      expect(bundle!.stops.single.name, 'Fuel');
      expect(bundle.placements[s.id]!.onCorridor, isTrue);

      expect(await c.remove(s.id), isTrue);
      stored = await container.read(customRouteStoreProvider).load('mine');
      expect(stored!.draft.stops, isEmpty);
      sub.close();
    });

    test('routes with an open journey cannot be changed or deleted', () async {
      await container
          .read(customRouteStoreProvider)
          .save(draft('mine'), geometry: straightNorth(), now: now);
      final bundle = await container.read(routeByIdProvider('mine').future);
      await JourneyRepository(db).startOrResume(bundle!, now: now);

      final provider = stopEditorProvider('mine');
      final sub = container.listen(provider, (_, _) {});
      await settle();
      final c = container.read(provider.notifier);
      expect(await c.upsert(c.newStopAt(offset(1000, 0))), isFalse);
      expect(container.read(provider).error, contains('End the journey'));

      final actions = container.read(routeActionsProvider);
      expect(await actions.delete('mine'), contains('End the journey'));
      expect(await actions.select('company'), contains('another route'));
      expect(
        (await container.read(primaryRouteProvider.future))!.definition.routeId,
        'mine',
      );
      sub.close();
    });

    test('deleting a route removes it and its selection', () async {
      await container
          .read(customRouteStoreProvider)
          .save(draft('mine'), geometry: straightNorth(), now: now);
      final actions = container.read(routeActionsProvider);
      expect(await actions.select('mine'), isNull);
      expect(await actions.delete('mine'), isNull);
      expect(await db.setting(selectedRouteKey), isNull);
      final routes = await container.read(routesProvider.future);
      expect(routes.routes.map((r) => r.definition.routeId), ['company']);
    });
  });

  test('upgrading a version 1 database adds the new tables', () async {
    final dir = await Directory.systemTemp.createTemp('dbmig');
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    await db.customStatement('DROP TABLE custom_routes');
    await db.customStatement('DROP TABLE app_settings');
    await db.customStatement('PRAGMA user_version = 1');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    await db.setSetting('k', 'v');
    expect(await db.setting('k'), 'v');
    expect(await db.select(db.customRoutes).get(), isEmpty);
    await db.close();
    await dir.delete(recursive: true);
  });
}
