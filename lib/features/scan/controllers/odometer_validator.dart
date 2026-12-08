enum OdometerValidation { valid, lower, warning }

class OdometerValidator {
  /// A reading above the expected limit is a warning, not a rejection.
  static OdometerValidation validate({
    required int currentOdometer,
    required int newReading,
    required int? weeklyKm,
    required DateTime lastReadingDate,
    required DateTime now,
  }) {
    if (newReading < currentOdometer) return OdometerValidation.lower;

    final elapsedDays = now.difference(lastReadingDate).inDays;
    final days = elapsedDays < 0 ? 0 : elapsedDays;
    final dailyKm = (weeklyKm ?? 0) / 7;
    final expectedLimit = currentOdometer + dailyKm * days * 2 + 500;

    if (newReading > expectedLimit) return OdometerValidation.warning;
    return OdometerValidation.valid;
  }
}
