import 'package:geolocator/geolocator.dart';

import '../navigation_engine/geo_point.dart';
import 'location_fix.dart';
import 'location_source.dart';

class GeolocatorLocationSource implements LocationSource {
  const GeolocatorLocationSource();

  @override
  Future<LocationAccess> checkAccess() async =>
      _map(await Geolocator.checkPermission());

  @override
  Future<LocationAccess> requestAccess() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return _map(permission);
  }

  Future<LocationAccess> _map(LocationPermission permission) async {
    switch (permission) {
      case LocationPermission.denied:
        return LocationAccess.denied;
      case LocationPermission.deniedForever:
        return LocationAccess.deniedForever;
      case LocationPermission.unableToDetermine:
        return LocationAccess.denied;
      case LocationPermission.whileInUse:
      case LocationPermission.always:
        break;
    }
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationAccess.serviceDisabled;
    }
    if (await Geolocator.getLocationAccuracy() ==
        LocationAccuracyStatus.reduced) {
      return LocationAccess.approximateOnly;
    }
    return LocationAccess.granted;
  }

  @override
  Stream<LocationFix> fixes({
    bool keepRunningInBackground = false,
    String notificationTitle = 'Journey active',
    String notificationText = 'Following the route',
  }) => Geolocator.getPositionStream(
    locationSettings: AndroidSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      intervalDuration: const Duration(seconds: 1),
      distanceFilter: 0,
      foregroundNotificationConfig: keepRunningInBackground
          ? ForegroundNotificationConfig(
              notificationTitle: notificationTitle,
              notificationText: notificationText,
              notificationChannelName: 'Journey tracking',
              enableWakeLock: true,
              setOngoing: true,
            )
          : null,
    ),
  ).map(_toFix);

  @override
  Future<LocationFix?> lastKnown() async {
    try {
      final p = await Geolocator.getLastKnownPosition();
      return p == null ? null : _toFix(p);
    } on Exception {
      return null;
    }
  }

  static LocationFix _toFix(Position p) => LocationFix(
    point: GeoPoint(p.latitude, p.longitude),
    time: p.timestamp,
    accuracyMeters: p.accuracy,
    speedMps: p.speed >= 0 ? p.speed : null,
    speedAccuracyMps: p.speedAccuracy > 0 ? p.speedAccuracy : null,
    headingDegrees: p.heading >= 0 ? p.heading : null,
    isMocked: p.isMocked,
  );

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}
