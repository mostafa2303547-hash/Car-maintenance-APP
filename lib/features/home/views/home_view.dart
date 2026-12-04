import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';

/// Placeholder (task 1.4). The real Home (odometer card, next reminders)
/// replaces it.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navHome)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: EmptyState(
              icon: Icons.directions_car_rounded,
              title: l10n.emptyCarTitle,
              message: l10n.emptyCarMessage,
            ),
          ),
        ),
      ),
    );
  }
}
