import '../../../l10n/app_localizations.dart';
import '../controllers/repair_form_controller.dart';

/// Turns the repair form's errors into translated text.
extension RepairMessages on AppLocalizations {
  String? repairFieldError(RepairFormError? error) {
    return switch (error) {
      null => null,
      RepairFormError.titleEmpty => repairErrorTitleEmpty,
      RepairFormError.categoryMissing => repairErrorCategoryMissing,
      RepairFormError.dateMissing => repairErrorDateMissing,
      RepairFormError.odometerMissing => repairErrorOdometerMissing,
      RepairFormError.odometerInvalid => repairErrorOdometerInvalid,
      RepairFormError.costMissing => repairErrorCostMissing,
      RepairFormError.costInvalid => repairErrorCostInvalid,
    };
  }
}
