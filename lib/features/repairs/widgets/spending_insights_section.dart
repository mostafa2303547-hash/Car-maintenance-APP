import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../l10n/app_localizations.dart';
import '../../maintenance/widgets/category_name.dart';
import '../controllers/spending_insights.dart';

/// Spending insights (task 5.5): an expandable card on the Repairs tab with
/// fl_chart bar charts of spending by month, by category and by shop. It
/// shows the repairs the list shows, so it follows the current filters.
class SpendingInsightsSection extends StatelessWidget {
  const SpendingInsightsSection({
    super.key,
    required this.insights,
    required this.customNameOf,
    required this.shopNameOf,
  });

  final SpendingInsights insights;

  /// The user's name of a custom category id; null for a built-in key.
  final String? Function(String key) customNameOf;

  /// A shop id's name; null for [SpendingInsights.noShop].
  final String? Function(String shopId) shopNameOf;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final language = context.watch<LanguageController>().languageCode;
    final textTheme = Theme.of(context).textTheme;
    String egp(double amount) => formatEgp(amount, language);

    return Card(
      margin: EdgeInsetsDirectional.zero,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Icon(Icons.insights_rounded, color: context.colors.brandText),
        title: Text(l10n.insightsTitle, style: textTheme.titleMedium),
        subtitle: Text(l10n.insightsSubtitle(egp(insights.total))),
        childrenPadding: const EdgeInsetsDirectional.only(
          start: AppSpace.s4,
          end: AppSpace.s4,
          bottom: AppSpace.s4,
        ),
        children: [
          _ChartBlock(
            title: l10n.insightsByMonth,
            total: egp(insights.total),
            bars: [
              for (final month in insights.byMonth)
                _Bar(
                  label: formatMonth(month.month, language),
                  amount: month.amount,
                ),
            ],
            tooltip: egp,
          ),
          const SizedBox(height: AppSpace.s6),
          _ChartBlock(
            title: l10n.insightsByCategory,
            total: egp(insights.total),
            bars: [
              for (final group in insights.byCategory)
                _Bar(
                  label: categoryDisplayName(
                    l10n,
                    group.key,
                    customNameOf(group.key),
                  ),
                  icon: CategoryIcon.iconFor(group.key),
                  amount: group.amount,
                ),
            ],
            tooltip: egp,
          ),
          const SizedBox(height: AppSpace.s6),
          _ChartBlock(
            title: l10n.insightsByShop,
            total: egp(insights.total),
            bars: [
              for (final group in insights.byShop)
                _Bar(
                  label: shopNameOf(group.key) ?? l10n.repairNoShop,
                  amount: group.amount,
                ),
            ],
            tooltip: egp,
          ),
        ],
      ),
    );
  }
}

/// One bar: its label (under the bar, or in the legend when [icon] is set)
/// and amount.
class _Bar {
  const _Bar({required this.label, required this.amount, this.icon});

  final String label;
  final IconData? icon;
  final double amount;
}

/// A titled bar chart with its total, then a legend of every bar with its
/// amount, so each value can be read without touching the chart.
class _ChartBlock extends StatelessWidget {
  const _ChartBlock({
    required this.title,
    required this.total,
    required this.bars,
    required this.tooltip,
  });

  static const _height = 180.0;
  static const _barSpace = 56.0;

  /// The gap between the bars and their labels.
  static const _labelGap = AppSpace.s2;

  final String title;
  final String total;
  final List<_Bar> bars;
  final String Function(double amount) tooltip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final c = context.colors;
    final barColor = Theme.of(context).colorScheme.primary;
    final maxAmount = bars.fold(0.0, (m, bar) => math.max(m, bar.amount));
    // Room under the bars for a label of two full lines at the phone's text
    // size ("ديسمبر 2026" wraps), plus the gap above it.
    final labelStyle = textTheme.labelSmall!;
    final labelLine =
        MediaQuery.textScalerOf(context).scale(labelStyle.fontSize!) *
        (labelStyle.height ?? 1);
    final labelSpace = (_labelGap + 2 * labelLine).ceilToDouble();

    final chart = BarChart(
      BarChartData(
        maxY: maxAmount == 0 ? 1 : maxAmount * 1.15,
        alignment: BarChartAlignment.spaceAround,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          topTitles: const AxisTitles(),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: labelSpace,
              getTitlesWidget: (value, meta) {
                final bar = bars[value.toInt()];
                return SideTitleWidget(
                  meta: meta,
                  space: _labelGap,
                  child: bar.icon != null
                      ? Icon(
                          bar.icon,
                          size: AppSize.iconSmall,
                          color: c.inkMuted,
                        )
                      : SizedBox(
                          width: _barSpace - 4,
                          child: Text(
                            bar.label,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: labelStyle.copyWith(color: c.inkMuted),
                          ),
                        ),
                );
              },
            ),
          ),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => c.surfaceHigh,
            getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                BarTooltipItem(
                  '${bars[group.x].label}\n${tooltip(rod.toY)}',
                  textTheme.labelMedium!.copyWith(color: c.ink),
                ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < bars.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: bars[i].amount,
                  color: barColor,
                  width: 20,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.sm),
                  ),
                ),
              ],
            ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: textTheme.titleSmall)),
            Text(l10n.insightsTotal(total), style: textTheme.labelLarge),
          ],
        ),
        const SizedBox(height: AppSpace.s3),
        // Charts are drawn left to right in both languages; many bars
        // scroll sideways instead of getting too thin.
        Directionality(
          textDirection: TextDirection.ltr,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = math.max(
                constraints.maxWidth,
                bars.length * _barSpace,
              );
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(width: width, height: _height, child: chart),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpace.s2),
        for (final bar in bars)
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              vertical: AppSpace.s1,
            ),
            child: Row(
              children: [
                if (bar.icon != null) ...[
                  Icon(bar.icon, size: AppSize.iconSmall, color: c.brandText),
                  const SizedBox(width: AppSpace.s2),
                ],
                Expanded(
                  child: Text(
                    bar.label,
                    style: textTheme.bodyMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(tooltip(bar.amount), style: textTheme.bodyMedium),
              ],
            ),
          ),
      ],
    );
  }
}
