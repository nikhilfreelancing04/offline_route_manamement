import 'package:driver_navigation_app/features/route_stops/domain/journey_readiness.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/synthetic_geometry.dart';
import 'route_repository_test.dart' show load, routeJson, stopJson;

Map<String, dynamic> mapSourced(String id, double north) => {
  ...stopJson(id, at: offset(north, 20), sequence: 1),
  'verification_status': 'map_sourced',
};

void main() {
  test('map-sourced stops alert only when the route is in test mode', () async {
    final normal = await load(
      route: routeJson(approved: false),
      geometry: straightNorth(),
      stops: [mapSourced('a', 3000)],
    );
    final blocked = JourneyReadiness.evaluate(normal);
    expect(blocked.canStartJourney, isFalse);
    expect(normal.isStopUsable(normal.stops.single), isFalse);

    final test = await load(
      route: {...routeJson(approved: false), 'test_mode': true},
      geometry: straightNorth(),
      stops: [mapSourced('a', 3000)],
    );
    final ready = JourneyReadiness.evaluate(test);
    expect(ready.canStartJourney, isTrue);
    expect(test.isStopUsable(test.stops.single), isTrue);
    expect(
      test.issues.any((i) => i.path == 'test_mode'),
      isTrue,
      reason: 'test mode is always reported',
    );
  });

  test('unverified stops never alert, even in test mode', () async {
    final test = await load(
      route: {...routeJson(approved: false), 'test_mode': true},
      geometry: straightNorth(),
      stops: [stopJson('u', at: offset(3000, 20), verified: false)],
    );
    expect(test.isStopUsable(test.stops.single), isFalse);
    expect(JourneyReadiness.evaluate(test).canStartJourney, isFalse);
  });
}
