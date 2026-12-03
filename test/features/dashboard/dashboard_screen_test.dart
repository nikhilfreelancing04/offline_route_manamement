import 'dart:io';

import 'package:driver_navigation_app/app.dart';
import 'package:driver_navigation_app/core/database/app_database.dart';
import 'package:driver_navigation_app/features/journeys/data/journey_repository.dart';
import 'package:driver_navigation_app/features/journeys/presentation/journey_providers.dart';
import 'package:driver_navigation_app/features/navigation/presentation/navigation_providers.dart';
import 'package:driver_navigation_app/features/offline_maps/presentation/offline_map_providers.dart';
import 'package:driver_navigation_app/features/route_map/presentation/map_providers.dart';
import 'package:driver_navigation_app/features/route_stops/data/route_repository.dart';
import 'package:driver_navigation_app/features/route_stops/presentation/route_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_location_source.dart';
import '../../support/fake_offline_tile_store.dart';
import '../../support/fake_stop_notifier.dart';

/// Serves the real bundled JSON from memory (file IO is not allowed inside
/// widget tests' fake async zone).
class PreloadedSource implements RouteConfigSource {
  PreloadedSource(String root)
    : _files = {
        for (final f in Directory(
          root,
        ).listSync(recursive: true).whereType<File>())
          f.path.substring(root.length + 1).replaceAll(r'\', '/'): f
              .readAsStringSync(),
      };
  final Map<String, String> _files;
  @override
  Future<String?> read(String relativePath) async => _files[relativePath];
}

void main() {
  testWidgets('dashboard shows the route and keeps the journey locked', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          routeConfigSourceProvider.overrideWithValue(
            PreloadedSource('assets/data'),
          ),
          mapRenderingEnabledProvider.overrideWithValue(false),
          offlineTileStoreProvider.overrideWithValue(FakeOfflineTileStore()),
          deviceStorageProvider.overrideWithValue(FakeDeviceStorage()),
          stopNotifierProvider.overrideWithValue(FakeStopNotifier()),
          locationSourceProvider.overrideWithValue(FakeLocationSource()),
          appDatabaseProvider.overrideWithValue(db),
          journeyRepositoryProvider.overrideWithValue(JourneyRepository(db)),
        ],
        child: const DriverNavigationApp(),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.text('Baner to Khed Shivapur'), findsOneWidget);
    expect(find.text('Journey in progress'), findsNothing);
    // Location permission is asked as soon as the app opens.
    expect(find.text('Allowed'), findsOneWidget);

    await tester.tap(find.text('Journey history'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(find.textContaining('No journeys yet'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Baner, Pune, Maharashtra, India'), findsOneWidget);
    expect(find.textContaining('TEST DATA'), findsOneWidget);

    // Test mode with map-sourced stops lets a test journey start.
    final start = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Start journey'),
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      ),
    );
    expect(start.onPressed, isNotNull);

    // With the route line, the offline map can be planned and downloaded.
    expect(find.text('Not downloaded'), findsOneWidget);
    await tester.tap(find.text('Offline map'));
    await tester.pumpAndSettle();
    expect(find.textContaining('tiles in'), findsOneWidget);
    final download = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Download offline map'),
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      ),
    );
    expect(download.onPressed, isNotNull);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Routes list: pick a route or create one by tapping the map.
    await tester.tap(find.text('Change'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(find.text('Routes'), findsOneWidget);
    expect(find.textContaining('Test route'), findsOneWidget);
    await tester.tap(find.text('New route'));
    await tester.pumpAndSettle();
    expect(find.text('Tap the map where the route starts.'), findsOneWidget);
    final next = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Next: add stops'),
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      ),
    );
    expect(next.onPressed, isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Route details'));
    await tester.tap(find.text('Route details'));
    await tester.pumpAndSettle();
    expect(find.text('IndianOil – Ambegaon'), findsOneWidget);
    expect(find.text('Map data'), findsNWidgets(7));
    expect(find.text('Unverified'), findsNothing);

    await tester.tap(
      find.textContaining('Tap to open the full map'),
      warnIfMissed: false, // The tap lands on the card's InkWell.
    );
    await tester.pumpAndSettle();
    expect(find.text('Route map'), findsOneWidget);
    expect(find.textContaining('Route line not supplied yet'), findsNothing);
    expect(find.textContaining('have no coordinates'), findsNothing);
  });
}
