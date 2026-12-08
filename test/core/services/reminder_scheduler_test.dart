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

  test('skips dates already past and parts without an interval', () {
    final today = DateTime(2026, 12, 8, 10);
    final car = Car(
      id: 'car1',
      name: 'Test car',
      currentOdometer: 54800,
      lastReadingDate: today,
      weeklyKm: 400,
      createdAt: today,
    );
    final parts = [
      // Approaching already: only the due date is ahead.
      Part(
        id: 'oil',
        name: 'Engine oil',
        category: 'oilFilter',
        intervalKm: 5000,
        lastChangeOdometer: 50000,
        lastChangeDate: today,
      ),
      Part(
        id: 'none',
        name: 'No interval',
        category: 'tyres',
        lastChangeOdometer: 50000,
        lastChangeDate: today,
      ),
    ];

    final candidates = ReminderScheduler.buildCandidates(
      [car],
      {'car1': parts},
      now: today,
    );

    expect(candidates, hasLength(1));
    expect(candidates.single.isDueDate, isTrue);
    expect(candidates.single.partName, 'Engine oil');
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
