import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/section_card.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/part_form_controller.dart';
import '../controllers/reminders_controller.dart';
import 'category_filter_chips.dart';
import 'reminder_tile.dart';

/// The "Reminders" card on the Maintenance tab: filter chips and the most
/// urgent reminders, with See all. With a category chip selected, an Add
/// part button adds a part to that category. Hidden while the car has no
/// parts.
class RemindersSection extends StatelessWidget {
  const RemindersSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<RemindersController>();
    if (controller.isLoading ||
        controller.hasError ||
        controller.totalCount == 0) {
      return const SizedBox.shrink();
    }

    final items = controller.previewItems;
    final selectedCategory = controller.selectedCategory;
    return SectionCard(
      title: l10n.remindersTitle,
      action: TextButton(
        onPressed: () => Navigator.pushNamed(
          context,
          AppRoutes.reminders,
          arguments: controller.selectedCategory,
        ),
        child: Text(l10n.seeAll),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CategoryFilterChips(
            filters: controller.filters,
            totalCount: controller.totalCount,
            selected: controller.selectedCategory,
            onSelected: (key) =>
                context.read<RemindersController>().selectCategory(key),
          ),
          const SizedBox(height: AppSpace.s1),
          for (final (index, item) in items.indexed) ...[
            if (index > 0) const Divider(),
            ReminderTile(
              item: item,
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.partDetails,
                arguments: item.part.id,
              ),
            ),
          ],
          // One category shown: another part can be added to it here.
          if (selectedCategory != null) ...[
            const Divider(),
            const SizedBox(height: AppSpace.s1),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.partForm,
                  arguments: PartFormArguments.add(selectedCategory),
                ),
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.addPart),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
