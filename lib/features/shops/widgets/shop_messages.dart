import '../../../core/widgets/category_icon.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/shop_form_controller.dart';

/// Shop texts that depend on a value: form errors and category names.
extension ShopMessages on AppLocalizations {
  String? shopFieldError(ShopFormError? error) {
    return switch (error) {
      null => null,
      ShopFormError.nameEmpty => shopErrorNameEmpty,
      ShopFormError.mapsUrlInvalid => shopErrorMapsUrlInvalid,
    };
  }

  /// A [Shop.worksOn] entry as shown: the ARB name of a built-in category
  /// key, otherwise the custom category's own name, as stored.
  String shopWorksOnName(String entry) =>
      builtInCategoryName(this, entry) ?? entry;
}
