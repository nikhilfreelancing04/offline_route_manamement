import 'package:driver_navigation_app/core/gps/device_power.dart';

class FakeDevicePower implements DevicePower {
  FakeDevicePower({this.ignoring = true});
  bool? ignoring;
  int opened = 0;

  @override
  Future<bool?> isIgnoringBatteryOptimizations() async => ignoring;

  @override
  Future<void> openBatterySettings() async => opened++;

  int requested = 0;

  @override
  Future<void> requestExemption() async => requested++;
}
