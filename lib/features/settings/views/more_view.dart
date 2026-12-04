import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../l10n/app_localizations.dart';

/// Placeholder (task 1.4). The settings task adds language, appearance,
/// notifications, My cars and sign out.
class MoreView extends StatelessWidget {
  const MoreView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navMore)),
      body: SafeArea(
        child: ListView(
          children: [
            if (kDebugMode)
              ListTile(
                leading: const Icon(Icons.widgets_rounded),
                title: Text(l10n.galleryTitle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.widgetGallery),
              ),
          ],
        ),
      ),
    );
  }
}
