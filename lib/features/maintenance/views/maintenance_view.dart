import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/controllers/selected_car_controller.dart';
import '../../../core/controllers/signed_in_uid.dart';
import '../../../core/data/repositories.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';
import '../../cars/widgets/car_switcher_sheet.dart';
import '../controllers/categories_controller.dart';
import '../controllers/part_form_controller.dart';
import '../controllers/reminders_controller.dart';
import '../widgets/category_grid.dart';
import '../widgets/category_name_dialog.dart';
import '../widgets/reminders_section.dart';

/// The Maintenance tab. Creates its controllers here (one set per screen)
/// on the selected car and the signed-in user's repositories;
/// [MaintenanceScreen] draws it.
class MaintenanceView extends StatelessWidget {
  const MaintenanceView({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.signedInUid;
    final repositories = context.read<Repositories>();
    final selectedCar = context.read<SelectedCarController>();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => CategoriesController(
            selectedCar: selectedCar,
            parts: repositories.part(uid),
            categories: repositories.category(uid),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => RemindersController(
            selectedCar: selectedCar,
            parts: repositories.part(uid),
            categories: repositories.category(uid),
          ),
        ),
      ],
      child: const MaintenanceScreen(),
    );
  }
}

/// The Maintenance tab's UI, in the module 2 page: the large adaptive title
/// with the car switcher, "Vehicle status" with the category grid, then the
/// reminders. Reads [CategoriesController] and [RemindersController] from
/// above.
class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  final _gridKey = GlobalKey();
  final _remindersKey = GlobalKey();

  /// A category card was tapped: show its reminders.
  void _openCategory(CategoryTile tile) {
    context.read<RemindersController>().selectCategory(tile.key);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToReminders());
  }

  /// Brings the reminders card into view. The page builds its items lazily,
  /// so from the top of the page that card (the last item) may not exist
  /// yet: then the page first scrolls to its end, which builds it.
  Future<void> _scrollToReminders() async {
    if (!mounted) return;
    final duration = context.reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 300);
    if (_remindersKey.currentContext == null) {
      final grid = _gridKey.currentContext;
      final position = grid == null ? null : Scrollable.maybeOf(grid)?.position;
      if (position == null) return;
      if (duration == Duration.zero) {
        position.jumpTo(position.maxScrollExtent);
      } else {
        await position.animateTo(
          position.maxScrollExtent,
          duration: duration,
          curve: Curves.easeInOut,
        );
      }
    }
    final reminders = _remindersKey.currentContext;
    if (reminders == null || !reminders.mounted) return;
    await Scrollable.ensureVisible(reminders, duration: duration);
  }

  /// Adds a custom category to the selected car.
  Future<void> _addCategory() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.read<CategoriesController>();
    final added = await showCategoryNameDialog(
      context,
      title: l10n.categoryDialogAddTitle,
      onSave: (name) {
        final error = controller.checkCategoryName(name);
        if (error == null) controller.addCategory(name);
        return error;
      },
    );
    if (added && mounted) showAppToast(context, l10n.categoryAddedMessage);
  }

  Future<void> _renameCategory(CategoryTile tile) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.read<CategoriesController>();
    await showCategoryNameDialog(
      context,
      title: l10n.categoryDialogRenameTitle,
      initialName: tile.customName ?? '',
      onSave: (name) {
        final error = controller.checkCategoryName(name, renamingId: tile.key);
        if (error == null) controller.renameCategory(tile.key, name);
        return error;
      },
    );
  }

  /// Asks first, saying how many parts go with the category.
  Future<void> _deleteCategory(CategoryTile tile) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.read<CategoriesController>();
    final languageCode = context.read<LanguageController>().languageCode;
    final count = controller.partCountOf(tile.key);
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.deleteCategoryTitle(tile.customName ?? ''),
      message: l10n.deleteCategoryMessage(
        count,
        formatNumber(count, languageCode),
      ),
      confirmLabel: l10n.deletePartConfirm,
      cancelLabel: l10n.partFormCancel,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    if (await controller.deleteCategory(tile.key) && mounted) {
      showAppToast(context, l10n.categoryDeletedMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<CategoriesController>();
    final car = controller.car;

    if (controller.isLoading || controller.hasError || car == null) {
      return AppPage(
        title: l10n.navMaintenance,
        children: [
          if (controller.isLoading)
            const Padding(
              padding: EdgeInsetsDirectional.all(AppSpace.s8),
              child: Center(child: CircularProgressIndicator.adaptive()),
            )
          else if (controller.hasError)
            EmptyState(
              icon: Icons.error_outline_rounded,
              title: l10n.maintenanceLoadErrorTitle,
              message: l10n.maintenanceLoadErrorMessage,
            )
          else
            EmptyState(
              icon: Icons.directions_car_rounded,
              title: l10n.emptyCarTitle,
              message: l10n.emptyCarMessage,
              actionLabel: l10n.addCar,
              onAction: () => Navigator.pushNamed(context, AppRoutes.carForm),
            ),
        ],
      );
    }

    return AppPage(
      title: l10n.navMaintenance,
      subtitle: car.name,
      leading: AppBarAction(
        icon: Icons.swap_horiz_rounded,
        tooltip: l10n.switchCarTooltip,
        onPressed: (button) => showCarSwitcher(context, from: button),
      ),
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpace.s1,
            bottom: AppSpace.s3,
          ),
          child: Semantics(
            header: true,
            child: Text(
              l10n.maintenanceVehicleStatus,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
        CategoryGrid(
          key: _gridKey,
          tiles: controller.tiles,
          onAddPart: (tile) => Navigator.pushNamed(
            context,
            AppRoutes.partForm,
            arguments: PartFormArguments.add(tile.key),
          ),
          onOpen: _openCategory,
          onRename: _renameCategory,
          onDelete: _deleteCategory,
        ),
        const SizedBox(height: AppSpace.s3),
        AppSecondaryButton(
          label: l10n.addCategory,
          icon: const Icon(Icons.add_rounded),
          onPressed: _addCategory,
        ),
        const SizedBox(height: AppSpace.s6),
        RemindersSection(key: _remindersKey),
      ],
    );
  }
}
