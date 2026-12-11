import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';

/// The Repairs tab inside Services. Placeholder (task 1.4).
class RepairsListView extends StatelessWidget {
  const RepairsListView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: SingleChildScrollView(
        child: EmptyState(
          icon: Icons.receipt_long_rounded,
          title: l10n.emptyRepairsTitle,
          message: l10n.emptyRepairsMessage,
        ),
      ),
    );
  }
}
