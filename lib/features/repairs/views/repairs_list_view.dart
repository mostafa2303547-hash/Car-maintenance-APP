import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/controllers/selected_car_controller.dart';
import '../../../core/controllers/signed_in_uid.dart';
import '../../../core/data/repositories.dart';
import '../../../core/models/repair.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';
import '../../maintenance/widgets/category_filter_chips.dart';
import '../controllers/repairs_controller.dart';
import '../widgets/repair_filters_sheet.dart';
import '../widgets/repair_totals_cards.dart';
import '../widgets/spending_insights_section.dart';

/// The Repairs tab inside Services (task 5.3). Creates [RepairsController]
/// on the selected car; [RepairsScreen] draws it.
///
/// Kept alive while the Shops tab is shown, so the search, the filters and
/// the loaded repairs are still there when the user comes back.
class RepairsListView extends StatefulWidget {
  const RepairsListView({super.key});

  @override
  State<RepairsListView> createState() => _RepairsListViewState();
}

class _RepairsListViewState extends State<RepairsListView>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ChangeNotifierProvider(
      create: (context) {
        final uid = context.signedInUid;
        final repositories = context.read<Repositories>();
        return RepairsController(
          selectedCar: context.read<SelectedCarController>(),
          repairs: repositories.repair(uid),
          categories: repositories.category(uid),
          shops: repositories.shop(uid),
        );
      },
      child: const RepairsScreen(),
    );
  }
}

/// The Repairs tab's UI: totals, search, category chips, More filters, Add
/// repair and the list. Reads [RepairsController] from above.
class RepairsScreen extends StatefulWidget {
  const RepairsScreen({super.key});

  @override
  State<RepairsScreen> createState() => _RepairsScreenState();
}

class _RepairsScreenState extends State<RepairsScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _addRepair() => Navigator.pushNamed(context, AppRoutes.repairForm);

  void _editRepair(Repair repair) =>
      Navigator.pushNamed(context, AppRoutes.repairForm, arguments: repair);

  Future<void> _openMoreFilters() async {
    final controller = context.read<RepairsController>();
    final result = await showRepairFiltersSheet(
      context,
      filter: controller.filter,
      shops: controller.shops,
    );
    if (result == null || !mounted) return;
    controller.applyMoreFilters(
      from: result.from,
      to: result.to,
      minCost: result.minCost,
      maxCost: result.maxCost,
      shopId: result.shopId,
    );
  }

  void _clearFilters() {
    _search.clear();
    context.read<RepairsController>().clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<RepairsController>();

    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }
    if (controller.hasError) {
      return _centered(
        EmptyState(
          icon: Icons.error_outline_rounded,
          title: l10n.repairsLoadErrorTitle,
          message: l10n.repairsLoadErrorMessage,
        ),
      );
    }
    if (!controller.hasCar) {
      return _centered(
        EmptyState(
          icon: Icons.directions_car_rounded,
          title: l10n.emptyCarTitle,
          message: l10n.emptyCarMessage,
        ),
      );
    }
    if (controller.allRepairs.isEmpty) {
      return _centered(
        EmptyState(
          icon: Icons.receipt_long_rounded,
          title: l10n.emptyRepairsTitle,
          message: l10n.emptyRepairsMessage,
          actionLabel: l10n.addRepair,
          onAction: _addRepair,
        ),
      );
    }

    final repairs = controller.repairs;
    final moreCount = controller.filter.moreFiltersCount;
    return ListView(
      padding: const EdgeInsetsDirectional.all(AppSpace.s4),
      children: [
        RepairTotalsCards(totals: controller.totals),
        const SizedBox(height: AppSpace.s4),
        AppTextField(
          controller: _search,
          label: l10n.repairsSearchLabel,
          onChanged: controller.updateQuery,
          textInputAction: TextInputAction.search,
        ),
        const SizedBox(height: AppSpace.s3),
        CategoryFilterChips(
          filters: controller.categoryFilters,
          totalCount: controller.allCount,
          selected: controller.filter.category,
          onSelected: controller.selectCategory,
        ),
        const SizedBox(height: AppSpace.s3),
        Wrap(
          spacing: AppSpace.s2,
          runSpacing: AppSpace.s2,
          children: [
            AppPillButton(
              icon: Icons.tune_rounded,
              label: moreCount == 0
                  ? l10n.repairsMoreFilters
                  : l10n.repairsMoreFiltersCount(
                      formatNumber(
                        moreCount,
                        context.read<LanguageController>().languageCode,
                      ),
                    ),
              onPressed: _openMoreFilters,
            ),
            if (!controller.filter.isEmpty)
              AppPillButton(
                icon: Icons.filter_alt_off_rounded,
                label: l10n.repairsClearFilters,
                onPressed: _clearFilters,
              ),
            AppPillButton(
              icon: Icons.add_rounded,
              label: l10n.addRepair,
              onPressed: _addRepair,
            ),
          ],
        ),
        const SizedBox(height: AppSpace.s4),
        if (repairs.isNotEmpty) ...[
          SpendingInsightsSection(
            insights: controller.insights,
            customNameOf: controller.customNameOf,
            shopNameOf: (shopId) => controller.shopNames[shopId],
          ),
          const SizedBox(height: AppSpace.s4),
        ],
        if (repairs.isEmpty)
          EmptyState(
            icon: Icons.search_off_rounded,
            title: l10n.repairsNoMatchTitle,
            message: l10n.repairsNoMatchMessage,
            actionLabel: l10n.repairsClearFilters,
            onAction: _clearFilters,
          )
        else
          AppListGroup(
            children: [
              for (final repair in repairs)
                _RepairRow(
                  repair: repair,
                  shopName: controller.shopNameOf(repair),
                  onTap: () => _editRepair(repair),
                ),
            ],
          ),
      ],
    );
  }

  Widget _centered(Widget child) =>
      Center(child: SingleChildScrollView(child: child));
}

/// One repair: category icon, title, date · km (and shop), cost at the end.
/// Tapping opens the repair form to edit or delete it.
class _RepairRow extends StatelessWidget {
  const _RepairRow({
    required this.repair,
    required this.shopName,
    required this.onTap,
  });

  final Repair repair;
  final String? shopName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final language = context.watch<LanguageController>().languageCode;
    final dateKm = l10n.repairDateKm(
      formatDate(repair.date, language),
      formatNumber(repair.odometer, language),
    );
    final shopName = this.shopName;
    return AppListRow(
      leading: CategoryIcon(repair.category),
      title: repair.title,
      subtitle: shopName == null ? dateKm : '$dateKm · $shopName',
      trailing: Text(
        formatEgp(repair.costEgp, language),
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(color: context.colors.ink),
      ),
      onTap: onTap,
    );
  }
}
