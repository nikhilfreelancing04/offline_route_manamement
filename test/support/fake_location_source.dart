import 'dart:async';

import 'package:driver_navigation_app/core/gps/location_fix.dart';
import 'package:driver_navigation_app/core/gps/location_source.dart';

class FakeLocationSource implements LocationSource {
  FakeLocationSource({this.access = LocationAccess.granted});

  LocationAccess access;
  int requests = 0;
  int settingsOpened = 0;
  final StreamController<LocationFix> controller =
      StreamController<LocationFix>.broadcast();

  void emit(LocationFix fix) => controller.add(fix);

  @override
  Future<LocationAccess> checkAccess() async => access;

  @override
  Future<LocationAccess> requestAccess() async {
    requests++;
    return access;
  }

  bool? lastBackground;

  @override
  Stream<LocationFix> fixes({
    bool keepRunningInBackground = false,
    String notificationTitle = 'Journey active',
    String notificationText = 'Following the route',
  }) {
    lastBackground = keepRunningInBackground;
    return controller.stream;
  }

  LocationFix? lastKnownFix;

  @override
  Future<LocationFix?> lastKnown() async => lastKnownFix;

  @override
  Future<void> openAppSettings() async => settingsOpened++;

  @override
  Future<void> openLocationSettings() async => settingsOpened++;
}
