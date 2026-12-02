/// Posts local notifications. Implemented with flutter_local_notifications
/// on device and with a fake in tests. Works offline: nothing leaves the
/// phone.
abstract interface class StopNotifier {
  Future<void> initialize({void Function(String payload)? onTap});

  /// Asks for POST_NOTIFICATIONS on Android 13+. True when allowed.
  Future<bool> requestPermission();

  Future<bool> areEnabled();

  Future<void> showStopAlert({
    required int id,
    required String title,
    required String body,
    required String payload,
  });

  /// GPS lost, off route and similar.
  Future<void> showSystemAlert({
    required int id,
    required String title,
    required String body,
  });

  /// Payload of the notification that launched the app, if any.
  Future<String?> launchPayload();
}

/// Stable 31-bit notification id from text (FNV-1a), so the same stop and
/// alert type always reuse one notification slot.
int notificationIdFor(String key) {
  var hash = 0x811c9dc5;
  for (final unit in key.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash & 0x7fffffff;
}
