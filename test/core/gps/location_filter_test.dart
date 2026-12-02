import 'package:driver_navigation_app/core/gps/location_filter.dart';
import 'package:driver_navigation_app/core/gps/location_fix.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/synthetic_geometry.dart';

final t0 = DateTime.utc(2026, 1, 1, 8);
DateTime at(int s) => t0.add(Duration(seconds: s));

LocationFix fix(
  double north, {
  int second = 0,
  double accuracy = 5,
  bool mocked = false,
}) => LocationFix(
  point: offset(north, 0),
  time: at(second),
  accuracyMeters: accuracy,
  isMocked: mocked,
);

void main() {
  test('accepts a good fix', () {
    expect(LocationFilter().check(fix(0), now: t0), isNull);
  });

  test('rejects inaccurate, stale and mocked fixes', () {
    final f = LocationFilter();
    expect(f.check(fix(0, accuracy: 80), now: t0), FixRejection.inaccurate);
    expect(f.check(fix(0), now: at(30)), FixRejection.stale);
    expect(f.check(fix(0, mocked: true), now: t0), FixRejection.mocked);
    expect(
      LocationFilter(allowMocked: true).check(fix(0, mocked: true), now: t0),
      isNull,
    );
  });

  test('rejects a jump faster than any vehicle, accepts normal driving', () {
    final f = LocationFilter();
    expect(f.check(fix(0), now: t0), isNull);
    // 25 m in 1 s = 90 km/h.
    expect(f.check(fix(25, second: 1), now: at(1)), isNull);
    // 500 m in 1 s.
    expect(
      f.check(fix(525, second: 2), now: at(2)),
      FixRejection.impossibleJump,
    );
    // After a 20 s gap (a tunnel), 500 m is plausible again.
    expect(f.check(fix(525, second: 21), now: at(21)), isNull);
  });

  test('rejects fixes out of time order', () {
    final f = LocationFilter();
    expect(f.check(fix(0, second: 5), now: at(5)), isNull);
    expect(f.check(fix(10, second: 4), now: at(5)), FixRejection.stale);
  });
}
