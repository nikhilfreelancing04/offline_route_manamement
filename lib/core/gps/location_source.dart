import 'location_fix.dart';

/// Device location. Implemented with geolocator on Android and with a fake
/// in tests.
abstract interface class LocationSource {
  Future<LocationAccess> checkAccess();

  /// Shows the system permission prompt when Android still allows it.
  Future<LocationAccess> requestAccess();

  /// Fixes about once a second until the subscription is cancelled.
  Stream<LocationFix> fixes();

  Future<void> openAppSettings();
  Future<void> openLocationSettings();
}
