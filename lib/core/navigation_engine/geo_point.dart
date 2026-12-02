/// A WGS84 coordinate. Pure Dart so it can be used by tools and tests.
class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  bool get isValidWgs84 =>
      latitude.isFinite &&
      longitude.isFinite &&
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180;

  @override
  bool operator ==(Object other) =>
      other is GeoPoint &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  @override
  String toString() => 'GeoPoint($latitude, $longitude)';
}

/// Rough bounding box of India, used only to catch swapped lat/lon or
/// obviously wrong coordinates in configuration files.
class IndiaBounds {
  const IndiaBounds._();

  static const double minLatitude = 6.0;
  static const double maxLatitude = 37.5;
  static const double minLongitude = 68.0;
  static const double maxLongitude = 97.5;

  static bool contains(GeoPoint p) =>
      p.latitude >= minLatitude &&
      p.latitude <= maxLatitude &&
      p.longitude >= minLongitude &&
      p.longitude <= maxLongitude;
}
