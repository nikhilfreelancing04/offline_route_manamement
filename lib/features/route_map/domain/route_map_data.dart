import '../../../core/navigation_engine/geo_point.dart';
import '../../../core/navigation_engine/route_polyline.dart';
import '../../route_stops/domain/route_bundle.dart';
import '../../route_stops/domain/route_stop.dart';

/// Axis-aligned geographic bounds.
class GeoBounds {
  const GeoBounds({required this.southWest, required this.northEast});

  /// India, used as the camera fallback when no route geometry exists yet.
  /// This is a country-level view, not a route or stop coordinate.
  static const GeoBounds india = GeoBounds(
    southWest: GeoPoint(IndiaBounds.minLatitude, IndiaBounds.minLongitude),
    northEast: GeoPoint(IndiaBounds.maxLatitude, IndiaBounds.maxLongitude),
  );

  final GeoPoint southWest;
  final GeoPoint northEast;

  static GeoBounds? around(Iterable<GeoPoint> points) {
    final it = points.iterator;
    if (!it.moveNext()) return null;
    var minLat = it.current.latitude, maxLat = it.current.latitude;
    var minLng = it.current.longitude, maxLng = it.current.longitude;
    while (it.moveNext()) {
      final p = it.current;
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }
    return GeoBounds(
      southWest: GeoPoint(minLat, minLng),
      northEast: GeoPoint(maxLat, maxLng),
    );
  }
}

/// Map overlays for a route, as GeoJSON maps ready for a map SDK.
/// Pure Dart so it can be unit-tested without a map.
class RouteMapData {
  const RouteMapData({
    required this.routeLine,
    required this.endpoints,
    required this.stops,
    required this.bounds,
    required this.hasGeometry,
    required this.placedStopCount,
  });

  factory RouteMapData.fromBundle(RouteBundle bundle) {
    final polyline = bundle.polyline;
    final points = <GeoPoint>[];

    final routeFeatures = <Map<String, dynamic>>[];
    final endpointFeatures = <Map<String, dynamic>>[];
    if (polyline != null) {
      points.addAll(polyline.points);
      routeFeatures.add(
        _feature(_lineString(polyline.points), {
          'route_id': bundle.definition.routeId,
        }),
      );
      endpointFeatures
        ..add(
          _feature(_point(polyline.start), {
            'kind': 'origin',
            'label': bundle.definition.origin.name,
          }),
        )
        ..add(
          _feature(_point(polyline.end), {
            'kind': 'destination',
            'label': bundle.definition.destination.name,
          }),
        );
    }

    final stopFeatures = <Map<String, dynamic>>[];
    for (final stop in bundle.stops) {
      final p = stop.navigationPoint;
      if (p == null) continue;
      points.add(p);
      final placement = bundle.placements[stop.id];
      stopFeatures.add(
        _feature(_point(p), {
          'stop_id': stop.id,
          'label': stop.sequence == null
              ? stop.name
              : '${stop.sequence}. ${stop.name}',
          'category': stop.category.jsonValue,
          'verified': bundle.isStopUsable(stop),
          'on_corridor': placement?.onCorridor ?? false,
          'mandatory': stop.mandatory,
        }),
      );
    }

    return RouteMapData(
      routeLine: _collection(routeFeatures),
      endpoints: _collection(endpointFeatures),
      stops: _collection(stopFeatures),
      bounds: GeoBounds.around(points),
      hasGeometry: polyline != null,
      placedStopCount: stopFeatures.length,
    );
  }

  final Map<String, dynamic> routeLine;
  final Map<String, dynamic> endpoints;
  final Map<String, dynamic> stops;

  /// Bounds of everything drawn; null when nothing has coordinates.
  final GeoBounds? bounds;
  final bool hasGeometry;
  final int placedStopCount;

  GeoBounds get cameraBounds => bounds ?? GeoBounds.india;

  /// Colour per stop category, for a map `match` expression.
  static const Map<StopCategory, String> categoryColors = {
    StopCategory.fuelStation: '#E65100',
    StopCategory.foodSnacks: '#6A1B9A',
    StopCategory.snacksBreakfast: '#AD1457',
    StopCategory.foodRestArea: '#00695C',
  };

  /// The part of the route already driven, up to [chainageMeters], drawn
  /// grey over the route line. Empty before the driver has moved along it.
  static Map<String, dynamic> travelledLine(
    RoutePolyline? polyline,
    double? chainageMeters,
  ) {
    if (polyline == null || chainageMeters == null) return _collection([]);
    final pts = polyline.pointsUpTo(chainageMeters);
    if (pts.length < 2) return _collection([]);
    return _collection([_feature(_lineString(pts), {})]);
  }

  static Map<String, dynamic> _collection(List<Map<String, dynamic>> f) => {
    'type': 'FeatureCollection',
    'features': f,
  };

  static Map<String, dynamic> _feature(
    Map<String, dynamic> geometry,
    Map<String, dynamic> properties,
  ) => {'type': 'Feature', 'geometry': geometry, 'properties': properties};

  static Map<String, dynamic> _point(GeoPoint p) => {
    'type': 'Point',
    'coordinates': [p.longitude, p.latitude],
  };

  static Map<String, dynamic> _lineString(List<GeoPoint> pts) => {
    'type': 'LineString',
    'coordinates': [
      for (final p in pts) [p.longitude, p.latitude],
    ],
  };
}
