import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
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
import '../controllers/home_controller.dart';
import '../controllers/reminder_source.dart';
import '../widgets/last_repair_card.dart';
import '../widgets/odometer_card.dart';
import '../widgets/upcoming_card.dart';

/// The Home tab: the selected car's name, its odometer, its most urgent
/// reminders and its latest repair.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final uid = context.signedInUid;
        return HomeController(
          uid: uid,
          selectedCar: context.read<SelectedCarController>(),
          repairs: context.read<Repositories>().repair(uid),
          reminders: context.read<ReminderSource>(),
        );
      },
      child: const _HomeBody(),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody();

  /// The scan screen comes with module 4; until then Home says so.
  static bool get _canScan => AppRoutes.routes.containsKey(AppRoutes.scan);

  /// The full reminders list comes with module 3.
  static bool get _canSeeAll =>
      AppRoutes.routes.containsKey(AppRoutes.reminders);

  void _scan(BuildContext context) {
    if (_canScan) {
      Navigator.pushNamed(context, AppRoutes.scan);
      return;
    }
    // TODO(4.x): remove this branch once the scan route is registered.
    showAppToast(context, AppLocalizations.of(context)!.scanComingSoon);
  }

  void _addCar(BuildContext context) =>
      Navigator.pushNamed(context, AppRoutes.carForm);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<HomeController>();
    final language = context.watch<LanguageController>().languageCode;
    final ios = context.isCupertino;
    final car = controller.car;

    final add = AppBarAction(
      icon: Icons.add_rounded,
      tooltip: l10n.addCar,
      onPressed: (_) => _addCar(context),
    );

    if (controller.isLoading || car == null) {
      return AppPage(
        title: l10n.navHome,
        actions: [add],
        children: [
          if (controller.isLoading)
            const Padding(
              padding: EdgeInsetsDirectional.all(AppSpace.s8),
              child: Center(child: CircularProgressIndicator.adaptive()),
            )
          else
            EmptyState(
              icon: Icons.directions_car_rounded,
              title: l10n.emptyCarTitle,
              message: l10n.emptyCarMessage,
              actionLabel: l10n.addCar,
              onAction: () => _addCar(context),
            ),
        ],
      );
    }

    final weeklyKm = car.weeklyKm;
    return AppPage(
      title: car.name,
      subtitle: weeklyKm == null
          ? null
          : l10n.weeklyKmLine(formatNumber(weeklyKm, language)),
      leading: AppBarAction(
        icon: Icons.swap_horiz_rounded,
        tooltip: l10n.switchCarTooltip,
        onPressed: (button) => showCarSwitcher(context, from: button),
      ),
      actions: [add],
      floatingActionButton: ios
          ? null
          : FloatingActionButton.extended(
              // Tonal, as on the design canvas's Android Home.
              backgroundColor: context.colors.brandSoft,
              foregroundColor: context.colors.brandText,
              onPressed: () => _scan(context),
              icon: const Icon(Icons.photo_camera_rounded),
              label: Text(l10n.scanOdometer),
            ),
      children: [
        if (controller.error != null) ...[
          AppErrorBanner(message: l10n.homeLoadFailed),
          const SizedBox(height: AppSpace.s4),
        ],
        OdometerCard(
          km: car.currentOdometer,
          lastReadingDate: car.lastReadingDate,
          daysSinceReading: controller.daysSinceReading,
          onScan: ios ? () => _scan(context) : null,
        ),
        const SizedBox(height: AppSpace.s4),
        UpcomingCard(
          reminders: controller.reminders,
          loaded: controller.remindersLoaded,
          weeklyKmSet: (weeklyKm ?? 0) > 0,
          onSeeAll: _canSeeAll
              ? () => Navigator.pushNamed(context, AppRoutes.reminders)
              : null,
        ),
        const SizedBox(height: AppSpace.s4),
        LastRepairCard(
          repair: controller.latestRepair,
          loaded: controller.repairsLoaded,
        ),
      ],
    );
  }
}
