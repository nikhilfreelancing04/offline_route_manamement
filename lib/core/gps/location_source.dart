import 'location_fix.dart';

/// Device location. Implemented with geolocator on Android and with a fake
/// in tests.
abstract interface class LocationSource {
  Future<LocationAccess> checkAccess();

  /// Shows the system permission prompt when Android still allows it.
  Future<LocationAccess> requestAccess();

  /// Fixes about once a second until the subscription is cancelled.
  ///
  /// With [keepRunningInBackground] the stream runs as an Android
  /// foreground service with an ongoing notification, so it continues with
  /// the screen off or another app in front.
  Stream<LocationFix> fixes({
    bool keepRunningInBackground = false,
    String notificationTitle = 'Journey active',
    String notificationText = 'Following the route',
  });

  Future<void> openAppSettings();
  Future<void> openLocationSettings();
}
