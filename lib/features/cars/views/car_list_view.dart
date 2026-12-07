import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/selected_car_controller.dart';
import '../../../core/controllers/signed_in_uid.dart';
import '../../../core/data/repositories.dart';
import '../../../core/models/car.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/car_list_controller.dart';
import 'car_form_view.dart';
import '../widgets/car_row.dart';

/// My cars (More → My cars, or "Edit cars" in the switcher): pick, edit,
/// delete and add cars. Route: AppRoutes.carList.
class CarListView extends StatelessWidget {
  const CarListView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CarListController(
        context.read<Repositories>().car(context.signedInUid),
      ),
      child: const _CarList(),
    );
  }
}

class _CarList extends StatelessWidget {
  const _CarList();

  Future<void> _delete(BuildContext context, Car car) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.deleteCarTitle(car.name),
      message: l10n.deleteCarMessage,
      confirmLabel: l10n.deleteButton,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final deleted = await context.read<CarListController>().delete(car.id);
    if (deleted && context.mounted) showAppToast(context, l10n.carDeleted);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selected = context.watch<SelectedCarController>();
    final controller = context.watch<CarListController>();
    final c = context.colors;

    void addCar() => Navigator.pushNamed(context, AppRoutes.carForm);

    return AppFormScaffold(
      horizontalPadding: AppSpace.s4,
      top: AppFormBar(
        title: l10n.myCarsTitle,
        trailing: context.isCupertino
            ? IconButton(
                tooltip: l10n.addCar,
                onPressed: addCar,
                icon: Icon(Icons.add_rounded, color: c.brandText),
              )
            : null,
      ),
      form: [
        const SizedBox(height: AppSpace.s4),
        if (controller.failed) ...[
          AppErrorBanner(message: l10n.carDeleteFailed),
          const SizedBox(height: AppSpace.s4),
        ],
        if (selected.cars.isEmpty)
          EmptyState(
            icon: Icons.directions_car_rounded,
            title: l10n.emptyCarTitle,
            message: l10n.emptyCarMessage,
          )
        else
          AppListGroup(
            children: [
              for (final car in selected.cars)
                CarRow(
                  car: car,
                  selected: car.id == selected.selectedCar?.id,
                  onTap: () => selected.select(car.id),
                  actions: [
                    IconButton(
                      tooltip: l10n.editCarTooltip,
                      onPressed: () => Navigator.pushNamed(
                        context,
                        AppRoutes.carForm,
                        arguments: CarFormArgs(car: car),
                      ),
                      icon: Icon(Icons.edit_rounded, color: c.inkMuted),
                    ),
                    controller.deletingId == car.id
                        ? const Padding(
                            padding: EdgeInsetsDirectional.all(AppSpace.s3),
                            child: SizedBox.square(
                              dimension: AppSize.icon,
                              child: CircularProgressIndicator.adaptive(
                                strokeWidth: 2,
                              ),
                            ),
                          )
                        : IconButton(
                            tooltip: l10n.deleteCarTooltip,
                            onPressed: () => _delete(context, car),
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              color: c.danger,
                            ),
                          ),
                  ],
                ),
            ],
          ),
      ],
      bottom: [
        if (!context.isCupertino || selected.cars.isEmpty)
          AppSecondaryButton(
            label: l10n.addCar,
            icon: const Icon(Icons.add_rounded),
            onPressed: addCar,
          ),
      ],
    );
  }
}
