import 'package:flutter/services.dart';

/// Battery optimisation state. Aggressive battery savers (MIUI included)
/// can stop location updates while the screen is off.
abstract interface class DevicePower {
  /// Null when unknown.
  Future<bool?> isIgnoringBatteryOptimizations();
  Future<void> openBatterySettings();

  /// Shows Android's own prompt to let the app run in the background.
  Future<void> requestExemption();
}

class PlatformDevicePower implements DevicePower {
  const PlatformDevicePower();

  static const MethodChannel _channel = MethodChannel('driver_nav/device');

  @override
  Future<bool?> isIgnoringBatteryOptimizations() async {
    try {
      return await _channel.invokeMethod<bool>(
        'isIgnoringBatteryOptimizations',
      );
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<void> requestExemption() async {
    try {
      await _channel.invokeMethod<bool>('requestIgnoreBatteryOptimizations');
    } on PlatformException {
      // Nothing else to open.
    } on MissingPluginException {
      // Not on Android.
    }
  }

  @override
  Future<void> openBatterySettings() async {
    try {
      await _channel.invokeMethod<bool>('openBatterySettings');
    } on PlatformException {
      // Nothing else to open.
    } on MissingPluginException {
      // Not on Android.
    }
  }
}
