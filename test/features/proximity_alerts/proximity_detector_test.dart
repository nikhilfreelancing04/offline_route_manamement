import 'package:driver_navigation_app/features/journeys/domain/journey_stop_state.dart';
import 'package:driver_navigation_app/features/proximity_alerts/domain/proximity_detector.dart';
import 'package:driver_navigation_app/features/proximity_alerts/domain/stop_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/synthetic_geometry.dart';

TrackedStop stop(
  String id,
  double chainage, {
  int sequence = 1,
  JourneyStopState state = JourneyStopState.pending,
  bool mandatory = false,
  bool notify = true,
  double east = 20,
}) => TrackedStop(
  stopId: id,
  sequence: sequence,
  chainageMeters: chainage,
  point: offset(chainage, east),
  state: state,
  mandatory: mandatory,
  notificationEnabled: notify,
  notificationRadiusMeters: 1000,
  arrivalRadiusMeters: 100,
);

/// Drives north along a straight synthetic route, applying transitions to
/// the stops like the app does. Returns every transition in order.
List<StopTransition> drive(
  ProximityDetector d,
  Map<String, TrackedStop> stops, {
  required double from,
  required double to,
  double step = 25,
}) {
  final all = <StopTransition>[];
  for (var c = from; c <= to; c += step) {
    final ts = d.evaluate(
      stops: stops.values,
      driverChainage: c,
      position: offset(c, 0),
    );
    for (final t in ts) {
      stops[t.stopId] = stops[t.stopId]!.withState(t.to);
    }
    all.addAll(ts);
  }
  return all;
}

void main() {
  test('alerts once at 1 km, then arrives, with two-fix confirmation', () {
    final d = ProximityDetector();
    final stops = {'a': stop('a', 5000)};
    final ts = drive(d, stops, from: 3000, to: 5000);

    expect(ts.map((t) => t.kind), [
      TransitionKind.approach,
      TransitionKind.arrival,
    ]);
    // Second fix inside 1 km (first is at exactly 1000 m).
    expect(ts.first.alongRouteMeters, closeTo(975, 0.1));
    expect(stops['a']!.state, JourneyStopState.arrived);
  });

  test('one fix inside the radius is not enough', () {
    final d = ProximityDetector();
    final s = [stop('a', 5000)];
    expect(
      d.evaluate(stops: s, driverChainage: 4050, position: offset(4050, 0)),
      isEmpty,
    );
    // Noise puts the next fix back outside: counter resets.
    expect(
      d.evaluate(stops: s, driverChainage: 3900, position: offset(3900, 0)),
      isEmpty,
    );
    expect(
      d.evaluate(stops: s, driverChainage: 4050, position: offset(4050, 0)),
      isEmpty,
    );
  });

  test('a stop across the road is not "arrived" until reached by road', () {
    final d = ProximityDetector();
    // The stop is 80 m away in a straight line but 2 km back along the
    // route (e.g. the other side of a divided highway after a U-turn).
    final s = stop('a', 2000, east: 0);
    for (var i = 0; i < 3; i++) {
      final ts = d.evaluate(
        stops: [s],
        driverChainage: 4000,
        position: offset(2000, 80),
      );
      expect(ts.where((t) => t.kind == TransitionKind.arrival), isEmpty);
    }
  });

  test('a stop reached directly gets no late approach alert', () {
    final d = ProximityDetector();
    final stops = {'a': stop('a', 1000)};
    // GPS returns already at the stop.
    final ts = drive(d, stops, from: 950, to: 1000);
    expect(ts.map((t) => t.kind), [TransitionKind.arrival]);
  });

  test('optional stop passed by 300 m is skipped; mandatory asks once', () {
    final d = ProximityDetector();
    final stops = {
      'opt': stop('opt', 2000, sequence: 1, notify: false, east: 500),
      'man': stop('man', 2000, sequence: 2, mandatory: true, east: 500),
    };
    final ts = drive(d, stops, from: 1500, to: 3000);
    expect(
      ts.where((t) => t.kind == TransitionKind.autoSkip).map((t) => t.stopId),
      ['opt'],
    );
    expect(
      ts
          .where((t) => t.kind == TransitionKind.passedMandatory)
          .map((t) => t.stopId),
      ['man'],
    );
    expect(stops['opt']!.state, JourneyStopState.skipped);
    expect(stops['man']!.state, JourneyStopState.notified);
  });

  test('nearby stops each get their own alert, in sequence order', () {
    final d = ProximityDetector();
    final stops = {
      'b': stop('b', 5300, sequence: 2),
      'a': stop('a', 5200, sequence: 1),
    };
    final ts = drive(d, stops, from: 3000, to: 4500);
    final approaches = ts.where((t) => t.kind == TransitionKind.approach);
    expect(approaches.map((t) => t.stopId), ['a', 'b']);
  });

  test('notification disabled stops never raise an approach alert', () {
    final d = ProximityDetector();
    final stops = {'a': stop('a', 5000, notify: false)};
    final ts = drive(d, stops, from: 3000, to: 4800);
    expect(ts, isEmpty);
  });

  test('notification ids are stable and positive', () {
    expect(
      notificationIdFor('j/a/approach'),
      notificationIdFor('j/a/approach'),
    );
    expect(
      notificationIdFor('j/a/approach'),
      isNot(notificationIdFor('j/a/arrival')),
    );
    expect(notificationIdFor('x'), greaterThanOrEqualTo(0));
  });
}
