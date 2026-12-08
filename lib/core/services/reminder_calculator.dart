import '../models/car.dart';
import '../models/part.dart';

/// Pure reminder date calculations shared by the app and the scheduler.
class ReminderDates {
  const ReminderDates({required this.notifyDate, required this.dueDate});

  final DateTime? notifyDate;
  final DateTime? dueDate;
}

class ReminderCalculator {
  static ReminderDates calculate({
    required Car car,
    required Part part,
  }) {
    DateTime? kmDueDate;
    DateTime? kmNotifyDate;
    final dailyKm = (car.weeklyKm ?? 0) / 7;

    if (part.intervalKm != null) {
      final kmLeft = part.intervalKm! -
          (car.currentOdometer - part.lastChangeOdometer);
      if (dailyKm > 0) {
        kmDueDate = _addDays(car.lastReadingDate, kmLeft / dailyKm);
        final notifyAtKm = part.lastChangeOdometer +
            part.intervalKm! * (1 - part.notifyPercent / 100);
        kmNotifyDate = _addDays(
          car.lastReadingDate,
          (notifyAtKm - car.currentOdometer) / dailyKm,
        );
      }
    }

    DateTime? timeDueDate;
    DateTime? timeNotifyDate;
    if (part.intervalMonths != null) {
      final targetMonth = DateTime(
        part.lastChangeDate.year,
        part.lastChangeDate.month + part.intervalMonths!,
        1,
      );
      final lastDay = DateTime(
        targetMonth.year,
        targetMonth.month + 1,
        0,
      ).day;
      final day = part.lastChangeDate.day > lastDay
          ? lastDay
          : part.lastChangeDate.day;
      timeDueDate = DateTime(
        targetMonth.year,
        targetMonth.month,
        day,
        part.lastChangeDate.hour,
        part.lastChangeDate.minute,
        part.lastChangeDate.second,
        part.lastChangeDate.millisecond,
        part.lastChangeDate.microsecond,
      );
      final interval = timeDueDate.difference(part.lastChangeDate);
      timeNotifyDate = part.lastChangeDate.add(
        Duration(
          milliseconds:
              (interval.inMilliseconds *
                      (1 - part.notifyPercent / 100))
                  .round(),
        ),
      );
    }

    return ReminderDates(
      notifyDate: _earlier(kmNotifyDate, timeNotifyDate),
      dueDate: _earlier(kmDueDate, timeDueDate),
    );
  }

  static DateTime _addDays(DateTime date, double days) {
    return date.add(Duration(milliseconds: (days * 86400000).round()));
  }

  static DateTime? _earlier(DateTime? first, DateTime? second) {
    if (first == null) return second;
    if (second == null) return first;
    return first.isBefore(second) ? first : second;
  }
}
