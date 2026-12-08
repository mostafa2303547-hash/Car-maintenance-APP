import 'dart:async';

import '../../../core/data/repositories.dart';
import '../../../core/models/built_in_categories.dart';
import '../../../core/models/car.dart';
import '../../../core/models/category.dart';
import '../../../core/models/part.dart';
import '../../../core/models/part_status.dart';
import '../../../core/services/reminder_calculator.dart';

export '../../../core/services/reminder_calculator.dart' show ReminderReason;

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

/// The selected car's parts, each run through [ReminderCalculator]. Parts
/// of a deleted custom category and parts without an interval are left
/// out, as on the Maintenance tab.
class CalculatorReminderSource implements ReminderSource {
  CalculatorReminderSource(
    this._repositories, {
    this.calculator = const ReminderCalculator(),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final Repositories _repositories;
  final ReminderCalculator calculator;
  final DateTime Function() _now;

  @override
  Stream<List<UpcomingReminder>> watchReminders(String uid, Car car) {
    final parts = _repositories.part(uid).watchParts(car.id);
    final categories = _repositories.category(uid).watchCategories(car.id);
    late final StreamController<List<UpcomingReminder>> out;
    StreamSubscription<List<Part>>? partsSub;
    StreamSubscription<List<Category>>? categoriesSub;
    List<Part>? latestParts;
    List<Category>? latestCategories;

    void emit() {
      final p = latestParts;
      final c = latestCategories;
      if (p == null || c == null) return;
      out.add(remindersFor(car, p, c));
    }

    out = StreamController<List<UpcomingReminder>>(
      onListen: () {
        partsSub = parts.listen((value) {
          latestParts = value;
          emit();
        }, onError: out.addError);
        categoriesSub = categories.listen((value) {
          latestCategories = value;
          emit();
        }, onError: out.addError);
      },
      onCancel: () async {
        await partsSub?.cancel();
        await categoriesSub?.cancel();
      },
    );
    return out.stream;
  }

  /// [parts] of [car] as Home's reminders, in the parts' order.
  List<UpcomingReminder> remindersFor(
    Car car,
    List<Part> parts,
    List<Category> categories,
  ) {
    final custom = {for (final c in categories) c.id: c.name};
    final today = _now();
    return [
      for (final part in parts)
        if ((BuiltInCategories.all.contains(part.category) ||
                custom.containsKey(part.category)) &&
            ReminderCalculator.hasInterval(part))
          _toUpcoming(
            part,
            calculator.forPart(part, car, today: today),
            custom[part.category],
          ),
    ];
  }

  static UpcomingReminder _toUpcoming(
    Part part,
    Reminder reminder,
    String? customName,
  ) => UpcomingReminder(
    partId: part.id,
    partName: part.name,
    category: part.category,
    customCategoryName: customName,
    status: reminder.status,
    reason: reminder.reason,
    kmLeft: reminder.kmLeft,
    daysLeft: reminder.daysLeft,
    dueDate: reminder.dueDate,
  );
}
