/// Checks for the car form. Each returns null when the value is valid,
/// otherwise the ARB key of the message to show. The view looks the key up
/// with `CarMessages.carFieldError`.
library;

const carErrorRequired = 'errorFieldRequired';
const carErrorWholeNumber = 'errorWholeKm';
const carErrorOdometerRange = 'errorOdometerRange';
const carErrorWeeklyKmRange = 'errorWeeklyKmRange';

/// The highest odometer the form accepts, in km.
const kMaxOdometer = 999999;

/// The highest average km per week the form accepts.
const kMaxWeeklyKm = 5000;

const _arabicDigits = '٠١٢٣٤٥٦٧٨٩';
const _persianDigits = '۰۱۲۳۴۵۶۷۸۹';

/// Reads a whole number of km as typed: spaces and thousands separators
/// (`52,340`, `52٬340`) are ignored, and Arabic digits count. Returns null
/// for an empty field; throws [FormatException] for anything else that is
/// not a whole number.
int? parseKm(String text) {
  final buffer = StringBuffer();
  for (final char in text.trim().split('')) {
    final arabic = _arabicDigits.indexOf(char);
    final persian = _persianDigits.indexOf(char);
    if (arabic >= 0) {
      buffer.write(arabic);
    } else if (persian >= 0) {
      buffer.write(persian);
    } else if (char != ',' && char != '٬' && char != ' ') {
      buffer.write(char);
    }
  }
  final digits = buffer.toString();
  if (digits.isEmpty) return null;
  if (!RegExp(r'^\d+$').hasMatch(digits)) throw FormatException(text);
  return int.parse(digits);
}

String? validateCarName(String? name) {
  if ((name?.trim() ?? '').isEmpty) return carErrorRequired;
  return null;
}

/// Required, 0 to [kMaxOdometer].
String? validateOdometer(String text) {
  final int? km;
  try {
    km = parseKm(text);
  } on FormatException {
    return carErrorWholeNumber;
  }
  if (km == null) return carErrorRequired;
  if (km > kMaxOdometer) return carErrorOdometerRange;
  return null;
}

/// Optional, 0 to [kMaxWeeklyKm].
String? validateWeeklyKm(String text) {
  final int? km;
  try {
    km = parseKm(text);
  } on FormatException {
    return carErrorWholeNumber;
  }
  if (km != null && km > kMaxWeeklyKm) return carErrorWeeklyKmRange;
  return null;
}
