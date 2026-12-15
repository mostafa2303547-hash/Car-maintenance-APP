import 'package:material_ui/material_ui.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';

/// The Shops tab inside Services. Placeholder (task 1.4); the list comes
/// with task 5.4. Add shop opens the shop form (task 5.1).
class ShopsListView extends StatelessWidget {
  const ShopsListView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: SingleChildScrollView(
        child: EmptyState(
          icon: Icons.store_rounded,
          title: l10n.emptyShopsTitle,
          message: l10n.emptyShopsMessage,
          actionLabel: l10n.addShop,
          onAction: () => Navigator.pushNamed(context, AppRoutes.shopForm),
        ),
      ),
    );
  }
}
