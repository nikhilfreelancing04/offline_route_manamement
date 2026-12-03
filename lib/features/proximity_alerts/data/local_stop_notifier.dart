import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart' show Color;

import '../domain/stop_notifier.dart';

class LocalStopNotifier implements StopNotifier {
  LocalStopNotifier([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  /// Android fixes a channel's sound when the channel is first created, so
  /// adding sounds needs new channel ids. The old ones are removed.
  static const _oldChannelIds = ['stop_alerts', 'system_alerts'];

  /// Status-bar icon (white silhouette) and accent colour.
  static const _smallIcon = 'ic_stat_notify';
  static const _accent = Color(0xFF1565C0);

  static final _stopChannel = AndroidNotificationChannel(
    'stop_alerts_v2',
    'Stop alerts',
    description: 'Upcoming stop and arrival alerts during a journey',
    importance: Importance.high,
    sound: const RawResourceAndroidNotificationSound('stop_chime'),
    vibrationPattern: Int64List.fromList([0, 250, 150, 250]),
  );
  static final _systemChannel = AndroidNotificationChannel(
    'system_alerts_v2',
    'Journey warnings',
    description: 'GPS lost, off route and permission problems',
    importance: Importance.high,
    sound: const RawResourceAndroidNotificationSound('journey_warning'),
    vibrationPattern: Int64List.fromList([0, 400]),
  );

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> initialize({void Function(String payload)? onTap}) async {
    if (_initialized) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_smallIcon),
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null) onTap?.call(payload);
      },
    );
    for (final id in _oldChannelIds) {
      await _android?.deleteNotificationChannel(channelId: id);
    }
    await _android?.createNotificationChannel(_stopChannel);
    await _android?.createNotificationChannel(_systemChannel);
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async =>
      await _android?.requestNotificationsPermission() ?? false;

  @override
  Future<bool> areEnabled() async =>
      await _android?.areNotificationsEnabled() ?? false;

  @override
  Future<void> showStopAlert({
    required int id,
    required String title,
    required String body,
    required String payload,
  }) async {
    await initialize();
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      payload: payload,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _stopChannel.id,
          _stopChannel.name,
          channelDescription: _stopChannel.description,
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.navigation,
          icon: _smallIcon,
          color: _accent,
          sound: _stopChannel.sound,
          vibrationPattern: _stopChannel.vibrationPattern,
          styleInformation: BigTextStyleInformation(body),
        ),
      ),
    );
  }

  @override
  Future<void> showSystemAlert({
    required int id,
    required String title,
    required String body,
  }) async {
    await initialize();
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _systemChannel.id,
          _systemChannel.name,
          channelDescription: _systemChannel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: _smallIcon,
          color: _accent,
          sound: _systemChannel.sound,
          vibrationPattern: _systemChannel.vibrationPattern,
        ),
      ),
    );
  }

  @override
  Future<String?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp != true) return null;
    return details!.notificationResponse?.payload;
  }
}
