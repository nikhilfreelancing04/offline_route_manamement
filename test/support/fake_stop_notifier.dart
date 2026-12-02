import 'package:driver_navigation_app/features/proximity_alerts/domain/stop_notifier.dart';

class FakeStopNotifier implements StopNotifier {
  FakeStopNotifier({this.allowed = true});
  bool allowed;
  final List<({int id, String title, String body, String payload})> stopAlerts =
      [];
  final List<String> systemAlerts = [];

  @override
  Future<void> initialize({void Function(String payload)? onTap}) async {}

  @override
  Future<bool> requestPermission() async => allowed;

  @override
  Future<bool> areEnabled() async => allowed;

  @override
  Future<void> showStopAlert({
    required int id,
    required String title,
    required String body,
    required String payload,
  }) async =>
      stopAlerts.add((id: id, title: title, body: body, payload: payload));

  @override
  Future<void> showSystemAlert({
    required int id,
    required String title,
    required String body,
  }) async => systemAlerts.add(title);

  @override
  Future<String?> launchPayload() async => null;
}
