import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../domain/stop_notifier.dart';

class LocalStopNotifier implements StopNotifier {
  LocalStopNotifier([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const _stopChannel = AndroidNotificationChannel(
    'stop_alerts',
    'Stop alerts',
    description: 'Upcoming stop and arrival alerts during a journey',
    importance: Importance.high,
  );
  static const _systemChannel = AndroidNotificationChannel(
    'system_alerts',
    'Journey warnings',
    description: 'GPS lost, off route and permission problems',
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
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null) onTap?.call(payload);
      },
    );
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
