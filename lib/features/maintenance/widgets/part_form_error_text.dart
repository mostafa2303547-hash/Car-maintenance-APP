import '../../../core/models/part.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/part_form_controller.dart';

/// The message of a part form [error], in the app language. [currentOdometer]
/// goes into the "above the current odometer" message.
String partFormErrorText(
  AppLocalizations l10n,
  PartFormError error,
  String languageCode, {
  int? currentOdometer,
}) {
  String number(int value) => formatNumber(value, languageCode);
  return switch (error) {
    PartFormError.nameEmpty => l10n.partErrorNameEmpty,
    PartFormError.categoryMissing => l10n.partErrorCategoryMissing,
    PartFormError.intervalMissing => l10n.partErrorIntervalMissing,
    PartFormError.numberInvalid => l10n.partErrorNumberInvalid,
    PartFormError.odometerMissing => l10n.partErrorOdometerMissing,
    PartFormError.odometerAboveCurrent => l10n.partErrorOdometerAboveCurrent(
      number(currentOdometer ?? 0),
    ),
    PartFormError.dateMissing => l10n.partErrorDateMissing,
    PartFormError.dateInFuture => l10n.partErrorDateInFuture,
    PartFormError.notifyPercentOutOfRange => l10n.partErrorNotifyPercentRange(
      number(Part.minNotifyPercent),
      number(Part.maxNotifyPercent),
    ),
  };
}
