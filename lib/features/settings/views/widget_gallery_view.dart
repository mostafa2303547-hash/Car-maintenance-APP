import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/controllers/theme_controller.dart';
import '../../../core/models/built_in_categories.dart';
import '../../../core/models/part_status.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../l10n/app_localizations.dart';

/// Debug builds only (opened from More): every shared widget, with the
/// appearance and language switches, to check them in dark, light, English
/// and Arabic.
class WidgetGalleryView extends StatelessWidget {
  const WidgetGalleryView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final themeMode = context.watch<ThemeController>().mode;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.galleryTitle),
        actions: [
          TextButton.icon(
            onPressed: () => context.read<LanguageController>().toggle(),
            icon: const Icon(Icons.translate_rounded),
            label: Text(l10n.otherLanguageName),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.all(AppSpace.s4),
          children: [
            SectionCard(
              title: l10n.appearanceTitle,
              child: SegmentedButton<AppThemeMode>(
                segments: [
                  ButtonSegment(
                    value: AppThemeMode.dark,
                    icon: const Icon(Icons.dark_mode_rounded),
                    label: Text(l10n.themeDark),
                  ),
                  ButtonSegment(
                    value: AppThemeMode.light,
                    icon: const Icon(Icons.light_mode_rounded),
                    label: Text(l10n.themeLight),
                  ),
                  ButtonSegment(
                    value: AppThemeMode.system,
                    icon: const Icon(Icons.brightness_auto_rounded),
                    label: Text(l10n.themeSystem),
                  ),
                ],
                selected: {themeMode},
                showSelectedIcon: false,
                onSelectionChanged: (selection) =>
                    context.read<ThemeController>().setMode(selection.first),
              ),
            ),
            const SizedBox(height: AppSpace.s3),
            SectionCard(
              title: l10n.galleryStatusChips,
              child: const Wrap(
                spacing: AppSpace.s2,
                runSpacing: AppSpace.s2,
                children: [
                  StatusChip(status: PartStatus.notYetDue),
                  StatusChip(status: PartStatus.approaching),
                  StatusChip(status: PartStatus.due),
                  StatusChip(status: PartStatus.noParts),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.s3),
            SectionCard(
              title: l10n.galleryCategoryIcons,
              action: TextButton(onPressed: () {}, child: Text(l10n.seeAll)),
              child: Column(
                children: [
                  for (final key in [
                    ...BuiltInCategories.all,
                    BuiltInCategories.other,
                  ]) ...[
                    if (key != BuiltInCategories.all.first) const Divider(),
                    ListTile(
                      contentPadding: EdgeInsetsDirectional.zero,
                      leading: CategoryIcon(key),
                      title: Text(builtInCategoryName(l10n, key)!),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpace.s3),
            SectionCard(
              title: l10n.galleryEmptyState,
              child: EmptyState(
                icon: Icons.oil_barrel_rounded,
                title: l10n.emptyPartsTitle,
                message: l10n.emptyPartsMessage,
                actionLabel: l10n.addPart,
                onAction: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}
