import 'dart:convert';

import 'package:driver_navigation_app/core/gps/location_filter.dart';
import 'package:driver_navigation_app/core/gps/location_fix.dart';
import 'package:driver_navigation_app/core/navigation_engine/geo_point.dart';
import 'package:driver_navigation_app/core/navigation_engine/route_geometry_codec.dart';
import 'package:driver_navigation_app/core/database/app_database.dart';
import 'package:driver_navigation_app/features/journeys/data/journey_repository.dart';
import 'package:driver_navigation_app/features/journeys/presentation/journey_providers.dart';
import 'package:driver_navigation_app/features/navigation/domain/navigation_tracker.dart';
import 'package:driver_navigation_app/features/navigation/presentation/navigation_providers.dart';
import 'package:driver_navigation_app/features/navigation/presentation/navigation_screen.dart';
import 'package:driver_navigation_app/features/route_map/presentation/map_providers.dart';
import 'package:driver_navigation_app/features/route_stops/presentation/route_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_device_power.dart';
import '../../support/fake_location_source.dart';
import '../../support/fake_stop_notifier.dart';
import '../../support/synthetic_geometry.dart';
import '../route_stops/route_repository_test.dart'
    show MemorySource, load, routeJson, stopJson;

final t0 = DateTime.utc(2026, 1, 1, 8);
DateTime at(int s) => t0.add(Duration(seconds: s));

LocationFix fixAt(GeoPoint p, int second, {double accuracy = 5}) =>
    LocationFix(point: p, time: at(second), accuracyMeters: accuracy);

final stops = [
  stopJson('near', at: offset(3000, 20), sequence: 1),
  stopJson('far', at: offset(7000, 20), sequence: 2),
  stopJson('unverified', at: offset(5000, 20), sequence: 3, verified: false),
  stopJson('off_corridor', at: offset(6000, 800), sequence: 4),
];

