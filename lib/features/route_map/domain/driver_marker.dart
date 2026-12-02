import 'dart:math' as math;

import '../../../core/gps/location_fix.dart';
import '../../../core/navigation_engine/geo_math.dart';
import '../../../core/navigation_engine/geo_point.dart';

/// How much the driver's marker can be trusted.
enum DriverMarkerQuality {
  /// A recent fix that passed the GPS filter.
  good,

  /// Positions are arriving but are too coarse or too old to follow the
  /// route with; drawn faded.
  uncertain,

  /// The phone's last known position from before this screen opened; drawn
  /// grey until a live fix arrives.
  lastKnown,
}

/// What the map draws for the driver: a puck (an arrow when the direction is
/// known), a GPS accuracy ring and, while testing, the raw fix when the puck
/// is snapped onto the route.
class DriverMarker {
  const DriverMarker({
    required this.point,
    this.accuracyMeters,
    this.headingDegrees,
    this.quality = DriverMarkerQuality.good,
    this.rawPoint,
  });

  /// Below this speed the GPS course is noise, so no arrow is drawn from it.
  static const double minHeadingSpeedMps = 1.5;

  /// The raw fix is drawn only when it is this far from the puck.
  static const double rawPointMinOffsetMeters = 5;

  /// A live fix (no journey): good when it would pass the journey's GPS
  /// filter, uncertain otherwise.
  factory DriverMarker.fromFix(
    LocationFix fix, {
    required DateTime now,
    double maxAccuracyMeters = 50,
    Duration maxAge = const Duration(seconds: 10),
    bool lastKnown = false,
  }) {
    final fresh = now.difference(fix.time) <= maxAge;
    return DriverMarker(
      point: fix.point,
      accuracyMeters: fix.accuracyMeters,
      headingDegrees: headingFromFix(fix),
      quality: lastKnown
          ? DriverMarkerQuality.lastKnown
          : (fresh && fix.accuracyMeters <= maxAccuracyMeters
                ? DriverMarkerQuality.good
                : DriverMarkerQuality.uncertain),
    );
  }

  final GeoPoint point;
  final double? accuracyMeters;

  /// Direction of travel, degrees clockwise from north; null draws a dot.
  final double? headingDegrees;
  final DriverMarkerQuality quality;

  /// The unsnapped fix, set only when it is visibly away from [point].
  final GeoPoint? rawPoint;

  /// Map image for the puck: an arrow when the direction is known, grey
  /// for a last known position.
  String get iconName =>
      '${headingDegrees == null ? 'driver-dot' : 'driver-arrow'}'
      '${quality == DriverMarkerQuality.lastKnown ? '-grey' : ''}';

  static double? headingFromFix(LocationFix fix) {
    final speed = fix.speedMps;
    final heading = fix.headingDegrees;
    if (heading == null || speed == null || speed < minHeadingSpeedMps) {
      return null;
    }
    return heading;
  }

  /// GeoJSON for the puck and accuracy ring, plus a separate raw-fix point.
  ///
  /// `accuracy_px22` is the accuracy radius in screen pixels at zoom 22, so
  /// a map style can scale the ring with zoom using an exponential
  /// interpolation (pixels double with each zoom level).
  Map<String, dynamic> toGeoJson() => {
    'type': 'FeatureCollection',
    'features': [
      {
        'type': 'Feature',
        'geometry': _point(point),
        'properties': {
          'role': 'puck',
          'quality': quality.name,
          'icon': iconName,
          'heading': headingDegrees ?? 0,
          'accuracy_px22': accuracyMeters == null
              ? 0
              : accuracyPixelsAtZoom22(accuracyMeters!, point.latitude),
        },
      },
      if (rawPoint != null)
        {
          'type': 'Feature',
          'geometry': _point(rawPoint!),
          'properties': {'role': 'raw'},
        },
    ],
  };

  static const Map<String, dynamic> emptyGeoJson = {
    'type': 'FeatureCollection',
    'features': <Object>[],
  };

  /// MapLibre uses 512 px tiles: one pixel covers
  /// 78271.517 · cos(latitude) / 2^zoom metres.
  static double accuracyPixelsAtZoom22(double meters, double latitude) {
    final metersPerPixel =
        78271.517 * math.cos(GeoMath.toRadians(latitude)) / math.pow(2, 22);
    return meters / metersPerPixel;
  }

  static Map<String, dynamic> _point(GeoPoint p) => {
    'type': 'Point',
    'coordinates': [p.longitude, p.latitude],
  };

  @override
  bool operator ==(Object other) =>
      other is DriverMarker &&
      other.point == point &&
      other.accuracyMeters == accuracyMeters &&
      other.headingDegrees == headingDegrees &&
      other.quality == quality &&
      other.rawPoint == rawPoint;

  @override
  int get hashCode =>
      Object.hash(point, accuracyMeters, headingDegrees, quality, rawPoint);
}
