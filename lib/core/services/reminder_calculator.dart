// The reminder math from CLAUDE.md ("Reminder rules"). Pure Dart: no Flutter,
// no Firebase. Every screen and the notification scheduler use this class;
// the formulas are not repeated anywhere else.
//
// Choices that CLAUDE.md leaves open, used everywhere below:
// - Days are whole calendar days, rounded half up (52.5 -> 53, 43.75 -> 44).
// - Day counts use UTC dates, so a daylight saving change never shifts a day.
// - Months are calendar months, with the day clamped (31 Jan + 1 = 28 Feb).
// - "Today" is always passed in; the calculator never reads the clock.
import 'dart:math' as math;

import '../models/car.dart';
import '../models/part.dart';
import '../models/part_status.dart';

/// Which limit comes first: the km interval or the time interval.
enum ReminderReason { km, time }

/// Which reminder sentence the view shows. The calculator gives only the
/// numbers; the view builds the sentence from the ARB files.
enum ReminderTextKind {
  /// "Due in about [Reminder.daysLeft] days ([Reminder.kmLeft] km left)"
  kmFirst,

  /// "[Reminder.kmLeft] km left" (weeklyKm is empty or 0)
  kmOnlyNoWeeklyKm,

  /// "Due in [Reminder.daysLeft] days (time limit)"
  timeFirst,

  /// "Due now ([Reminder.kmOver] km over)"
  dueKm,

  /// "Due now (time limit passed)"
  dueTime,
}

/// The reminder of one part, as [ReminderCalculator.calculate] works it out.
/// Dates are calendar days (local midnight).
class Reminder {
  const Reminder({
    required this.status,
    required this.reason,
    required this.textKind,
    required this.usedPercent,
    this.kmLeft,
    this.kmOver,
    this.daysLeft,
    this.notifyAtKm,
    this.kmDueDate,
    this.kmNotifyDate,
    this.timeDueDate,
    this.timeNotifyDate,
    this.dueDate,
    this.notifyDate,
  });

  /// [PartStatus.due], [PartStatus.approaching] or [PartStatus.notYetDue];
  /// never [PartStatus.noParts], which only a category can have.
  final PartStatus status;

  /// The limit that comes first. When the km side has no date (weeklyKm is
  /// empty or 0) and a time interval is set, the time limit comes first.
  final ReminderReason reason;
  final ReminderTextKind textKind;

  /// How much of the interval is used, 0 to 100 (the bar on reminder cards).
  final double usedPercent;

  /// Km until the km interval ends; 0 or less when due. Null without a km
  /// interval.
  final int? kmLeft;

  /// Km past the km interval. Set for [ReminderTextKind.dueKm] only.
  final int? kmOver;

  /// Days from today to [dueDate], never below 0. Set for
  /// [ReminderTextKind.kmFirst] and [ReminderTextKind.timeFirst] only.
  final int? daysLeft;

  /// The odometer at which the part becomes Approaching. Null without a km
  /// interval.
  final int? notifyAtKm;

  /// Predicted from weeklyKm; null without a km interval or when weeklyKm is
  /// empty or 0.
  final DateTime? kmDueDate;
  final DateTime? kmNotifyDate;

  /// Null without a time interval.
  final DateTime? timeDueDate;
  final DateTime? timeNotifyDate;

  /// The earlier of the km and time dates; null when neither side has one.
  final DateTime? dueDate;
  final DateTime? notifyDate;
}

/// Works out each part's reminder, a category's status and the
/// "most urgent first" order.
class ReminderCalculator {
  const ReminderCalculator();

