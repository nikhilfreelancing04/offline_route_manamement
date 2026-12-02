import '../../../core/gps/location_fix.dart';
import '../../../core/navigation_engine/geo_math.dart';
import '../../../core/navigation_engine/route_polyline.dart';
import '../../route_map/domain/driver_marker.dart';
import 'navigation_tracker.dart';

/// Chooses what the journey map shows for the driver.
///
/// - Following the route: the puck sits on the route line (snapped), points
///   along the route, and the raw fix is shown beside it when they differ.
/// - Off route: the puck is the raw accepted fix.
/// - No accepted fix yet (indoors, cold start): the latest raw fix is shown
///   faded, or else the phone's last known position in grey.
DriverMarker? driverMarkerFor(
  NavigationSnapshot snap, {
  RoutePolyline? route,
  LocationFix? lastKnown,
  required DateTime now,
}) {
  final fix = snap.lastFix;
  final progress = snap.progress;
  final raw = snap.lastRawFix;
  final quality = snap.gps == GpsState.good
      ? DriverMarkerQuality.good
      : DriverMarkerQuality.uncertain;

  if (fix != null && progress != null) {
    final snapped = !progress.isOffRoute;
    final point = snapped ? progress.snappedPoint : fix.point;
    final heading =
        DriverMarker.headingFromFix(fix) ??
        (snapped && route != null
            ? route.bearingAt(progress.chainageMeters)
            : null);
    final rawPoint = raw?.point ?? fix.point;
    final showRaw =
        GeoMath.haversineMeters(rawPoint, point) >=
        DriverMarker.rawPointMinOffsetMeters;
    return DriverMarker(
      point: point,
      accuracyMeters: (raw ?? fix).accuracyMeters,
      headingDegrees: heading,
      quality: quality,
      rawPoint: showRaw ? rawPoint : null,
    );
  }

  if (raw != null) {
    return DriverMarker(
      point: raw.point,
      accuracyMeters: raw.accuracyMeters,
      headingDegrees: DriverMarker.headingFromFix(raw),
      quality: DriverMarkerQuality.uncertain,
    );
  }

  if (lastKnown != null) {
    return DriverMarker.fromFix(lastKnown, now: now, lastKnown: true);
  }
  return null;
}
