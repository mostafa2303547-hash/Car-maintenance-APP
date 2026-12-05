import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/reminders_controller.dart';
import '../temp_1_5/in_memory_maintenance_data.dart';
import '../widgets/category_filter_chips.dart';
import '../widgets/reminder_tile.dart';

/// The See all screen (AppRoutes.reminders): every reminder, most urgent
/// first. The route argument is the category to start with (a String key),
/// or null for All.
class RemindersView extends StatelessWidget {
  const RemindersView({super.key});

  @override
  Widget build(BuildContext context) {
    final initialCategory = ModalRoute.of(context)?.settings.arguments;
    return ChangeNotifierProvider(
      create: (_) {
        // TODO(1.5): use context.read of SelectedCarController,
        // PartRepository and CategoryRepository instead of the dev data.
        final data = InMemoryMaintenanceData.instance;
        return RemindersController(
          selectedCar: data,
          parts: data,
          categories: data,
          initialCategory: initialCategory is String ? initialCategory : null,
        );
      },
      child: const RemindersScreen(),
    );
  }
}

/// The See all screen's UI. Reads [RemindersController] from above.
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<RemindersController>();

    final Widget body;
    if (controller.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (controller.hasError) {
      body = _centered(
        EmptyState(
          icon: Icons.error_outline_rounded,
          title: l10n.maintenanceLoadErrorTitle,
          message: l10n.maintenanceLoadErrorMessage,
        ),
      );
    } else if (controller.totalCount == 0) {
      body = _centered(
        EmptyState(
          icon: Icons.handyman_rounded,
          title: l10n.emptyPartsTitle,
          message: l10n.emptyPartsMessage,
        ),
      );
    } else {
      final items = controller.items;
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpace.s4,
              AppSpace.s2,
              AppSpace.s4,
              AppSpace.s3,
            ),
            child: CategoryFilterChips(
              filters: controller.filters,
              totalCount: controller.totalCount,
              selected: controller.selectedCategory,
              onSelected: (key) =>
                  context.read<RemindersController>().selectCategory(key),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpace.s4,
                0,
                AppSpace.s4,
                AppSpace.s6,
              ),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpace.s3),
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: ReminderTile(
                    item: item,
                    padding: const EdgeInsetsDirectional.all(AppSpace.s4),
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.partDetails,
                      arguments: item.part.id,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.remindersTitle)),
      body: SafeArea(child: body),
    );
  }

  static Widget _centered(Widget child) =>
      Center(child: SingleChildScrollView(child: child));
}
