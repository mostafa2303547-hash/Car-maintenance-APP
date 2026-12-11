import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../repairs/views/repairs_list_view.dart';
import '../../shops/views/shops_list_view.dart';

/// The Services tab: Repairs and Shops, nothing else.
class ServicesView extends StatelessWidget {
  const ServicesView({super.key});

  static const _barHeight = 48.0;
  static const _barPadding = 4.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.navServices),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(_barHeight + AppSpace.s2),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppSpace.s4,
                end: AppSpace.s4,
                bottom: AppSpace.s2,
              ),
              child: Container(
                height: _barHeight,
                padding: const EdgeInsetsDirectional.all(_barPadding),
                decoration: BoxDecoration(
                  color: context.colors.surfaceHigh,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: TabBar(
                  tabs: [
                    _ServicesTab(
                      icon: Icons.receipt_long_rounded,
                      label: l10n.tabRepairs,
                    ),
                    _ServicesTab(
                      icon: Icons.store_rounded,
                      label: l10n.tabShops,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: const SafeArea(
          child: TabBarView(children: [RepairsListView(), ShopsListView()]),
        ),
      ),
    );
  }
}

/// Icon and label side by side; colours come from the theme's TabBarTheme.
class _ServicesTab extends StatelessWidget {
  const _ServicesTab({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Tab(
      height: ServicesView._barHeight - 2 * ServicesView._barPadding,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSize.iconSmall),
          const SizedBox(width: AppSpace.s2),
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}
