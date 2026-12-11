import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/models/repair.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../l10n/app_localizations.dart';

/// Home's "Last repair" card: the newest repair's title, date, odometer and
/// cost, or a short note when the car has none.
class LastRepairCard extends StatelessWidget {
  const LastRepairCard({super.key, required this.repair, required this.loaded});

  final Repair? repair;
  final bool loaded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final language = context.watch<LanguageController>().languageCode;
    final textTheme = Theme.of(context).textTheme;
    final c = context.colors;
    final repair = this.repair;

    final Widget child;
    if (!loaded) {
      child = const Padding(
        padding: EdgeInsetsDirectional.all(AppSpace.s4),
        child: Center(child: CircularProgressIndicator.adaptive()),
      );
    } else if (repair == null) {
      child = Text(
        l10n.emptyRepairsTitle,
        style: textTheme.bodyMedium?.copyWith(color: c.inkMuted),
      );
    } else {
      child = MergeSemantics(
        child: Row(
          children: [
            CategoryIcon(repair.category),
            const SizedBox(width: AppSpace.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(repair.title, style: textTheme.titleMedium),
                  Text(
                    l10n.repairDateKm(
                      formatDate(repair.date, language),
                      formatNumber(repair.odometer, language),
                    ),
                    style: textTheme.bodyMedium?.copyWith(color: c.inkMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpace.s2),
            Text(
              formatEgp(repair.costEgp, language),
              style: textTheme.titleMedium,
            ),
          ],
        ),
      );
    }

    return AppSectionCard(title: l10n.lastRepairTitle, child: child);
  }
}