  /// The reminder of one part.
  ///
  /// Part values: [intervalKm], [intervalMonths] (at least one above 0),
  /// [lastChangeOdometer], [lastChangeDate], [notifyPercent].
  /// Car values: [currentOdometer], [lastReadingDate], [weeklyKm].
  ///
  /// Throws an [ArgumentError] when neither interval is above 0 (the part
  /// form never saves such a part).
  Reminder calculate({
    int? intervalKm,
    int? intervalMonths,
    required int lastChangeOdometer,
    required DateTime lastChangeDate,
    required int notifyPercent,
    required int currentOdometer,
    required DateTime lastReadingDate,
    int? weeklyKm,
    required DateTime today,
  }) {
    final km = (intervalKm != null && intervalKm > 0) ? intervalKm : null;
    final months = (intervalMonths != null && intervalMonths > 0)
        ? intervalMonths
        : null;
    if (km == null && months == null) {
      throw ArgumentError('A part needs intervalKm or intervalMonths above 0.');
    }

    final day = _day(today);
    final weekly = (weeklyKm != null && weeklyKm > 0) ? weeklyKm : 0;

    // -- km side
    int? kmLeft;
    int? notifyAtKm;
    DateTime? kmDueDate;
    DateTime? kmNotifyDate;
    var kmUsedPercent = 0.0;
    var kmDue = false;
    var kmApproaching = false;
    if (km != null) {
      final driven = currentOdometer - lastChangeOdometer;
      kmLeft = km - driven;
      // notifyAtKm = lastChangeOdometer + km * (1 - notifyPercent / 100),
      // kept in hundredths of a km so the dates below stay exact.
      final notifyAtKm100 =
          lastChangeOdometer * 100 + km * (100 - notifyPercent);
      notifyAtKm = _roundHalfUp(notifyAtKm100 / 100);
      kmUsedPercent = driven / km * 100;
      kmDue = kmLeft <= 0;
      // kmLeft <= km * notifyPercent / 100, in whole numbers.
      kmApproaching = kmLeft * 100 <= km * notifyPercent;
      if (weekly > 0) {
        // x km / (weekly / 7) km per day = x * 7 / weekly days.
        final readingDay = _day(lastReadingDate);
        kmDueDate = _addDays(readingDay, _roundHalfUp(kmLeft * 7 / weekly));
        kmNotifyDate = _addDays(
          readingDay,
          _roundHalfUp(
            (notifyAtKm100 - currentOdometer * 100) * 7 / (100 * weekly),
          ),
        );
      }
    }

    // -- time side
    DateTime? timeDueDate;
    DateTime? timeNotifyDate;
    var timeUsedPercent = 0.0;
    var timeDue = false;
    var timeApproaching = false;
    if (months != null) {
      final changeDay = _day(lastChangeDate);
      final due = _addMonths(changeDay, months);
      final totalDays = _daysBetween(changeDay, due);
      final notify = _addDays(
        due,
        -_roundHalfUp(totalDays * notifyPercent / 100),
      );
      timeDueDate = due;
      timeNotifyDate = notify;
      timeUsedPercent = _daysBetween(changeDay, day) / totalDays * 100;
      timeDue = !day.isBefore(due);
      timeApproaching = !day.isBefore(notify);
    }

    // -- combined (on the same day, km comes first)
    final ReminderReason reason;
    final DateTime? dueDate;
    if (timeDueDate != null &&
        (kmDueDate == null || timeDueDate.isBefore(kmDueDate))) {
      reason = ReminderReason.time;
      dueDate = timeDueDate;
    } else {
      reason = ReminderReason.km;
      dueDate = kmDueDate;
    }
    final notifyDate = _earlier(kmNotifyDate, timeNotifyDate);

    final status = (kmDue || timeDue)
        ? PartStatus.due
        : (kmApproaching || timeApproaching)
        ? PartStatus.approaching
        : PartStatus.notYetDue;

    // -- reminder text (when both limits are passed, the km one is shown)
    final ReminderTextKind textKind;
    int? kmOver;
    int? daysLeft;
    if (status == PartStatus.due) {
      if (kmDue) {
        textKind = ReminderTextKind.dueKm;
        kmOver = -kmLeft!;
      } else {
        textKind = ReminderTextKind.dueTime;
      }
    } else if (dueDate == null) {
      textKind = ReminderTextKind.kmOnlyNoWeeklyKm;
    } else {
      textKind = reason == ReminderReason.time
          ? ReminderTextKind.timeFirst
          : ReminderTextKind.kmFirst;
      daysLeft = math.max(0, _daysBetween(day, dueDate));
    }

    return Reminder(
      status: status,
      reason: reason,
      textKind: textKind,
      usedPercent: math.max(kmUsedPercent, timeUsedPercent).clamp(0.0, 100.0),
      kmLeft: kmLeft,
      kmOver: kmOver,
      daysLeft: daysLeft,
      notifyAtKm: notifyAtKm,
      kmDueDate: kmDueDate,
      kmNotifyDate: kmNotifyDate,
      timeDueDate: timeDueDate,
      timeNotifyDate: timeNotifyDate,
      dueDate: dueDate,
      notifyDate: notifyDate,
    );
  }

