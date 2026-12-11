import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/selected_car_controller.dart';
import '../../../core/controllers/signed_in_uid.dart';
import '../../../core/data/repositories.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/reminders_controller.dart';
import '../widgets/category_filter_chips.dart';
import '../widgets/maintenance_card.dart';
import '../widgets/reminder_tile.dart';

/// The See all screen (AppRoutes.reminders): every reminder of the selected
/// car, most urgent first. The route argument is the category to start with
/// (a String key), or null for All. Opened from Maintenance and from Home.
class RemindersView extends StatelessWidget {
  const RemindersView({super.key});

  @override
  Widget build(BuildContext context) {
    final initialCategory = ModalRoute.of(context)?.settings.arguments;
    return ChangeNotifierProvider(
      create: (context) {
        final uid = context.signedInUid;
        final repositories = context.read<Repositories>();
        return RemindersController(
          selectedCar: context.read<SelectedCarController>(),
          parts: repositories.part(uid),
          categories: repositories.category(uid),
          initialCategory: initialCategory is String ? initialCategory : null,
        );
      },
      child: const RemindersScreen(),
    );
  }
}

/// The See all screen's UI: a pushed module 2 page with the filter chips
/// and one card per reminder. Reads [RemindersController] from above.
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<RemindersController>();

    final List<Widget> children;
    if (controller.isLoading) {
      children = const [
        Padding(
          padding: EdgeInsetsDirectional.all(AppSpace.s8),
          child: Center(child: CircularProgressIndicator.adaptive()),
        ),
      ];
    } else if (controller.hasError) {
      children = [
        EmptyState(
          icon: Icons.error_outline_rounded,
          title: l10n.maintenanceLoadErrorTitle,
          message: l10n.maintenanceLoadErrorMessage,
        ),
      ];
    } else if (controller.totalCount == 0) {
      children = [
        EmptyState(
          icon: Icons.handyman_rounded,
          title: l10n.emptyPartsTitle,
          message: l10n.emptyPartsMessage,
        ),
      ];
    } else {
      children = [
        CategoryFilterChips(
          filters: controller.filters,
          totalCount: controller.totalCount,
          selected: controller.selectedCategory,
          onSelected: (key) =>
              context.read<RemindersController>().selectCategory(key),
        ),
        const SizedBox(height: AppSpace.s3),
        for (final (index, item) in controller.items.indexed) ...[
          if (index > 0) const SizedBox(height: AppSpace.s3),
          MaintenanceCard(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpace.s4,
              vertical: AppSpace.s1,
            ),
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.partDetails,
              arguments: item.part.id,
            ),
            child: ReminderTile(item: item),
          ),
        ],
      ];
    }

    return AppPage(
      title: l10n.remindersTitle,
      subtitle: controller.car?.name,
      pushed: true,
      children: children,
    );
  }
}
