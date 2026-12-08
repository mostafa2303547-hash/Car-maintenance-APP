import 'package:car_maintenance/features/scan/controllers/odometer_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final lastReading = DateTime(2026, 12, 1);
  final now = DateTime(2026, 12, 31);

  test('rejects a reading below the current odometer', () {
    final result = OdometerValidator.validate(
      currentOdometer: 85000,
      newReading: 84000,
      weeklyKm: 400,
      lastReadingDate: lastReading,
      now: now,
    );
    expect(result, OdometerValidation.lower);
  });

  test('warns when a reading is above the expected limit', () {
    final result = OdometerValidator.validate(
      currentOdometer: 85000,
      newReading: 95000,
      weeklyKm: 400,
      lastReadingDate: lastReading,
      now: now,
    );
    expect(result, OdometerValidation.warning);
  });

  test('accepts a reading within the expected limit', () {
    final result = OdometerValidator.validate(
      currentOdometer: 85000,
      newReading: 86000,
      weeklyKm: 400,
      lastReadingDate: lastReading,
      now: now,
    );
    expect(result, OdometerValidation.valid);
  });

  test('uses 500 km allowance when weekly km is empty', () {
    final result = OdometerValidator.validate(
      currentOdometer: 85000,
      newReading: 85500,
      weeklyKm: null,
      lastReadingDate: lastReading,
      now: now,
    );
    expect(result, OdometerValidation.valid);
  });

  test('uses weekly km and days in the expected maximum formula', () {
    final expectedLimit = 85000 + (400 / 7) * 30 * 2 + 500;
    final atLimit = OdometerValidator.validate(
      currentOdometer: 85000,
      newReading: expectedLimit.floor(),
      weeklyKm: 400,
      lastReadingDate: lastReading,
      now: now,
    );
    final aboveLimit = OdometerValidator.validate(
      currentOdometer: 85000,
      newReading: expectedLimit.ceil() + 1,
      weeklyKm: 400,
      lastReadingDate: lastReading,
      now: now,
    );
    expect(atLimit, OdometerValidation.valid);
    expect(aboveLimit, OdometerValidation.warning);
  });
}
