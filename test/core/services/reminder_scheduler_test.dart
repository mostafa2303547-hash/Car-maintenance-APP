import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/part.dart';
import 'package:car_maintenance/core/services/reminder_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('builds notify and due reminders using the fake clock', () {
    final fakeNow = DateTime(2026, 12, 8);
    final car = Car(
      id: 'car1',
      name: 'Test car',
      currentOdometer: 52000,
      lastReadingDate: fakeNow,
      weeklyKm: 400,
      createdAt: fakeNow,
    );
    final part = Part(
      id: 'part1',
      name: 'Engine oil',
      category: 'oilFilter',
      intervalKm: 5000,
      lastChangeOdometer: 50000,
      lastChangeDate: fakeNow,
    );

    final candidates = ReminderScheduler.buildCandidates(
      [car],
      {
        'car1': [part],
      },
      now: fakeNow,
    );

    // ReminderCalculator's required case: notify in about 44 days, due in
    // about 53, each at the reminder hour.
    expect(candidates, hasLength(2));
    expect(
      candidates.where((item) => !item.isDueDate).single.date,
      DateTime(2027, 1, 21, ReminderScheduler.reminderHour),
    );
    expect(
      candidates.where((item) => item.isDueDate).single.date,
      DateTime(2027, 1, 30, ReminderScheduler.reminderHour),
    );
  });

  group('a part already due or approaching', () {
    final today = DateTime(2026, 12, 8, 21, 17);
    Car carAt(int km) => Car(
      id: 'car1',
      name: 'Test car',
      currentOdometer: km,
      lastReadingDate: today,
      weeklyKm: 400,
      createdAt: today,
    );
    final oil = Part(
      id: 'oil',
      name: 'Engine oil',
      category: 'oilFilter',
      intervalKm: 5000,
      lastChangeOdometer: 50000,
      lastChangeDate: DateTime(2026, 6, 1),
    );

    List<ReminderCandidate> build(int km, {List<Part>? parts}) =>
        ReminderScheduler.buildCandidates(
          [carAt(km)],
          {
            'car1': parts ?? [oil],
          },
          now: today,
        );

    test('Due: one due reminder to show now, nothing scheduled', () {
      final candidates = build(55200);

      expect(candidates, hasLength(1));
      final late = candidates.single;
      expect(late.isLate, isTrue);
      expect(late.isDueDate, isTrue);
      expect(late.date, today);
      expect(ReminderScheduler.keepNearest(candidates, now: today), isEmpty);
    });

    test('Approaching: the heads-up now, the due day still scheduled', () {
      final candidates = build(54800);

      final late = candidates.where((c) => c.isLate).single;
      expect(late.isDueDate, isFalse);
      final scheduled = ReminderScheduler.keepNearest(candidates, now: today);
      expect(scheduled.single.isDueDate, isTrue);
      expect(scheduled.single.date.hour, ReminderScheduler.reminderHour);
    });

    test('due today after 9:00 is shown now, not skipped', () {
      // 57 km a day: 54,943 leaves 57 km, due tomorrow; 55,000 is due today.
      final dueToday = build(55000);
      expect(dueToday.where((c) => c.isLate).single.isDueDate, isTrue);
    });

    test('a km-only part on a car without km per week still says Due', () {
      final car = carAt(55200).copyWith(weeklyKm: () => null);
      final candidates = ReminderScheduler.buildCandidates(
        [car],
        {
          'car1': [oil],
        },
        now: today,
      );
      expect(candidates.single.isLate, isTrue);
      expect(candidates.single.isDueDate, isTrue);
    });

    test('shown once per change; again after Mark as changed', () {
      final first = ReminderScheduler.lateToShow(build(55200), const []);
      expect(first, hasLength(1));
      final shown = ReminderScheduler.rememberShown(const [], [
        first.single.lateKey!,
      ]);

      // A new reading while still due: not shown again.
      expect(ReminderScheduler.lateToShow(build(55600), shown), isEmpty);

      // Changed at 55,600, then due again 5,000 km later: a new reminder.
      final changed = oil.copyWith(
        lastChangeOdometer: 55600,
        lastChangeDate: today,
      );
      expect(
        ReminderScheduler.lateToShow(build(60700, parts: [changed]), shown),
        hasLength(1),
      );
    });

    test(
      'held back, not marked shown, while notifications are not allowed',
      () {
        final candidates = build(55200);

        // The phone would drop it: nothing to show, so nothing is remembered.
        final blocked = ReminderScheduler.lateToShow(
          candidates,
          const [],
          canShow: false,
        );
        expect(blocked, isEmpty);
        final shown = ReminderScheduler.rememberShown(
          const [],
          blocked.map((c) => c.lateKey!),
        );
        expect(shown, isEmpty);

        // Once the phone allows notifications, the same reminder comes.
        final allowed = ReminderScheduler.lateToShow(candidates, shown);
        expect(allowed.single.isDueDate, isTrue);
      },
    );

    test('the heads-up and the due reminder are each shown once', () {
      final heads = ReminderScheduler.lateToShow(build(54800), const []);
      final shown = ReminderScheduler.rememberShown(const [], [
        heads.single.lateKey!,
      ]);
      final due = ReminderScheduler.lateToShow(build(55200), shown);
      expect(due.single.isDueDate, isTrue);
    });

    test('parts without an interval are skipped', () {
      final none = Part(
        id: 'none',
        name: 'No interval',
        category: 'tyres',
        lastChangeOdometer: 50000,
        lastChangeDate: today,
      );
      expect(build(52000, parts: [none]), isEmpty);
    });

    test('the shown list keeps only the newest keys', () {
      final kept = ReminderScheduler.rememberShown(
        [for (var i = 0; i < 500; i++) 'k$i'],
        ['new'],
      );
      expect(kept, hasLength(500));
      expect(kept.first, 'k1');
      expect(kept.last, 'new');
    });
  });

  test('keeps only the nearest 60 notifications using the fake clock', () {
    final fakeNow = DateTime(2026, 12, 8, 10);
    final candidates = [
      for (var i = 0; i < 70; i++)
        ReminderCandidate(
          id: i,
          partName: 'Part $i',
          date: fakeNow.add(Duration(days: 70 - i)),
          isDueDate: i.isEven,
        ),
    ];

    final result = ReminderScheduler.keepNearest(
      candidates,
      now: fakeNow,
      limit: 60,
    );

    expect(result, hasLength(60));
    expect(result.first.date, fakeNow.add(const Duration(days: 1)));
    expect(result.last.date, fakeNow.add(const Duration(days: 60)));
  });

  test('notification IDs are stable and positive', () {
    final first = ReminderScheduler.notificationId('car1:part1:notify');
    final second = ReminderScheduler.notificationId('car1:part1:notify');
    expect(first, second);
    expect(first, greaterThan(0));
  });
}
