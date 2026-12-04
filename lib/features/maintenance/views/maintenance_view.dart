import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';

/// Placeholder (task 1.4). The category grid replaces it.
class MaintenanceView extends StatelessWidget {
  const MaintenanceView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navMaintenance)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: EmptyState(
              icon: Icons.handyman_rounded,
              title: l10n.emptyPartsTitle,
              message: l10n.emptyPartsMessage,
            ),
          ),
        ),
      ),
    );
  }
}
