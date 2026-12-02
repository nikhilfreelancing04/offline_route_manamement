import 'dart:io';

import 'package:driver_navigation_app/app.dart';
import 'package:driver_navigation_app/features/route_map/presentation/map_providers.dart';
import 'package:driver_navigation_app/features/route_stops/data/route_repository.dart';
import 'package:driver_navigation_app/features/route_stops/presentation/route_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          routeConfigSourceProvider.overrideWithValue(
            PreloadedSource('assets/data'),
          ),
          mapRenderingEnabledProvider.overrideWithValue(false),
        ],
        child: const DriverNavigationApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Baner to Khed Shivapur'), findsOneWidget);
    expect(find.text('Baner, Pune, Maharashtra, India'), findsOneWidget);
    expect(find.text('0 verified'), findsOneWidget);

    final start = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Start journey'),
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      ),
    );
    expect(start.onPressed, isNull);

    await tester.tap(find.text('Route details'));
    await tester.pumpAndSettle();
    expect(find.text('IndianOil – Ambegaon'), findsOneWidget);
    expect(find.text('Unverified'), findsNWidgets(5));

    await tester.tap(find.textContaining('Tap to open the map'));
    await tester.pumpAndSettle();
    expect(find.text('Route map'), findsOneWidget);
    expect(find.textContaining('Route line not supplied yet'), findsOneWidget);
    expect(
      find.textContaining('5 stop(s) have no coordinates'),
      findsOneWidget,
    );
  });
}
