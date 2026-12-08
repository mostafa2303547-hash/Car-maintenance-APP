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
      {'car1': [part]},
      now: fakeNow,
    );

    expect(candidates, hasLength(2));
    expect(candidates.where((item) => !item.isDueDate).single.date,
        DateTime(2027, 1, 20, 18));
    expect(candidates.where((item) => item.isDueDate).single.date,
        DateTime(2027, 1, 29, 12));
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
