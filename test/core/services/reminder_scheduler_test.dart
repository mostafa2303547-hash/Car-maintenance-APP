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

  group('odometer reminder date', () {
    Car carRead(String id, DateTime readingDate) => Car(
      id: id,
      name: 'Car $id',
      currentOdometer: 52000,
      lastReadingDate: readingDate,
      createdAt: DateTime(2026, 1, 1),
    );

    DateTime? dateFor(List<Car> cars, DateTime now) =>
        ReminderScheduler.readingReminderDate(cars, now: now);

    test('a month after the reading, on its day at 9:00', () {
      final read = DateTime(2026, 12, 26, 18);
      expect(dateFor([carRead('a', read)], read), DateTime(2027, 1, 26, 9));
    });

    test('a reading before 9:00 does not fire the same morning', () {
      final read = DateTime(2026, 12, 26, 7);
      expect(dateFor([carRead('a', read)], read), DateTime(2027, 1, 26, 9));
    });

    test('days 29 to 31 become the 28th, so no month is skipped', () {
      final read = DateTime(2027, 1, 31, 12);
      expect(dateFor([carRead('a', read)], read), DateTime(2027, 2, 28, 9));
      final read30 = DateTime(2027, 3, 30, 12);
      expect(dateFor([carRead('a', read30)], read30), DateTime(2027, 4, 28, 9));
    });

    test('over a month without a reading: the next monthly day ahead', () {
      final read = DateTime(2026, 11, 11, 18);
      // 11 Dec at 9:00 has passed.
      expect(
        dateFor([carRead('a', read)], DateTime(2026, 12, 26)),
        DateTime(2027, 1, 11, 9),
      );
      // The same day, before 9:00: still today's.
      expect(
        dateFor([carRead('a', read)], DateTime(2026, 12, 11, 8)),
        DateTime(2026, 12, 11, 9),
      );
    });

    test('counts from the newest reading of any car', () {
      final cars = [
        carRead('old', DateTime(2026, 10, 3)),
        carRead('new', DateTime(2026, 12, 20, 10)),
      ];
      expect(dateFor(cars, DateTime(2026, 12, 26)), DateTime(2027, 1, 20, 9));
    });

    test('a new reading moves it a month on', () {
      final now = DateTime(2027, 1, 15, 12);
      expect(
        dateFor([carRead('a', DateTime(2026, 12, 20))], now),
        DateTime(2027, 1, 20, 9),
      );
      expect(dateFor([carRead('a', now)], now), DateTime(2027, 2, 15, 9));
    });

    test('across the new year', () {
      final read = DateTime(2026, 12, 5, 10);
      expect(dateFor([carRead('a', read)], read), DateTime(2027, 1, 5, 9));
    });

    test('none without cars', () {
      expect(dateFor(const [], DateTime(2026, 12, 26)), isNull);
    });

    test('its ID is fixed and not a part reminder ID', () {
      expect(
        ReminderScheduler.readingReminderId,
        ReminderScheduler.notificationId('odometer-reading'),
      );
      expect(
        ReminderScheduler.readingReminderId,
        isNot(ReminderScheduler.notificationId('a:p1:due')),
      );
    });
  });

  test('notification IDs are stable and positive', () {
    final first = ReminderScheduler.notificationId('car1:part1:notify');
    final second = ReminderScheduler.notificationId('car1:part1:notify');
    expect(first, second);
    expect(first, greaterThan(0));
  });
}
