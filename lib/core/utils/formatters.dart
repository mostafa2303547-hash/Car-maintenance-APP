// Number, date and EGP formatting for the app's two languages.
// Views pass the current language code (LanguageController.languageCode).
// Both languages use Western digits (12,345), as the team decided.
import 'package:intl/intl.dart';

const _egpSymbols = {'en': 'EGP', 'ar': 'ج.م.'};

/// Whole numbers with grouping: `52,000`. Use it for km and odometer values.
String formatNumber(num value, String languageCode) {
  return NumberFormat.decimalPattern(languageCode).format(value);
}

/// Short date: `Dec 4, 2026` / `4 ديسمبر 2026`.
String formatDate(DateTime date, String languageCode) {
  // flutter_localizations loads Arabic date data with Arabic-Indic digits
  // (٤ ديسمبر ٢٠٢٦); keep Western digits like the numbers.
  return (DateFormat.yMMMd(languageCode)..useNativeDigits = false).format(date);
}

/// Month and year: `Dec 2026` / `ديسمبر 2026`. Western digits, like
/// [formatDate].
String formatMonth(DateTime month, String languageCode) {
  return (DateFormat.yMMM(languageCode)..useNativeDigits = false).format(month);
}

/// EGP amount: `1,250.50 EGP` / `1,250.50 ج.م.`. Whole amounts drop the
/// piastres: `250 EGP`.
String formatEgp(double amount, String languageCode) {
  final isWhole = (amount * 100).round() % 100 == 0;
  final number = NumberFormat.decimalPatternDigits(
    locale: languageCode,
    decimalDigits: isWhole ? 0 : 2,
  ).format(amount);
  return '$number ${_egpSymbols[languageCode] ?? _egpSymbols['en']}';
}

/// A short countdown, minutes and two-digit seconds: `0:42`, `1:05`.
/// Western digits in both languages.
String formatCountdown(int seconds) {
  final safe = seconds < 0 ? 0 : seconds;
  final minutes = safe ~/ 60;
  final rest = (safe % 60).toString().padLeft(2, '0');
  return '$minutes:$rest';
}
