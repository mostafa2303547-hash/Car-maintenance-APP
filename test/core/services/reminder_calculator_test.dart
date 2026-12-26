import 'package:car_maintenance/core/models/part_status.dart';
import 'package:car_maintenance/core/services/reminder_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calculator = ReminderCalculator();
  final today = DateTime(2026, 6, 1);

  /// Defaults are the required case from CLAUDE.md: last change at 50,000 km,
  /// interval 5,000 km, no time interval, notify 10%, reading 52,000 km
  /// today, 400 km/week.
  Reminder run({
    int? intervalKm = 5000,
    int? intervalMonths,
    int lastChangeOdometer = 50000,
    DateTime? lastChangeDate,
    int notifyPercent = 10,
    int currentOdometer = 52000,
    DateTime? lastReadingDate,
    int? weeklyKm = 400,
    DateTime? on,
  }) {
    return calculator.calculate(
      intervalKm: intervalKm,
      intervalMonths: intervalMonths,
      lastChangeOdometer: lastChangeOdometer,
      lastChangeDate: lastChangeDate ?? DateTime(2026, 3, 1),
      notifyPercent: notifyPercent,
      currentOdometer: currentOdometer,
      lastReadingDate: lastReadingDate ?? today,
      weeklyKm: weeklyKm,
      today: on ?? today,
    );
  }

  test('required case from CLAUDE.md', () {
    final r = run();
    expect(r.status, PartStatus.notYetDue);
    expect(r.kmLeft, 3000);
    expect(r.notifyAtKm, 54500);
    // 2,500 km / (400 / 7) km a day = 43.75 days -> 44.
    expect(r.kmNotifyDate, DateTime(2026, 6, 1 + 44));
    // 3,000 km / (400 / 7) km a day = 52.5 days -> 53.
    expect(r.kmDueDate, DateTime(2026, 6, 1 + 53));
    expect(r.dueDate, r.kmDueDate);
    expect(r.notifyDate, r.kmNotifyDate);
    expect(r.usedPercent, 40);
    expect(r.reason, ReminderReason.km);
    expect(r.textKind, ReminderTextKind.kmFirst);
    expect(r.daysLeft, 53);
    expect(r.kmOver, isNull);
    expect(r.timeDueDate, isNull);
    expect(r.timeNotifyDate, isNull);
  });

  group('usedPercent', () {
    test('stays at 100 when overdue by km', () {
      expect(run(currentOdometer: 58000).usedPercent, 100);
    });

    test('stays at 100 when overdue by time', () {
      final r = run(
        intervalKm: null,
        intervalMonths: 1,
        lastChangeDate: DateTime(2026, 1, 1),
      );
      expect(r.usedPercent, 100);
    });

    test('never goes below 0', () {
      expect(run(currentOdometer: 49000).usedPercent, 0);
    });

    test('is the larger of the km and time sides', () {
      // km side 40%; time side 137 of 181 days.
      final r = run(intervalMonths: 6, lastChangeDate: DateTime(2026, 1, 15));
      expect(r.usedPercent, closeTo(137 / 181 * 100, 1e-9));
    });
  });

  test('km only: days count from today, not from the last reading', () {
    // Reading 10 days ago; the prediction is 53 days after that reading.
    final r = run(lastReadingDate: DateTime(2026, 5, 22));
    expect(r.kmDueDate, DateTime(2026, 5, 22 + 53));
    expect(r.daysLeft, 43);
    expect(r.textKind, ReminderTextKind.kmFirst);
  });

  test('time only', () {
    // 15 Jan + 6 months = 15 Jul, 181 days. Notify 18.1 -> 18 days before.
    final r = run(
      intervalKm: null,
      intervalMonths: 6,
      lastChangeDate: DateTime(2026, 1, 15),
    );
    expect(r.timeDueDate, DateTime(2026, 7, 15));
    expect(r.timeNotifyDate, DateTime(2026, 6, 27));
    expect(r.dueDate, DateTime(2026, 7, 15));
    expect(r.notifyDate, DateTime(2026, 6, 27));
    expect(r.status, PartStatus.notYetDue);
    expect(r.reason, ReminderReason.time);
    expect(r.textKind, ReminderTextKind.timeFirst);
    expect(r.daysLeft, 44);
    expect(r.usedPercent, closeTo(137 / 181 * 100, 1e-9));
    expect(r.kmLeft, isNull);
    expect(r.notifyAtKm, isNull);
    expect(r.kmDueDate, isNull);
    expect(r.kmNotifyDate, isNull);
  });

  group('both intervals', () {
    test('time comes first', () {
      // km: 8,000 left -> 140 days (19 Oct). Time: 15 Jul.
      final r = run(
        intervalKm: 10000,
        intervalMonths: 6,
        lastChangeDate: DateTime(2026, 1, 15),
      );
      expect(r.reason, ReminderReason.time);
      expect(r.dueDate, DateTime(2026, 7, 15));
      expect(r.textKind, ReminderTextKind.timeFirst);
      expect(r.daysLeft, 44);
      expect(r.kmLeft, 8000);
      expect(r.status, PartStatus.notYetDue);
    });

    test('km comes first', () {
      final r = run(intervalMonths: 12, lastChangeDate: DateTime(2026, 1, 15));
      expect(r.timeDueDate, DateTime(2027, 1, 15));
      expect(r.reason, ReminderReason.km);
      expect(r.dueDate, DateTime(2026, 6, 1 + 53));
      expect(r.textKind, ReminderTextKind.kmFirst);
      expect(r.daysLeft, 53);
    });

    test('on the same day, km comes first', () {
      // km: 4,400 left at 700 km/week = 44 days = 15 Jul. Time: 15 Jul.
      final r = run(
        intervalMonths: 6,
        lastChangeDate: DateTime(2026, 1, 15),
        currentOdometer: 50600,
        weeklyKm: 700,
      );
      expect(r.kmDueDate, r.timeDueDate);
      expect(r.reason, ReminderReason.km);
      expect(r.textKind, ReminderTextKind.kmFirst);
      expect(r.daysLeft, 44);
    });

    test('earlier notify date of the two sides', () {
      // km notify 15 Jul; time notify 27 Jun.
      final r = run(intervalMonths: 6, lastChangeDate: DateTime(2026, 1, 15));
      expect(r.notifyDate, DateTime(2026, 6, 27));
    });
  });

  group('overdue by km', () {
    test('shows km over', () {
      final r = run(currentOdometer: 55300);
      expect(r.status, PartStatus.due);
      expect(r.kmLeft, -300);
      expect(r.textKind, ReminderTextKind.dueKm);
      expect(r.kmOver, 300);
      expect(r.daysLeft, isNull);
      expect(r.usedPercent, 100);
    });

    test('is due at exactly 0 km left', () {
      final r = run(currentOdometer: 55000);
      expect(r.status, PartStatus.due);
      expect(r.textKind, ReminderTextKind.dueKm);
      expect(r.kmOver, 0);
    });

    test('shows the km limit when both limits are passed', () {
      final r = run(
        currentOdometer: 55300,
        intervalMonths: 3,
        lastChangeDate: DateTime(2026, 1, 1),
      );
      expect(r.status, PartStatus.due);
      expect(r.textKind, ReminderTextKind.dueKm);
      expect(r.kmOver, 300);
    });
  });

  group('overdue by time', () {
    Reminder timeOnly(DateTime lastChange, {DateTime? on}) => run(
      intervalKm: null,
      intervalMonths: 6,
      lastChangeDate: lastChange,
      on: on,
    );

    test('after the due date', () {
      final r = timeOnly(DateTime(2025, 11, 1));
      expect(r.timeDueDate, DateTime(2026, 5, 1));
      expect(r.status, PartStatus.due);
      expect(r.textKind, ReminderTextKind.dueTime);
      expect(r.kmOver, isNull);
      expect(r.daysLeft, isNull);
    });

    test('on the due date itself', () {
      final r = timeOnly(DateTime(2025, 12, 1));
      expect(r.timeDueDate, today);
      expect(r.status, PartStatus.due);
      expect(r.textKind, ReminderTextKind.dueTime);
    });

    test('the day before the due date is not due yet', () {
      final r = timeOnly(DateTime(2025, 12, 1), on: DateTime(2026, 5, 31));
      expect(r.status, PartStatus.approaching);
      expect(r.textKind, ReminderTextKind.timeFirst);
      expect(r.daysLeft, 1);
    });

    test('the time of day does not matter', () {
      final r = timeOnly(
        DateTime(2025, 12, 1, 23, 59),
        on: DateTime(2026, 6, 1, 0, 1),
      );
      expect(r.status, PartStatus.due);
    });
  });

  group('approaching', () {
    test('by km: at notifyPercent of the interval left', () {
      final r = run(currentOdometer: 54500);
      expect(r.kmLeft, 500);
      expect(r.status, PartStatus.approaching);
      expect(r.textKind, ReminderTextKind.kmFirst);
      // 500 km / (400 / 7) = 8.75 days -> 9.
      expect(r.daysLeft, 9);
    });

    test('by km: one km more left is not yet due', () {
      final r = run(currentOdometer: 54499);
      expect(r.kmLeft, 501);
      expect(r.status, PartStatus.notYetDue);
    });

    Reminder timeOnly(DateTime on) => run(
      intervalKm: null,
      intervalMonths: 6,
      lastChangeDate: DateTime(2026, 1, 15),
      on: on,
    );

    test('by time: on the time notify date', () {
      final r = timeOnly(DateTime(2026, 6, 27));
      expect(r.status, PartStatus.approaching);
      expect(r.textKind, ReminderTextKind.timeFirst);
      expect(r.daysLeft, 18);
    });

    test('by time: the day before the notify date is not yet due', () {
      expect(timeOnly(DateTime(2026, 6, 26)).status, PartStatus.notYetDue);
    });
  });

  group('weekly km empty or 0', () {
    for (final weeklyKm in [null, 0]) {
      test('weeklyKm $weeklyKm: no km dates, "Y km left"', () {
        final r = run(weeklyKm: weeklyKm);
        expect(r.kmDueDate, isNull);
        expect(r.kmNotifyDate, isNull);
        expect(r.dueDate, isNull);
        expect(r.notifyDate, isNull);
        expect(r.reason, ReminderReason.km);
        expect(r.textKind, ReminderTextKind.kmOnlyNoWeeklyKm);
        expect(r.kmLeft, 3000);
        expect(r.daysLeft, isNull);
        expect(r.notifyAtKm, 54500);
        expect(r.status, PartStatus.notYetDue);
        expect(r.usedPercent, 40);
      });
    }

    test('with a time interval too, the time limit comes first', () {
      final r = run(
        weeklyKm: null,
        intervalMonths: 6,
        lastChangeDate: DateTime(2026, 1, 15),
      );
      expect(r.reason, ReminderReason.time);
      expect(r.dueDate, DateTime(2026, 7, 15));
      expect(r.textKind, ReminderTextKind.timeFirst);
      expect(r.daysLeft, 44);
    });

    test('status still comes from km', () {
      final r = run(weeklyKm: null, currentOdometer: 54600);
      expect(r.status, PartStatus.approaching);
      expect(r.textKind, ReminderTextKind.kmOnlyNoWeeklyKm);
    });
  });

  group('adding months', () {
    DateTime dueAfter(DateTime lastChange, int months) => run(
      intervalKm: null,
      intervalMonths: months,
      lastChangeDate: lastChange,
      on: lastChange,
    ).timeDueDate!;

    test('clamps the day to the end of a short month', () {
      expect(dueAfter(DateTime(2026, 1, 31), 1), DateTime(2026, 2, 28));
      expect(dueAfter(DateTime(2028, 1, 31), 1), DateTime(2028, 2, 29));
      expect(dueAfter(DateTime(2026, 8, 31), 6), DateTime(2027, 2, 28));
    });

    test('crosses the year', () {
      expect(dueAfter(DateTime(2026, 11, 15), 3), DateTime(2027, 2, 15));
      expect(dueAfter(DateTime(2026, 3, 10), 24), DateTime(2028, 3, 10));
    });
  });

  test('daysLeft never goes below 0', () {
    // The last reading was 100 days ago; the prediction is in the past but
    // km are still left.
    final r = run(lastReadingDate: DateTime(2026, 2, 21));
    expect(r.status, PartStatus.notYetDue);
    expect(r.kmDueDate!.isBefore(today), isTrue);
    expect(r.daysLeft, 0);
  });

  group('invalid part', () {
    test('no interval throws', () {
      expect(
        () => run(intervalKm: null, intervalMonths: null),
        throwsArgumentError,
      );
    });

    test('intervals of 0 count as not set', () {
      expect(() => run(intervalKm: 0, intervalMonths: 0), throwsArgumentError);
    });
  });

  group('category status', () {
    test('no parts is grey', () {
      expect(calculator.categoryStatus([]), PartStatus.noParts);
    });

    test('one red part and one green part is red', () {
      expect(
        calculator.categoryStatus([PartStatus.notYetDue, PartStatus.due]),
        PartStatus.due,
      );
    });

    test('worst of green and orange is orange', () {
      expect(
        calculator.categoryStatus([
          PartStatus.notYetDue,
          PartStatus.approaching,
          PartStatus.notYetDue,
        ]),
        PartStatus.approaching,
      );
    });

    test('all green is green', () {
      expect(
        calculator.categoryStatus([PartStatus.notYetDue]),
        PartStatus.notYetDue,
      );
    });

    test('from calculated parts', () {
      final statuses = [run().status, run(currentOdometer: 55300).status];
      expect(calculator.categoryStatus(statuses), PartStatus.due);
    });
  });

  group('estimated odometer', () {
    int? estimate({int? weeklyKm = 400, required DateTime on}) =>
        calculator.estimatedOdometer(
          currentOdometer: 52000,
          lastReadingDate: DateTime(2026, 6, 1, 18),
          weeklyKm: weeklyKm,
          today: on,
        );

    test('last reading plus km per week for the days since it', () {
      // 400 / 7 * 30 = 1,714.3 km.
      expect(estimate(on: DateTime(2026, 7, 1, 8)), 53714);
    });

    test('the reading itself on the day of the reading', () {
      expect(estimate(on: DateTime(2026, 6, 1, 23)), 52000);
    });

    test('a date before the reading counts as 0 days', () {
      expect(estimate(on: DateTime(2026, 5, 20)), 52000);
    });

    test('none when km per week is empty or 0', () {
      expect(estimate(weeklyKm: null, on: DateTime(2026, 7, 1)), isNull);
      expect(estimate(weeklyKm: 0, on: DateTime(2026, 7, 1)), isNull);
    });
  });

  group('sort order', () {
    test('status, then earliest due date, then lowest km left', () {
      final items = [
        ('green, due in 53 days', run()),
        (
          'green, no date, 1,000 km left',
          run(weeklyKm: null, currentOdometer: 54000),
        ),
        ('red', run(currentOdometer: 55300)),
        (
          'green, no date, 800 km left',
          run(weeklyKm: null, currentOdometer: 54200),
        ),
        ('orange', run(currentOdometer: 54600)),
        ('green, due in 35 days', run(currentOdometer: 53000)),
      ];

      final sorted = calculator.sortByUrgency(items, (item) => item.$2);

      expect(
        [for (final item in sorted) item.$1],
        [
          'red',
          'orange',
          'green, due in 35 days',
          'green, due in 53 days',
          'green, no date, 800 km left',
          'green, no date, 1,000 km left',
        ],
      );
    });

    test('same due date: lowest km left first', () {
      // Both use the time limit (15 Jul); km left differs.
      Reminder withKm(int current) => run(
        weeklyKm: null,
        intervalMonths: 6,
        lastChangeDate: DateTime(2026, 1, 15),
        currentOdometer: current,
      );
      final items = [
        ('4,000 left', withKm(51000)),
        ('3,000 left', withKm(52000)),
      ];

      final sorted = calculator.sortByUrgency(items, (item) => item.$2);

      expect(
        [for (final item in sorted) item.$1],
        ['3,000 left', '4,000 left'],
      );
    });

    test('equally urgent parts keep their order', () {
      final items = [for (var i = 0; i < 20; i++) (i, run())];

      final sorted = calculator.sortByUrgency(items, (item) => item.$2);

      expect([for (final item in sorted) item.$1], List.generate(20, (i) => i));
    });

    test('compareByUrgency puts red before orange before green', () {
      final red = run(currentOdometer: 55300);
      final orange = run(currentOdometer: 54600);
      final green = run();
      expect(ReminderCalculator.compareByUrgency(red, orange), lessThan(0));
      expect(ReminderCalculator.compareByUrgency(orange, green), lessThan(0));
      expect(ReminderCalculator.compareByUrgency(green, red), greaterThan(0));
      expect(ReminderCalculator.compareByUrgency(green, run()), 0);
    });
  });
}
