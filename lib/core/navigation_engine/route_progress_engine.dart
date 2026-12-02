import 'geo_point.dart';
import 'route_polyline.dart';

/// The driver's position relative to the route.
class RouteProgress {
  const RouteProgress({
    required this.chainageMeters,
    required this.crossTrackMeters,
    required this.remainingMeters,
    required this.snappedPoint,
    required this.isOffRoute,
    required this.atDestination,
  });

  /// Metres along the route from the origin.
  final double chainageMeters;

  /// Distance from the route line.
  final double crossTrackMeters;
  final double remainingMeters;
  final GeoPoint snappedPoint;

  /// True after several fixes in a row beyond the off-route threshold.
  final bool isOffRoute;
  final bool atDestination;
}

/// Follows the driver along a [RoutePolyline], one accepted fix at a time.
///
/// Each fix is projected only onto a window just behind and ahead of the
/// last position, so an opposite carriageway, a parallel service road or a
/// later part of the route that passes close by cannot capture the driver.
/// When the window match is poor the whole route is searched, which handles
/// the first fix and the driver rejoining elsewhere.
class RouteProgressEngine {
  RouteProgressEngine(
    this.route, {
    required this.corridorWidthMeters,
    required this.offRouteThresholdMeters,
    this.backtrackMeters = 150,
    this.lookAheadMeters = 500,
    this.maxSpeedMps = 50,
    this.offRouteAfterFixes = 3,
    this.onRouteAfterFixes = 2,
    this.destinationRadiusMeters = 50,
    this.typicalSpeedMps = 15,
    this.backwardPenalty = 0.5,
    this.forwardPenalty = 0.05,
  });

  final RoutePolyline route;
  final double corridorWidthMeters;
  final double offRouteThresholdMeters;
  final double backtrackMeters;
  final double lookAheadMeters;
  final double maxSpeedMps;
  final int offRouteAfterFixes;
  final int onRouteAfterFixes;
  final double destinationRadiusMeters;

  /// Advance per second assumed when scoring candidates (54 km/h).
  final double typicalSpeedMps;

  /// Metres of cross-track equivalent per metre of backward movement.
  final double backwardPenalty;

  /// Metres of cross-track equivalent per metre beyond the expected advance.
  final double forwardPenalty;

  double? _chainage;
  DateTime? _time;
  bool _offRoute = false;
  int _outsideCount = 0;
  int _insideCount = 0;

  double? get chainageMeters => _chainage;

  /// Restores the last known chainage, e.g. after the app restarts.
  void resumeAt(double chainageMeters) {
    _chainage = chainageMeters.clamp(0, route.lengthMeters).toDouble();
    _time = null;
  }

  RouteProgress update(GeoPoint position, DateTime time) {
    var p = _windowed(position, time) ?? route.project(position);
    if (p.crossTrackMeters > offRouteThresholdMeters && _chainage != null) {
      // Poor match in the window: maybe the driver rejoined further on.
      final global = route.project(position);
      if (global.crossTrackMeters <= corridorWidthMeters) p = global;
    }

    if (p.crossTrackMeters > offRouteThresholdMeters) {
      _outsideCount++;
      _insideCount = 0;
      if (_outsideCount >= offRouteAfterFixes) _offRoute = true;
    } else if (p.crossTrackMeters <= corridorWidthMeters) {
      _insideCount++;
      _outsideCount = 0;
      if (_insideCount >= onRouteAfterFixes) _offRoute = false;
    }

    // While off route keep the last on-route chainage, so stops are not
    // passed or reached by a projection from a road the route does not use.
    if (!_offRoute || _chainage == null) {
      _chainage = p.chainageMeters;
    }
    _time = time;

    final chainage = _chainage!;
    final remaining = route.lengthMeters - chainage;
    return RouteProgress(
      chainageMeters: chainage,
      crossTrackMeters: p.crossTrackMeters,
      remainingMeters: remaining,
      snappedPoint: _offRoute ? route.pointAt(chainage) : p.snappedPoint,
      isOffRoute: _offRoute,
      atDestination:
          !_offRoute &&
          remaining <= destinationRadiusMeters &&
          p.crossTrackMeters <= corridorWidthMeters,
    );
  }

  PolylineProjection? _windowed(GeoPoint position, DateTime time) {
    final last = _chainage;
    if (last == null) return null;
    final seconds = _time == null
        ? 60.0
        : (time.difference(_time!).inMilliseconds / 1000).clamp(0, 3600);
    final minC = last - backtrackMeters;
    final maxC = last + lookAheadMeters + maxSpeedMps * seconds;
    final expected = last + typicalSpeedMps * seconds;

    // Score each segment's projection: distance from the line, plus a
    // penalty for moving backwards or jumping further ahead than expected.
    // Where two carriageways or a loop lie side by side, this keeps the
    // driver on the part of the route that continues their movement.
    PolylineProjection? best;
    var bestScore = double.infinity;
    final c = route.cumulativeMeters;
    for (var i = 0; i < route.points.length - 1; i++) {
      if (c[i + 1] < minC || c[i] > maxC) continue;
      final p = route.projectOnSegment(position, i);
      final back = last - p.chainageMeters;
      final ahead = p.chainageMeters - expected;
      final score =
          p.crossTrackMeters +
          (back > 0 ? backwardPenalty * back : 0) +
          (ahead > 0 ? forwardPenalty * ahead : 0);
      if (score < bestScore) {
        bestScore = score;
        best = p;
      }
    }
    return best;
  }
}
