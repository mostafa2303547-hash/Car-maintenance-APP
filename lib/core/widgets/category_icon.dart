import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../models/built_in_categories.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// The fixed icon of a category, inside a 44px tile. Custom category ids and
/// the repair category `other` get the wrench. Category icons are not
/// mirrored in Arabic.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon(this.categoryKey, {super.key});

  final String categoryKey;

  static IconData iconFor(String categoryKey) => switch (categoryKey) {
    BuiltInCategories.oilFilter => Icons.oil_barrel_rounded,
    BuiltInCategories.tyres => Icons.tire_repair_rounded,
    BuiltInCategories.brakes => Icons.album_rounded,
    BuiltInCategories.motorService => Icons.car_repair_rounded,
    BuiltInCategories.suspension => Icons.compress_rounded,
    BuiltInCategories.electricalAc => Icons.bolt_rounded,
    _ => Icons.build_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: AppSize.iconTile,
      height: AppSize.iconTile,
      decoration: BoxDecoration(
        color: c.brandSoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Icon(iconFor(categoryKey), size: AppSize.icon, color: c.brandText),
    );
  }
}

/// Display name of a built-in category or `other`, from the ARB files.
/// Returns null for a custom category id: show the user's own name instead.
String? builtInCategoryName(AppLocalizations l10n, String categoryKey) {
  return switch (categoryKey) {
    BuiltInCategories.oilFilter => l10n.categoryOilFilter,
    BuiltInCategories.tyres => l10n.categoryTyres,
    BuiltInCategories.brakes => l10n.categoryBrakes,
    BuiltInCategories.motorService => l10n.categoryMotorService,
    BuiltInCategories.suspension => l10n.categorySuspension,
    BuiltInCategories.electricalAc => l10n.categoryElectricalAc,
    BuiltInCategories.other => l10n.categoryOther,
    _ => null,
  };
}
