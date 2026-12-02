import 'package:driver_navigation_app/core/navigation_engine/route_polyline.dart';
import 'package:driver_navigation_app/core/navigation_engine/route_progress_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/synthetic_geometry.dart';

final t0 = DateTime.utc(2026, 1, 1, 8);
DateTime at(int s) => t0.add(Duration(seconds: s));

RouteProgressEngine engine(RoutePolyline line) => RouteProgressEngine(
  line,
  corridorWidthMeters: 60,
  offRouteThresholdMeters: 75,
);

void main() {
  test('tracks chainage and remaining distance on a straight route', () {
    final e = engine(RoutePolyline(straightNorth()));
    final p = e.update(offset(2500, 10), at(0));
    expect(p.chainageMeters, closeTo(2500, 2));
    expect(p.crossTrackMeters, closeTo(10, 1));
    expect(p.remainingMeters, closeTo(7500, 3));
    expect(p.isOffRoute, isFalse);
    expect(p.atDestination, isFalse);
  });

  test('stays on its own carriageway of a U-turn 40 m apart', () {
    final line = RoutePolyline(uTurn());
    final e = engine(line);
    // Leg 2 runs 40 m east. After a clean start, fixes drift to 22 m east,
    // closer to leg 2 than to leg 1.
    for (var s = 0; s <= 40; s++) {
      final p = e.update(offset(s * 25.0 + 1000, s < 5 ? 0 : 22), at(s));
      expect(
        p.chainageMeters,
        lessThan(5000),
        reason: 'fix $s must stay on leg 1, not snap to leg 2',
      );
    }
    // Continue round the U-turn and back south on leg 2.
    var s = 41;
    for (var north = 2000.0; north <= 5000; north += 25) {
      e.update(offset(north, 0), at(s++));
    }
    e.update(offset(5000, 40), at(s++));
    // Now drifting 18 m east: closer to leg 1, but the driver is on leg 2.
    for (var north = 4975.0; north >= 4000; north -= 25) {
      final p = e.update(offset(north, 18), at(s++));
      expect(p.chainageMeters, greaterThan(5000), reason: 'on leg 2 now');
    }
  });

  test('declares off route only after 3 fixes and rejoins after 2', () {
    final e = engine(RoutePolyline(straightNorth()));
    var s = 0;
    for (var n = 0.0; n < 1000; n += 25) {
      e.update(offset(n, 0), at(s++));
    }
    expect(e.update(offset(1000, 200), at(s++)).isOffRoute, isFalse);
    expect(e.update(offset(1010, 210), at(s++)).isOffRoute, isFalse);
    final off = e.update(offset(1020, 220), at(s++));
    expect(off.isOffRoute, isTrue);
    expect(off.chainageMeters, closeTo(1010, 15), reason: 'held while off');

    expect(e.update(offset(1100, 5), at(s++)).isOffRoute, isTrue);
    final back = e.update(offset(1120, 5), at(s++));
    expect(back.isOffRoute, isFalse);
    expect(back.chainageMeters, closeTo(1120, 3));
  });

  test('a single noisy fix does not trigger off route', () {
    final e = engine(RoutePolyline(straightNorth()));
    e.update(offset(100, 0), at(0));
    expect(e.update(offset(125, 120), at(1)).isOffRoute, isFalse);
    expect(e.update(offset(150, 0), at(2)).isOffRoute, isFalse);
    expect(e.update(offset(175, 120), at(3)).isOffRoute, isFalse);
  });

  test('reaches the destination at the end of the line', () {
    final e = engine(RoutePolyline(straightNorth()));
    expect(e.update(offset(9970, 5), at(0)).atDestination, isTrue);
  });

  test('rejoining further along is found by the full search', () {
    final e = engine(RoutePolyline(straightNorth()));
    e.update(offset(1000, 0), at(0));
    final p = e.update(offset(8000, 0), at(5));
    expect(p.chainageMeters, closeTo(8000, 3));
    expect(p.isOffRoute, isFalse);
  });
}
