import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/part.dart';
import 'package:car_maintenance/core/services/reminder_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('calculates the notify and due dates from weekly mileage', () {
    final today = DateTime(2026, 12, 8);
    final car = Car(
      id: 'car1',
      name: 'Test car',
      currentOdometer: 52000,
      lastReadingDate: today,
      weeklyKm: 400,
      createdAt: today,
    );
    final part = Part(
      id: 'part1',
      name: 'Engine oil',
      category: 'oilFilter',
      intervalKm: 5000,
      lastChangeOdometer: 50000,
      lastChangeDate: today,
    );

    final result = ReminderCalculator.calculate(
      car: car,
      part: part,
    );

    expect(result.notifyDate, DateTime(2027, 1, 20, 18));
    expect(result.dueDate, DateTime(2027, 1, 29, 12));
  });
  test('higher weekly mileage moves the reminder earlier', () {
    final today = DateTime(2026, 12, 8);
    final car = Car(
      id: 'car1',
      name: 'Test car',
      currentOdometer: 52000,
      lastReadingDate: today,
      weeklyKm: 400,
      createdAt: today,
    );
    final part = Part(
      id: 'part1',
      name: 'Engine oil',
      category: 'oilFilter',
      intervalKm: 5000,
      lastChangeOdometer: 50000,
      lastChangeDate: today,
    );

    final first = ReminderCalculator.calculate(car: car, part: part);
    final second = ReminderCalculator.calculate(
      car: car.copyWith(weeklyKm: () => 800),
      part: part,
    );

    expect(second.notifyDate!.isBefore(first.notifyDate!), isTrue);
  });

}
