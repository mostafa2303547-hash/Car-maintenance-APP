import 'package:car_maintenance/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(initializeDateFormatting);

  test('numbers use Western digits in both languages', () {
    expect(formatNumber(52000, 'en'), '52,000');
    expect(formatNumber(52000, 'ar'), '52,000');
  });

  test('dates', () {
    final date = DateTime(2026, 12, 4);
    expect(formatDate(date, 'en'), 'Dec 4, 2026');
    expect(formatDate(date, 'ar'), '4 ديسمبر 2026');
  });

  test('EGP amounts show piastres only when there are some', () {
    expect(formatEgp(1250.5, 'en'), '1,250.50 EGP');
    expect(formatEgp(1250.5, 'ar'), '1,250.50 ج.م.');
    expect(formatEgp(250, 'en'), '250 EGP');
    expect(formatEgp(250, 'ar'), '250 ج.م.');
  });
}
