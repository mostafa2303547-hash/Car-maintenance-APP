import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/categories_controller.dart';
import '../temp_1_5/in_memory_maintenance_data.dart';
import '../widgets/category_grid.dart';

/// The Maintenance tab. Creates its controller here (one per screen);
/// [MaintenanceScreen] draws it.
class MaintenanceView extends StatelessWidget {
  const MaintenanceView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        // TODO(1.5): use context.read of SelectedCarController,
        // PartRepository and CategoryRepository instead of the dev data.
        final data = InMemoryMaintenanceData.instance;
        return CategoriesController(
          selectedCar: data,
          parts: data,
          categories: data,
        );
      },
      child: const MaintenanceScreen(),
    );
  }
}

/// The Maintenance tab's UI: "Vehicle status" with the category grid.
/// Reads [CategoriesController] from above.
class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key});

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
      body = ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpace.s4,
          AppSpace.s2,
          AppSpace.s4,
          AppSpace.s6,
        ),
        children: [
          Text(
            l10n.maintenanceVehicleStatus,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpace.s3),
          CategoryGrid(
            tiles: controller.tiles,
            // TODO(3.5): open the part form with this category.
            onAddPart: (_) {},
          ),
        ],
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
