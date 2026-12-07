import '../../../l10n/app_localizations.dart';
import '../car_form_validator.dart' as keys;

/// Turns the car form's error keys into translated text.
extension CarMessages on AppLocalizations {
  String? carFieldError(String? key) {
    return switch (key) {
      null => null,
      keys.carErrorRequired => errorFieldRequired,
      keys.carErrorWholeNumber => errorWholeKm,
      keys.carErrorOdometerRange => errorOdometerRange,
      keys.carErrorWeeklyKmRange => errorWeeklyKmRange,
      _ => authErrorUnknown,
    };
  }
}
