import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/reminders_controller.dart';
import 'category_name.dart';

/// "All (5)", "Braking System (1)", ...: one chip per category that has
/// parts. Scrolls sideways when the chips do not fit. Per the design
/// system: capsules on iOS, `radius-md` on Android; the selected chip is
/// `brandSoft` with `brandText`, and on Android it also has a check.
class CategoryFilterChips extends StatelessWidget {
  const CategoryFilterChips({
    super.key,
    required this.filters,
    required this.totalCount,
    required this.selected,
    required this.onSelected,
  });

  final List<CategoryFilter> filters;
  final int totalCount;

  /// The selected category key; null for All.
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final languageCode = context.watch<LanguageController>().languageCode;
    String number(int value) => formatNumber(value, languageCode);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterChip(
            label: l10n.remindersFilterAll(number(totalCount)),
            selected: selected == null,
            onSelected: () => onSelected(null),
          ),
          for (final filter in filters) ...[
            const SizedBox(width: AppSpace.s2),
            _FilterChip(
              label: l10n.remindersFilterCategory(
                categoryDisplayName(l10n, filter.key, filter.customName),
                number(filter.count),
              ),
              selected: selected == filter.key,
              onSelected: () => onSelected(filter.key),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ios = context.isCupertino;
    final textTheme = Theme.of(context).textTheme;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: !ios,
      checkmarkColor: c.brandText,
      selectedColor: c.brandSoft,
      backgroundColor: ios ? c.surfaceHigh : c.surface,
      labelStyle: textTheme.labelLarge?.copyWith(
        color: selected ? c.brandText : c.ink,
      ),
      side: selected || ios ? BorderSide.none : BorderSide(color: c.lineStrong),
      shape: ios
          ? const StadiumBorder()
          : RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
    );
  }
}
