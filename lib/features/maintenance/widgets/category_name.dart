import '../../../core/widgets/category_icon.dart';
import '../../../l10n/app_localizations.dart';

/// The name to show for category [key]: the ARB name of a built-in category,
/// otherwise the user's own [customName].
String categoryDisplayName(
  AppLocalizations l10n,
  String key,
  String? customName,
) {
  return builtInCategoryName(l10n, key) ?? customName ?? '';
}