void main() {
  group('NavigationTracker', () {
    test('lists verified on-corridor stops ahead, nearest first', () async {
      final bundle = await load(geometry: straightNorth(), stops: stops);
      final tracker = NavigationTracker(bundle)..start(at(0));
      final snap = tracker.onFix(fixAt(offset(1000, 0), 0), at(0));

      expect(snap.gps, GpsState.good);
      expect(snap.upcoming.map((u) => u.stop.id), ['near', 'far']);
      expect(snap.nextStop!.alongRouteMeters, closeTo(2000, 5));
      expect(snap.progress!.remainingMeters, closeTo(9000, 5));
    });

    test('drops a stop once the driver is past its arrival radius', () async {
      final bundle = await load(geometry: straightNorth(), stops: stops);
      final tracker = NavigationTracker(bundle)..start(at(0));
      var s = 0;
      for (var n = 1000.0; n <= 3200; n += 25) {
        tracker.onFix(fixAt(offset(n, 0), s), at(s));
        s++;
      }
      expect(tracker.snapshot.nextStop!.stop.id, 'far');
    });

    test('reports weak GPS after 30 s without a good fix', () async {
      final bundle = await load(geometry: straightNorth(), stops: stops);
      final tracker = NavigationTracker(bundle)..start(at(0));
      expect(tracker.tick(at(10)).gps, GpsState.searching);
      expect(tracker.tick(at(31)).gps, GpsState.weak);

      tracker.onFix(fixAt(offset(100, 0), 32), at(32));
      expect(tracker.snapshot.gps, GpsState.good);
      // Inaccurate fixes do not count as good.
      final snap = tracker.onFix(
        fixAt(offset(120, 0), 40, accuracy: 120),
        at(40),
      );
      expect(snap.lastRejection, FixRejection.inaccurate);
      expect(tracker.tick(at(62)).gps, GpsState.weak);
    });

    test(
      'shows speed only with good accuracy and reported speed accuracy',
      () async {
        final bundle = await load(geometry: straightNorth(), stops: stops);
        final tracker = NavigationTracker(bundle)..start(at(0));
        final withSpeed = tracker.onFix(
          LocationFix(
            point: offset(100, 0),
            time: at(0),
            accuracyMeters: 5,
            speedMps: 20,
            speedAccuracyMps: 1,
          ),
          at(0),
        );
        expect(withSpeed.speedMps, 20);
        final noAccuracy = tracker.onFix(
          LocationFix(
            point: offset(120, 0),
            time: at(1),
            accuracyMeters: 5,
            speedMps: 20,
          ),
          at(1),
        );
        expect(noAccuracy.speedMps, isNull);
      },
    );
  });

  group('NavigationScreen', () {
    Map<String, String> files() => {
      'routes/index.json': jsonEncode({
        'schema_version': 1,
        'routes': ['routes/synthetic.json'],
      }),
      'routes/synthetic.json': jsonEncode(routeJson()),
      'stops/synthetic_stops.json': jsonEncode({
        'schema_version': 1,
        'route_id': 'synthetic',
        'stops': stops,
      }),
      'routes/synthetic.geojson': RouteGeometryCodec.toGeoJson(straightNorth()),
    };

    late AppDatabase db;
    late FakeStopNotifier notifier;
    late FakeDevicePower power;
    setUp(() {
      power = FakeDevicePower();
      db = AppDatabase(NativeDatabase.memory());
      notifier = FakeStopNotifier();
    });
    tearDown(() => db.close());

    Future<FakeLocationSource> pump(
      WidgetTester tester, {
      LocationAccess access = LocationAccess.granted,
      DateTime Function()? clock,
    }) async {
      final source = FakeLocationSource(access: access);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            routeConfigSourceProvider.overrideWithValue(MemorySource(files())),
            mapRenderingEnabledProvider.overrideWithValue(false),
            locationSourceProvider.overrideWithValue(source),
            clockProvider.overrideWithValue(clock ?? () => at(0)),
            appDatabaseProvider.overrideWithValue(db),
            journeyRepositoryProvider.overrideWithValue(JourneyRepository(db)),
            stopNotifierProvider.overrideWithValue(notifier),
            devicePowerProvider.overrideWithValue(power),
          ],
          child: const MaterialApp(
            home: NavigationScreen(routeId: 'synthetic'),
          ),
        ),
      );
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
      return source;
    }

    testWidgets('follows fixes: next stop, remaining distance, off route', (
      tester,
    ) async {
      var now = at(0);
      final source = await pump(tester, clock: () => now);
      expect(find.text('Finding your position…'), findsOneWidget);
      expect(source.lastBackground, isTrue, reason: 'foreground service');
      expect(find.textContaining('no turn-by-turn'), findsOneWidget);

      source.emit(fixAt(offset(1000, 0), 0));
      await tester.pump();
      await tester.pump();
      expect(find.text('Next stop: Stop near'), findsOneWidget);
      expect(find.text('2.0 km along the route'), findsOneWidget);
      expect(find.text('9.0 km'), findsOneWidget);
      expect(find.text('±5 m'), findsOneWidget);

      for (var s = 1; s <= 3; s++) {
        // Turned onto a side road: 100 m further from the route every 10 s.
        now = at(s * 10);
        source.emit(fixAt(offset(1000 + s * 100.0, s * 100.0), s * 10));
        await tester.pump();
        await tester.pump();
      }
      expect(find.text('Off route'), findsOneWidget);

      // Close the screen so the 5 s timer is cancelled.
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('raises one stop alert at 1 km and records it', (tester) async {
      var now = at(0);
      final source = await pump(tester, clock: () => now);
      Future<void> drive(double north, int second) async {
        now = at(second);
        await tester.runAsync(() async {
          source.emit(fixAt(offset(north, 0), second));
          // Let the database transaction finish.
          await Future<void>.delayed(const Duration(milliseconds: 50));
        });
        await tester.pump();
      }

      var s = 0;
      for (var n = 1500.0; n <= 2400; n += 25) {
        await drive(n, s++);
      }
      expect(notifier.stopAlerts, hasLength(1));
      final alert = notifier.stopAlerts.single;
      expect(alert.title, 'Upcoming Route Stop');
      expect(alert.body, startsWith('Stop near is 975 m ahead'));
      expect(alert.payload, contains('"stop_id":"near"'));
      expect(find.textContaining('Upcoming Route Stop'), findsOneWidget);

      final events = await tester.runAsync(
        () => db.select(db.notificationEvents).get(),
      );
      expect(events, hasLength(1));

      // Arrive at the stop and complete it.
      for (var n = 2425.0; n <= 3000; n += 25) {
        await drive(n, s++);
      }
      expect(notifier.stopAlerts.last.title, 'Arrived: Stop near');
      expect(find.text('At Stop near'), findsOneWidget);
      await tester.runAsync(() async {
        await tester.tap(find.text('Complete stop'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();
      expect(find.text('At Stop near'), findsNothing);
      expect(find.text('Next stop: Stop far'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
      'battery saver: asks Android once, shows no warning on the journey',
      (tester) async {
        tester.view.physicalSize = const Size(720, 1600);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        power.ignoring = false;
        await pump(tester);
        expect(find.textContaining('Battery saver'), findsNothing);
        expect(power.requested, 1);
        expect(find.text('Finding your position…'), findsOneWidget);
        expect(find.textContaining('no turn-by-turn'), findsOneWidget);

        // Reopening the journey the same week does not ask again.
        await tester.pumpWidget(const SizedBox());
        await pump(tester);
        expect(power.requested, 1);
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets('explains why GPS is weak indoors', (tester) async {
      var now = at(0);
      final source = await pump(tester, clock: () => now);
      now = at(1);
      source.emit(fixAt(offset(1000, 0), 1, accuracy: 120));
      await tester.pump();
      await tester.pump();
      now = at(35);
      await tester.pump(const Duration(seconds: 6));
      expect(find.text('GPS too inaccurate'), findsOneWidget);
      expect(find.textContaining('±120 m'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('explains a blocked permission and opens settings', (
      tester,
    ) async {
      final source = await pump(tester, access: LocationAccess.deniedForever);
      expect(find.text('Location permission blocked'), findsOneWidget);
      await tester.tap(find.text('Open settings'));
      expect(source.settingsOpened, 1);
    });

    testWidgets('asks for precise location when only approximate is allowed', (
      tester,
    ) async {
      await pump(tester, access: LocationAccess.approximateOnly);
      expect(find.text('Precise location needed'), findsOneWidget);
    });
  });
}
