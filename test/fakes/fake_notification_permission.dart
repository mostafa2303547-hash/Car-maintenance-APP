import 'package:car_maintenance/core/services/notification_permission.dart';

/// [NotificationPermission] for tests: [device] is what the phone says;
/// [answer] is what the user picks in the system prompt.
class FakeNotificationPermission implements NotificationPermission {
  FakeNotificationPermission({
    this.device = DevicePermission.granted,
    this.answer = DevicePermission.granted,
  });

  DevicePermission device;
  DevicePermission answer;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<DevicePermission> status() async => device;

  @override
  Future<DevicePermission> request() async {
    requests++;
    device = answer;
    return device;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}
