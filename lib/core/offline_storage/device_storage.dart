import 'package:flutter/services.dart';

/// Reports free storage on the device.
abstract interface class DeviceStorage {
  /// Free bytes available to the app, or null when unknown.
  Future<int?> freeBytes();
}

/// Android implementation backed by `StatFs` in `MainActivity`.
class PlatformDeviceStorage implements DeviceStorage {
  const PlatformDeviceStorage();

  static const MethodChannel _channel = MethodChannel('driver_nav/device');

  @override
  Future<int?> freeBytes() async {
    try {
      return await _channel.invokeMethod<int>('freeBytes');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
