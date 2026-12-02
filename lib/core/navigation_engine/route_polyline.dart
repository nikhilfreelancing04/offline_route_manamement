import 'dart:math' as math;

import 'geo_math.dart';
import 'geo_point.dart';

/// Result of projecting a point onto a [RoutePolyline].
class PolylineProjection {
  const PolylineProjection({
    required this.chainageMeters,
    required this.crossTrackMeters,
    required this.segmentIndex,
    required this.snappedPoint,
  });

  /// Distance along the route from its first point, metres.
  final double chainageMeters;

  /// Perpendicular distance from the point to the route line, metres.
  final double crossTrackMeters;

  /// Index of the segment (points[i] → points[i + 1]) the point snapped to.
  final int segmentIndex;

  /// Closest point on the route line.
  final GeoPoint snappedPoint;
}

/// Immutable route line with precomputed cumulative distances.
///
/// Chainage = metres along the line from the first point. All stop and
/// driver positions are compared by chainage so that alerts follow the road,
/// not straight-line distance.
class RoutePolyline {
  RoutePolyline._(this.points, this.cumulativeMeters);

  factory RoutePolyline(List<GeoPoint> points) {
    if (points.length < 2) {
      throw ArgumentError.value(
        points.length,
        'points',
        'A route polyline needs at least 2 points',
      );
    }
    final cumulative = List<double>.filled(points.length, 0);
    for (var i = 1; i < points.length; i++) {
      cumulative[i] =
          cumulative[i - 1] + GeoMath.haversineMeters(points[i - 1], points[i]);
    }
    return RoutePolyline._(
      List<GeoPoint>.unmodifiable(points),
      List<double>.unmodifiable(cumulative),
    );
  }

  final List<GeoPoint> points;
  final List<double> cumulativeMeters;

  double get lengthMeters => cumulativeMeters.last;
  GeoPoint get start => points.first;
  GeoPoint get end => points.last;

  /// Projects [p] onto the line.
  ///
  /// When [minChainage]/[maxChainage] are given, only segments overlapping
  /// that window are searched. Phase 5 uses this to search only ahead of the
  /// driver so that a parallel road or opposite carriageway cannot win.
  PolylineProjection project(
    GeoPoint p, {
    double? minChainage,
    double? maxChainage,
  }) {
    PolylineProjection? best;
    for (var i = 0; i < points.length - 1; i++) {
      final segStart = cumulativeMeters[i];
      final segEnd = cumulativeMeters[i + 1];
      if (minChainage != null && segEnd < minChainage) continue;
      if (maxChainage != null && segStart > maxChainage) continue;

      final candidate = _projectOnSegment(p, i);
      if (best == null || candidate.crossTrackMeters < best.crossTrackMeters) {
        best = candidate;
      }
    }
    // An empty window (e.g. beyond the end of the line) falls back to the
    // full line so callers always receive a projection.
    return best ?? project(p);
  }

  /// Point on the line at [chainageMeters] (clamped to the line).
  GeoPoint pointAt(double chainageMeters) {
    final c = chainageMeters.clamp(0.0, lengthMeters);
    var i = 0;
    while (i < points.length - 2 && cumulativeMeters[i + 1] < c) {
      i++;
    }
    final segLen = cumulativeMeters[i + 1] - cumulativeMeters[i];
    final t = segLen == 0 ? 0.0 : (c - cumulativeMeters[i]) / segLen;
    return _lerp(points[i], points[i + 1], t);
  }

  /// Direction of travel at [chainageMeters], degrees 0..360.
  double bearingAt(double chainageMeters) {
    final c = chainageMeters.clamp(0.0, lengthMeters);
    var i = 0;
    while (i < points.length - 2 && cumulativeMeters[i + 1] <= c) {
      i++;
    }
    // Skip zero-length segments so a duplicated vertex has a direction.
    var j = i + 1;
    while (j < points.length - 1 && points[j] == points[i]) {
      j++;
    }
    return GeoMath.bearingDegrees(points[i], points[j]);
  }

  /// The line from the origin up to [chainageMeters], for drawing the part
  /// already driven. Empty when [chainageMeters] is at or before the start.
  List<GeoPoint> pointsUpTo(double chainageMeters) {
    if (chainageMeters <= 0) return const [];
    final c = chainageMeters.clamp(0.0, lengthMeters);
    final out = <GeoPoint>[points.first];
    var i = 1;
    while (i < points.length && cumulativeMeters[i] < c) {
      out.add(points[i]);
      i++;
    }
    out.add(pointAt(c));
    return out;
  }

  /// Projects [p] onto segment [i] (points[i] → points[i + 1]).
  PolylineProjection projectOnSegment(GeoPoint p, int i) =>
      _projectOnSegment(p, i);

  PolylineProjection _projectOnSegment(GeoPoint p, int i) {
    final a = points[i];
    final b = points[i + 1];
    // Local equirectangular plane centred on segment start: accurate to well
    // under a metre for segment lengths found in road geometry.
    final cosLat = math.cos(GeoMath.toRadians(a.latitude));
    const r = GeoMath.earthRadiusMeters;
    double x(GeoPoint q) =>
        GeoMath.toRadians(q.longitude - a.longitude) * cosLat * r;
    double y(GeoPoint q) => GeoMath.toRadians(q.latitude - a.latitude) * r;

    final bx = x(b), by = y(b), px = x(p), py = y(p);
    final len2 = bx * bx + by * by;
    var t = len2 == 0 ? 0.0 : (px * bx + py * by) / len2;
    t = t.clamp(0.0, 1.0);
    final dx = px - t * bx;
    final dy = py - t * by;
    final segLen = cumulativeMeters[i + 1] - cumulativeMeters[i];
    return PolylineProjection(
      chainageMeters: cumulativeMeters[i] + t * segLen,
      crossTrackMeters: math.sqrt(dx * dx + dy * dy),
      segmentIndex: i,
      snappedPoint: _lerp(a, b, t),
    );
  }

  static GeoPoint _lerp(GeoPoint a, GeoPoint b, double t) => GeoPoint(
    a.latitude + (b.latitude - a.latitude) * t,
    a.longitude + (b.longitude - a.longitude) * t,
  );
}
