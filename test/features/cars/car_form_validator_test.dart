import 'package:car_maintenance/features/cars/car_form_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parseKm reads separators and Arabic digits', () {
    expect(parseKm('52,340'), 52340);
    expect(parseKm(' 52 340 '), 52340);
    expect(parseKm('٥٢٬٣٤٠'), 52340);
    expect(parseKm('۴۰۰'), 400);
    expect(parseKm(''), isNull);
    expect(() => parseKm('12.5'), throwsFormatException);
    expect(() => parseKm('-3'), throwsFormatException);
  });

  test('car name is required', () {
    expect(validateCarName(' '), carErrorRequired);
    expect(validateCarName('Corolla'), isNull);
  });

  test('odometer: required whole number from 0 to 999,999', () {
    expect(validateOdometer(''), carErrorRequired);
    expect(validateOdometer('abc'), carErrorWholeNumber);
    expect(validateOdometer('1.5'), carErrorWholeNumber);
    expect(validateOdometer('0'), isNull);
    expect(validateOdometer('999,999'), isNull);
    expect(validateOdometer('1,000,000'), carErrorOdometerRange);
  });

  test('weekly km: optional, 0 to 5,000', () {
    expect(validateWeeklyKm(''), isNull);
    expect(validateWeeklyKm('0'), isNull);
    expect(validateWeeklyKm('5000'), isNull);
    expect(validateWeeklyKm('5001'), carErrorWeeklyKmRange);
    expect(validateWeeklyKm('x'), carErrorWholeNumber);
  });
}
