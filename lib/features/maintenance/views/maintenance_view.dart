import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/categories_controller.dart';
import '../controllers/part_form_controller.dart';
import '../controllers/reminders_controller.dart';
import '../temp_1_5/in_memory_maintenance_data.dart';
import '../widgets/category_grid.dart';
import '../widgets/reminders_section.dart';

/// The Maintenance tab. Creates its controllers here (one set per screen);
/// [MaintenanceScreen] draws it.
class MaintenanceView extends StatelessWidget {
  const MaintenanceView({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO(1.5): use context.read of SelectedCarController, PartRepository
    // and CategoryRepository instead of the dev data.
    final data = InMemoryMaintenanceData.instance;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => CategoriesController(
            selectedCar: data,
            parts: data,
            categories: data,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => RemindersController(
            selectedCar: data,
            parts: data,
            categories: data,
          ),
        ),
      ],
      child: const MaintenanceScreen(),
    );
  }
}

/// The Maintenance tab's UI: "Vehicle status" with the category grid, then
/// the reminders. Reads [CategoriesController] and [RemindersController]
/// from above.
class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  final _remindersKey = GlobalKey();

  /// A category card was tapped: show its reminders.
  void _openCategory(CategoryTile tile) {
    context.read<RemindersController>().selectCategory(tile.key);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final remindersContext = _remindersKey.currentContext;
      if (remindersContext == null || !remindersContext.mounted) return;
      Scrollable.ensureVisible(
        remindersContext,
        duration: const Duration(milliseconds: 300),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<CategoriesController>();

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
    } else if (!controller.hasCar) {
      body = _centered(
        EmptyState(
          icon: Icons.directions_car_rounded,
          title: l10n.emptyCarTitle,
          message: l10n.emptyCarMessage,
        ),
      );
    } else {
      // Not a ListView: every child is built, so the reminders section can
      // be scrolled to.
      body = SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpace.s4,
          AppSpace.s2,
          AppSpace.s4,
          AppSpace.s6,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.maintenanceVehicleStatus,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpace.s3),
            CategoryGrid(
              tiles: controller.tiles,
              onAddPart: (tile) => Navigator.pushNamed(
                context,
                AppRoutes.partForm,
                arguments: PartFormArguments.add(tile.key),
              ),
              onOpen: _openCategory,
            ),
            const SizedBox(height: AppSpace.s6),
            RemindersSection(key: _remindersKey),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navMaintenance)),
      body: SafeArea(child: body),
    );
  }

  static Widget _centered(Widget child) =>
      Center(child: SingleChildScrollView(child: child));
}
