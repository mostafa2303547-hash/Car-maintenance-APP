import 'package:material_ui/material_ui.dart';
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
/// - iOS 26: a floating glass sheet that grows out of the button that opened
///   it ([from], the button's context); swipe it down to close.
/// - Android 12+: a bottom sheet with a drag handle.
Future<void> showCarSwitcher(BuildContext context, {BuildContext? from}) {
  if (!context.isCupertino) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const _CarSwitcher(),
    );
  }

  // Where the sheet grows from: the button's centre, as an alignment of
  // the screen.
  final screen = MediaQuery.sizeOf(context);
  var origin = Alignment.topLeft;
  final box = from?.findRenderObject();
  if (box is RenderBox && box.hasSize) {
    final centre = box.localToGlobal(box.size.center(Offset.zero));
    origin = Alignment(
      centre.dx / screen.width * 2 - 1,
      centre.dy / screen.height * 2 - 1,
    );
  }
  final reduceMotion = context.reduceMotion;
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: context.colors.scrim,
    transitionDuration: Duration(milliseconds: reduceMotion ? 150 : 420),
    pageBuilder: (_, _, _) => const _IosSheetFrame(child: _CarSwitcher()),
    transitionBuilder: (context, animation, _, child) {
      if (reduceMotion) {
        return FadeTransition(opacity: animation, child: child);
      }
      final grow = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: const Interval(0, 0.5),
        ),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.2, end: 1).animate(grow),
          alignment: origin,
          child: child,
        ),
      );
    },
  );
}

/// Places the iOS sheet at the bottom, 8 from the edges, and closes it on a
/// downward swipe.
class _IosSheetFrame extends StatelessWidget {
  const _IosSheetFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: GestureDetector(
          onVerticalDragEnd: (details) {
            if ((details.primaryVelocity ?? 0) > 200) Navigator.pop(context);
          },
          child: Material(type: MaterialType.transparency, child: child),
        ),
      ),
    );
  }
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