  /// [part]'s reminder on [car] as of [today]. Only passes the values on to
  /// [calculate]; throws the same [ArgumentError] for a part without an
  /// interval (see [hasInterval]).
  Reminder forPart(Part part, Car car, {required DateTime today}) {
    return calculate(
      intervalKm: part.intervalKm,
      intervalMonths: part.intervalMonths,
      lastChangeOdometer: part.lastChangeOdometer,
      lastChangeDate: part.lastChangeDate,
      notifyPercent: part.notifyPercent,
      currentOdometer: car.currentOdometer,
      lastReadingDate: car.lastReadingDate,
      weeklyKm: car.weeklyKm,
      today: today,
    );
  }

  /// The odometer predicted for [today]: the last reading plus
  /// weeklyKm / 7 for each whole day since it. Null when [weeklyKm] is
  /// empty or 0. Only a hint for the user: every reminder still uses the
  /// real reading.
  int? estimatedOdometer({
    required int currentOdometer,
    required DateTime lastReadingDate,
    int? weeklyKm,
    required DateTime today,
  }) {
    if (weeklyKm == null || weeklyKm <= 0) return null;
    final days = math.max(0, _daysBetween(lastReadingDate, today));
    return currentOdometer + _roundHalfUp(days * weeklyKm / 7);
  }

  /// False for a part with no interval above 0. The part form never saves
  /// one, but [calculate] would throw for it.
  static bool hasInterval(Part part) =>
      (part.intervalKm ?? 0) > 0 || (part.intervalMonths ?? 0) > 0;

  /// A category's status: its worst part's status, or [PartStatus.noParts]
  /// when it has no parts.
  PartStatus categoryStatus(Iterable<PartStatus> partStatuses) {
    var worst = PartStatus.noParts;
    for (final status in partStatuses) {
      if (status.index > worst.index) worst = status;
    }
    return worst;
  }

  /// "Most urgent first": Due, then Approaching, then Not yet due; then the
  /// earliest [Reminder.dueDate] (none last); then the lowest
  /// [Reminder.kmLeft] (none last).
  static int compareByUrgency(Reminder a, Reminder b) {
    // PartStatus lists the worst status last.
    final byStatus = b.status.index.compareTo(a.status.index);
    if (byStatus != 0) return byStatus;
    final byDate = _compareNullsLast(a.dueDate, b.dueDate);
    if (byDate != 0) return byDate;
    return _compareNullsLast(a.kmLeft, b.kmLeft);
  }

  /// [items] sorted most urgent first ([compareByUrgency]). Items that are
  /// equally urgent keep their order.
  List<T> sortByUrgency<T>(
    Iterable<T> items,
    Reminder Function(T item) reminderOf,
  ) {
    final entries = [
      for (final (index, item) in items.indexed)
        (index: index, item: item, reminder: reminderOf(item)),
    ];
    entries.sort((a, b) {
      final byUrgency = compareByUrgency(a.reminder, b.reminder);
      return byUrgency != 0 ? byUrgency : a.index.compareTo(b.index);
    });
    return [for (final entry in entries) entry.item];
  }

  static int _compareNullsLast<T extends Comparable<Object>>(T? a, T? b) {
    if (a == null) return b == null ? 0 : 1;
    if (b == null) return -1;
    return a.compareTo(b);
  }

  static int _roundHalfUp(double value) => (value + 0.5).floor();

  static DateTime _day(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime _addDays(DateTime day, int days) =>
      DateTime(day.year, day.month, day.day + days);

  /// Whole calendar days from [from] to [to].
  static int _daysBetween(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  /// Calendar months, with the day clamped to the month's last day.
  static DateTime _addMonths(DateTime day, int months) {
    final monthIndex = day.month - 1 + months;
    final year = day.year + monthIndex ~/ 12;
    final month = monthIndex % 12 + 1;
    final lastDay = DateTime.utc(year, month + 1, 0).day;
    return DateTime(year, month, math.min(day.day, lastDay));
  }

  static DateTime? _earlier(DateTime? a, DateTime? b) {
    if (a == null) return b;
    if (b == null) return a;
    return b.isBefore(a) ? b : a;
  }
}
