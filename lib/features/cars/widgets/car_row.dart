import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/models/car.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../l10n/app_localizations.dart';

/// One car in a list: car icon, name and odometer, a check when it is the
/// selected car, and optional [actions] at the end.
class CarRow extends StatelessWidget {
  const CarRow({
    super.key,
    required this.car,
    required this.selected,
    this.onTap,
    this.actions = const [],
  });

  final Car car;
  final bool selected;
  final VoidCallback? onTap;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final language = context.watch<LanguageController>().languageCode;
    return Semantics(
      selected: selected,
      child: AppListRow(
        leading: const AppIconTile(Icons.directions_car_rounded),
        title: car.name,
        subtitle: l10n.kmValue(formatNumber(car.currentOdometer, language)),
        onTap: onTap,
        showChevron: false,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected)
              Icon(
                Icons.check_rounded,
                color: context.colors.brandText,
                semanticLabel: l10n.selectedCar,
              ),
            ...actions,
          ],
        ),
      ),
    );
  }
}
