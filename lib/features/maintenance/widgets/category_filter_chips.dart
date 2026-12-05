import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/reminders_controller.dart';
import 'category_name.dart';

/// "All (5)", "Braking System (1)", ...: one chip per category that has
/// parts. Scrolls sideways when the chips do not fit.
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
          ChoiceChip(
            label: Text(l10n.remindersFilterAll(number(totalCount))),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),
          for (final filter in filters) ...[
            const SizedBox(width: AppSpace.s2),
            ChoiceChip(
              label: Text(
                l10n.remindersFilterCategory(
                  categoryDisplayName(l10n, filter.key, filter.customName),
                  number(filter.count),
                ),
              ),
              selected: selected == filter.key,
              onSelected: (_) => onSelected(filter.key),
            ),
          ],
        ],
      ),
    );
  }
}
