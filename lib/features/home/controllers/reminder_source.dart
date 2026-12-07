import '../../../core/models/car.dart';
import '../../../core/models/part_status.dart';

/// Which limit comes first for a part: its km interval or its time interval.
enum ReminderReason { km, time }

/// One part's reminder, as Home shows it.
class UpcomingReminder {
  const UpcomingReminder({
    required this.partId,
    required this.partName,
    required this.category,
    this.customCategoryName,
    required this.status,
    required this.reason,
    this.kmLeft,
    this.daysLeft,
    this.dueDate,
  });

  final String partId;
  final String partName;

  /// A BuiltInCategories key or a custom category id.
  final String category;

  /// The user's name for a custom category; null for a built-in one.
  final String? customCategoryName;
  final PartStatus status;
  final ReminderReason reason;

  /// Km until the part is due (negative when over). Null without a km
  /// interval.
  final int? kmLeft;

  /// Days until the part is due. Null when it cannot be estimated (a km-only
  /// part on a car without km per week).
  final int? daysLeft;

  /// The earlier of the km and time due dates, when known.
  final DateTime? dueDate;
}

/// Gives Home the selected car's part reminders, in any order.
abstract interface class ReminderSource {
  Stream<List<UpcomingReminder>> watchReminders(String uid, Car car);
}

/// Shows no reminders until the reminder calculator lands.
// TODO(3.1): replace with a source that reads PartRepository.watchParts and
// runs each part through ReminderCalculator (status, kmLeft, dueDate, reason).
class PendingReminderSource implements ReminderSource {
  const PendingReminderSource();

  @override
  Stream<List<UpcomingReminder>> watchReminders(String uid, Car car) =>
      Stream.value(const []);
}
