import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// One place for creating, showing, scheduling and cancelling local reminders.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    final localTimezone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(localTimezone.identifier));

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _plugin.initialize(settings: settings);
    // No prompt at launch: More > Notifications asks the first time the
    // user turns reminders on (NotificationPermission).
    _initialized = true;
  }

  Future<void> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.requestNotificationsPermission();

    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);
  }

  Future<void> sendTestNotification({
    required String title,
    required String body,
    required String channelName,
    required String channelDescription,
    required bool isArabic,
  }) async {
    await _plugin.show(
      id: 900000,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          isArabic ? 'maintenance_ar' : 'maintenance_en',
          channelName,
          channelDescription: channelDescription,
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  /// Shows a reminder at [date]. With [repeatMonthly] the phone shows it
  /// again on the same day of every month at the same time, even when the
  /// app is never opened; [date]'s day must then be 28 or less (iOS skips
  /// months without that day).
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime date,
    required bool isArabic,
    required String channelName,
    required String channelDescription,
    bool repeatMonthly = false,
  }) async {
    final scheduledDate = tz.TZDateTime.from(date, tz.local);
    if (!scheduledDate.isAfter(tz.TZDateTime.now(tz.local))) return;

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          isArabic ? 'maintenance_ar' : 'maintenance_en',
          channelName,
          channelDescription: channelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: repeatMonthly
          ? DateTimeComponents.dayOfMonthAndTime
          : null,
    );
  }

  /// Shows a reminder right away, for a part that is already due or
  /// approaching when the app looks.
  Future<void> showNow({
    required int id,
    required String title,
    required String body,
    required bool isArabic,
    required String channelName,
    required String channelDescription,
  }) {
    return _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          isArabic ? 'maintenance_ar' : 'maintenance_en',
          channelName,
          channelDescription: channelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  /// Cancels the scheduled reminders; ones already shown stay in the
  /// notification tray.
  Future<void> cancelScheduled() => _plugin.cancelAllPendingNotifications();

  /// Cancels the scheduled reminders and clears the shown ones (sign out,
  /// notifications off).
  Future<void> cancelAll() => _plugin.cancelAll();

  Future<List<PendingNotificationRequest>> pendingNotifications() =>
      _plugin.pendingNotificationRequests();
}
