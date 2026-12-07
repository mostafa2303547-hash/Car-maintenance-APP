import 'dart:async';

import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/features/home/controllers/reminder_source.dart';

/// [ReminderSource] for tests: [reminders] per car id. [watched] records the
/// car each subscription was made for.
class FakeReminderSource implements ReminderSource {
  FakeReminderSource([Map<String, List<UpcomingReminder>>? reminders])
    : reminders = reminders ?? {};

  final Map<String, List<UpcomingReminder>> reminders;
  final List<Car> watched = [];

  /// Set to make the next watch fail.
  Object? error;

  @override
  Stream<List<UpcomingReminder>> watchReminders(String uid, Car car) {
    watched.add(car);
    if (error != null) return Stream.error(error!);
    return Stream.value(reminders[car.id] ?? const []);
  }
}
