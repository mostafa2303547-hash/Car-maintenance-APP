import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/signed_in_uid.dart';
import '../../../core/data/repositories.dart';
import '../../../core/models/shop.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/shops_controller.dart';
import '../widgets/shop_messages.dart';

/// The Shops tab inside Services (task 5.4). Creates [ShopsController];
/// [ShopsScreen] draws it. Kept alive while the Repairs tab is shown.
class ShopsListView extends StatefulWidget {
  const ShopsListView({super.key});

  @override
  State<ShopsListView> createState() => _ShopsListViewState();
}

class _ShopsListViewState extends State<ShopsListView>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ChangeNotifierProvider(
      create: (context) => ShopsController(
        context.read<Repositories>().shop(context.signedInUid),
      ),
      child: const ShopsScreen(),
    );
  }
}

/// The Shops tab's UI: Add shop, then one card per shop. Tapping a card
/// opens the shop form to edit or delete it. Reads [ShopsController].
class ShopsScreen extends StatelessWidget {
  const ShopsScreen({super.key});

  void _addShop(BuildContext context) =>
      Navigator.pushNamed(context, AppRoutes.shopForm);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<ShopsController>();

    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }
    if (controller.hasError || controller.shops.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: controller.hasError
              ? EmptyState(
                  icon: Icons.error_outline_rounded,
                  title: l10n.shopsLoadErrorTitle,
                  message: l10n.repairsLoadErrorMessage,
                )
              : EmptyState(
                  icon: Icons.store_rounded,
                  title: l10n.emptyShopsTitle,
                  message: l10n.emptyShopsMessage,
                  actionLabel: l10n.addShop,
                  onAction: () => _addShop(context),
                ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsetsDirectional.all(AppSpace.s4),
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppPillButton(
            icon: Icons.add_rounded,
            label: l10n.addShop,
            onPressed: () => _addShop(context),
          ),
        ),
        const SizedBox(height: AppSpace.s4),
        for (final shop in controller.shops) ...[
          _ShopCard(shop: shop),
          const SizedBox(height: AppSpace.s3),
        ],
      ],
    );
  }
}

/// One shop: its name, what it works on, and a Maps button when it has a
/// link. Tapping the card opens the shop form.
class _ShopCard extends StatelessWidget {
  const _ShopCard({required this.shop});

  final Shop shop;

  Future<void> _openMaps(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final opened = await context.read<ShopsController>().openMaps(shop);
    if (!opened && context.mounted) showAppToast(context, l10n.shopMapsFailed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final c = context.colors;
    final worksOn = [
      for (final entry in shop.worksOn) l10n.shopWorksOnName(entry),
    ];
    return Card(
      margin: EdgeInsetsDirectional.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.pushNamed(context, AppRoutes.shopForm, arguments: shop),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpace.s4),
          child: Row(
            children: [
              Container(
                width: AppSize.iconTile,
                height: AppSize.iconTile,
                decoration: BoxDecoration(
                  color: c.brandSoft,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(
                  Icons.store_rounded,
                  size: AppSize.icon,
                  color: c.brandText,
                ),
              ),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(shop.name, style: textTheme.titleMedium),
                    Text(
                      worksOn.isEmpty
                          ? l10n.shopWorksOnNothing
                          : worksOn.join(l10n.shopWorksOnSeparator),
                      style: textTheme.bodyMedium?.copyWith(color: c.inkMuted),
                    ),
                  ],
                ),
              ),
              if (ShopsController.hasMapsLink(shop)) ...[
                const SizedBox(width: AppSpace.s2),
                AppPillButton(
                  icon: Icons.map_rounded,
                  label: l10n.shopOpenMaps,
                  onPressed: () => _openMaps(context),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
