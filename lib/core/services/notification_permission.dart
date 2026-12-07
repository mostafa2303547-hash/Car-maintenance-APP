import 'package:permission_handler/permission_handler.dart';

/// Whether the phone lets the app show notifications.
enum DevicePermission {
  /// Allowed (also on Android 12 and older, which never ask).
  granted,

  /// Not allowed yet; the app may ask.
  denied,

  /// Refused for good or restricted: only the phone's settings can change
  /// it.
  blocked,
}

/// The phone's notification permission (Android 13+ and iOS ask the user).
/// Controllers get it through the constructor; tests pass a fake.
class NotificationPermission {
  const NotificationPermission();

  Future<DevicePermission> status() async =>
      _map(await Permission.notification.status);

  /// Shows the system prompt when the phone still allows asking.
  Future<DevicePermission> request() async =>
      _map(await Permission.notification.request());

  /// Opens this app's page in the phone's settings.
  Future<bool> openSettings() => openAppSettings();

  static DevicePermission _map(PermissionStatus status) {
    if (status.isGranted || status.isLimited || status.isProvisional) {
      return DevicePermission.granted;
    }
    if (status.isPermanentlyDenied || status.isRestricted) {
      return DevicePermission.blocked;
    }
    return DevicePermission.denied;
  }
}
