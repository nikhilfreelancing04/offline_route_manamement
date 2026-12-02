import 'dart:math' as math;

import '../../../core/navigation_engine/geo_point.dart';
import '../../../core/navigation_engine/route_polyline.dart';
import '../../route_map/domain/route_map_data.dart';
import 'map_package.dart';

/// One offline region to download: a bounding box and zoom range.
class PlannedRegion {
  const PlannedRegion({
    required this.key,
    required this.bounds,
    required this.minZoom,
    required this.maxZoom,
    required this.tileCount,
  });

  /// Stable identifier within a package, e.g. `overview` or `corridor-03`.
  final String key;
  final GeoBounds bounds;
  final int minZoom;
  final int maxZoom;
  final int tileCount;
}

class CorridorPlan {
  const CorridorPlan(this.regions, {required this.estimatedBytes});
  final List<PlannedRegion> regions;
  final int estimatedBytes;
  int get tileCount => regions.fold(0, (s, r) => s + r.tileCount);
}

/// Splits a route into download regions that each respect the tile limit:
/// one low-zoom overview of the whole route plus corridor boxes along it.
class CorridorPlanner {
  const CorridorPlanner();

  static const double _metersPerDegLat = 111320;
  static const double _minChunkMeters = 250;

  CorridorPlan plan(RoutePolyline route, MapPackage pkg) {
    final regions = <PlannedRegion>[];

    final whole = _expand(
      GeoBounds.around(route.points)!,
      pkg.overview.bufferMeters,
    );
    regions.add(
      PlannedRegion(
        key: 'overview',
        bounds: whole,
        minZoom: pkg.overview.minZoom,
        maxZoom: pkg.overview.maxZoom,
        tileCount: tileCount(whole, pkg.overview.minZoom, pkg.overview.maxZoom),
      ),
    );

    final boxes = <GeoBounds>[];
    for (
      var start = 0.0;
      start < route.lengthMeters;
      start += pkg.chunkLengthMeters
    ) {
      final end = math.min(start + pkg.chunkLengthMeters, route.lengthMeters);
      _split(route, start, end, pkg, boxes);
    }
    for (var i = 0; i < boxes.length; i++) {
      regions.add(
        PlannedRegion(
          key: 'corridor-${(i + 1).toString().padLeft(2, '0')}',
          bounds: boxes[i],
          minZoom: pkg.corridor.minZoom,
          maxZoom: pkg.corridor.maxZoom,
          tileCount: tileCount(
            boxes[i],
            pkg.corridor.minZoom,
            pkg.corridor.maxZoom,
          ),
        ),
      );
    }

    final tiles = regions.fold(0, (s, r) => s + r.tileCount);
    return CorridorPlan(
      List.unmodifiable(regions),
      estimatedBytes: tiles * pkg.estimatedBytesPerTile,
    );
  }

  void _split(
    RoutePolyline route,
    double start,
    double end,
    MapPackage pkg,
    List<GeoBounds> out,
  ) {
    final box = _expand(
      GeoBounds.around(_pointsBetween(route, start, end))!,
      pkg.corridor.bufferMeters,
    );
    final tiles = tileCount(box, pkg.corridor.minZoom, pkg.corridor.maxZoom);
    if (tiles <= pkg.maxTilesPerRegion || end - start <= _minChunkMeters) {
      out.add(box);
      return;
    }
    final mid = (start + end) / 2;
    _split(route, start, mid, pkg, out);
    _split(route, mid, end, pkg, out);
  }

  static List<GeoPoint> _pointsBetween(
    RoutePolyline r,
    double start,
    double end,
  ) {
    final pts = <GeoPoint>[r.pointAt(start)];
    for (var i = 0; i < r.points.length; i++) {
      final c = r.cumulativeMeters[i];
      if (c > start && c < end) pts.add(r.points[i]);
    }
    pts.add(r.pointAt(end));
    return pts;
  }

  static GeoBounds _expand(GeoBounds b, double meters) {
    final dLat = meters / _metersPerDegLat;
    final midLat = (b.southWest.latitude + b.northEast.latitude) / 2;
    final dLng = meters / (_metersPerDegLat * math.cos(midLat * math.pi / 180));
    return GeoBounds(
      southWest: GeoPoint(
        b.southWest.latitude - dLat,
        b.southWest.longitude - dLng,
      ),
      northEast: GeoPoint(
        b.northEast.latitude + dLat,
        b.northEast.longitude + dLng,
      ),
    );
  }

  /// Number of slippy-map tiles covering [b] across [minZoom]..[maxZoom].
  static int tileCount(GeoBounds b, int minZoom, int maxZoom) {
    var total = 0;
    for (var z = minZoom; z <= maxZoom; z++) {
      final x1 = _tileX(b.southWest.longitude, z);
      final x2 = _tileX(b.northEast.longitude, z);
      final y1 = _tileY(b.northEast.latitude, z);
      final y2 = _tileY(b.southWest.latitude, z);
      total += (x2 - x1 + 1) * (y2 - y1 + 1);
    }
    return total;
  }

  static int _tileX(double lon, int z) {
    final n = 1 << z;
    return ((lon + 180) / 360 * n).floor().clamp(0, n - 1);
  }

  static int _tileY(double lat, int z) {
    final n = 1 << z;
    final r = lat * math.pi / 180;
    final y = (1 - math.log(math.tan(r) + 1 / math.cos(r)) / math.pi) / 2 * n;
    return y.floor().clamp(0, n - 1);
  }
}
