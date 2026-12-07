import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/selected_car_controller.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../l10n/app_localizations.dart';
import 'car_row.dart';

/// Opens the car switcher, the only car list in the app: tap a car to show
/// it on every screen. Also adds a car, and opens My cars to edit or delete.
/// - iOS 26: a floating glass sheet.
/// - Android 12+: a bottom sheet with a drag handle.
Future<void> showCarSwitcher(BuildContext context) {
  final ios = context.isCupertino;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: !ios,
    backgroundColor: ios ? const Color(0x00000000) : null,
    elevation: ios ? 0 : null,
    builder: (_) => const _CarSwitcher(),
  );
}

class _CarSwitcher extends StatelessWidget {
  const _CarSwitcher();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selected = context.watch<SelectedCarController>();
    final ios = context.isCupertino;
    final c = context.colors;

    void addCar() {
      Navigator.pop(context);
      Navigator.pushNamed(context, AppRoutes.carForm);
    }

    final list = AppListGroup(
      children: [
        for (final car in selected.cars)
          CarRow(
            car: car,
            selected: car.id == selected.selectedCar?.id,
            onTap: () {
              selected.select(car.id);
              Navigator.pop(context);
            },
          ),
      ],
    );
    final editCars = AppTextButton(
      label: l10n.manageCars,
      onPressed: () {
        Navigator.pop(context);
        Navigator.pushNamed(context, AppRoutes.carList);
      },
    );

    if (!ios) {
      return Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpace.s4,
          0,
          AppSpace.s4,
          AppSpace.s6,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.myCarsTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: AppSpace.s3),
              list,
              const SizedBox(height: AppSpace.s4),
              AppSecondaryButton(
                label: l10n.addCar,
                icon: const Icon(Icons.add_rounded),
                onPressed: addCar,
              ),
              editCars,
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsetsDirectional.all(AppSpace.s2),
      child: GlassSurface(
        strong: true,
        borderRadius: BorderRadius.circular(AppRadius.xxxl),
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpace.s4,
          AppSpace.s3,
          AppSpace.s4,
          AppSpace.s4,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .closeButtonTooltip,
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close_rounded, color: c.ink),
                  ),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.myCarsTitle,
                        textAlign: TextAlign.center,
                        style: AppText.iosInlineTitle.copyWith(color: c.ink),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.addCar,
                    onPressed: addCar,
                    icon: Icon(Icons.add_rounded, color: c.brandText),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.s3),
              list,
              const SizedBox(height: AppSpace.s2),
              editCars,
            ],
          ),
        ),
      ),
    );
  }
}
