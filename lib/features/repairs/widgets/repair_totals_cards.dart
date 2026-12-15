import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/repair_filter.dart';

/// The two cards at the top of the Repairs tab: Total repair cost (with the
/// count) and This year. Both follow the current search and filters.
class RepairTotalsCards extends StatelessWidget {
  const RepairTotalsCards({super.key, required this.totals});

  final RepairTotals totals;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final language = context.watch<LanguageController>().languageCode;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _TotalCard(
              title: l10n.repairsTotalTitle,
              amount: formatEgp(totals.totalCost, language),
              detail: l10n.repairsCount(totals.count),
            ),
          ),
          const SizedBox(width: AppSpace.s3),
          Expanded(
            child: _TotalCard(
              title: l10n.repairsThisYearTitle,
              amount: formatEgp(totals.thisYearCost, language),
              detail: l10n.repairsCount(totals.thisYearCount),
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({
    required this.title,
    required this.amount,
    required this.detail,
  });

  final String title;
  final String amount;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = context.colors.inkMuted;
    return Card(
      margin: EdgeInsetsDirectional.zero,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpace.s4),
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.bodyMedium?.copyWith(color: muted)),
              const SizedBox(height: AppSpace.s1),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(amount, style: textTheme.titleLarge),
              ),
              Text(detail, style: textTheme.bodySmall?.copyWith(color: muted)),
            ],
          ),
        ),
      ),
    );
  }
}
