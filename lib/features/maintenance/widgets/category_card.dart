import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/categories_controller.dart';
import 'category_name.dart';
import 'maintenance_card.dart';
import 'reminder_text.dart';

/// One category in the grid: icon, name, the worst part's status chip and
/// reminder text (an empty category: the grey chip, no text), then an Add
/// part button on every card. A custom category also has a menu with
/// Rename and Delete (a sheet on iOS, a menu on Android).
class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.tile,
    required this.onAddPart,
    this.onTap,
    this.onRename,
    this.onDelete,
  });

  final CategoryTile tile;
  final VoidCallback onAddPart;

  /// Tapping the card; null makes it not tappable.
  final VoidCallback? onTap;

  /// Custom categories only: with these set, the card shows a menu with
  /// Rename and Delete.
  final VoidCallback? onRename;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final languageCode = context.watch<LanguageController>().languageCode;
    final reminder = tile.worstReminder;
    final name = categoryDisplayName(l10n, tile.key, tile.customName);
    return MaintenanceCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(child: CategoryIcon(tile.key)),
              const Spacer(),
              if (onRename != null || onDelete != null)
                _CategoryMenu(
                  categoryName: name,
                  onRename: onRename,
                  onDelete: onDelete,
                ),
            ],
          ),
          const SizedBox(height: AppSpace.s3),
          Text(
            name,
            style: textTheme.titleMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpace.s2),
          // StatusChip cannot wrap; on a narrow card or with a large font it
          // shrinks instead of overflowing.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: StatusChip(status: tile.status),
          ),
          if (reminder != null) ...[
            const SizedBox(height: AppSpace.s2),
            Text(
              reminderText(l10n, reminder, languageCode),
              style: textTheme.bodySmall?.copyWith(
                color: context.colors.inkMuted,
              ),
            ),
          ],
          // Always offered, so a second part is added the same way as the
          // first; at the foot of the card, level across the row.
          const Spacer(),
          const SizedBox(height: AppSpace.s1),
          TextButton.icon(
            onPressed: onAddPart,
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.addPart),
          ),
        ],
      ),
    );
  }
}

enum _CategoryAction { rename, delete }

/// The options of a custom category card: a glass sheet on iOS, a popup
/// menu on Android.
class _CategoryMenu extends StatelessWidget {
  const _CategoryMenu({
    required this.categoryName,
    this.onRename,
    this.onDelete,
  });

  final String categoryName;
  final VoidCallback? onRename;
  final VoidCallback? onDelete;

  void _run(_CategoryAction? action) => switch (action) {
    _CategoryAction.rename => onRename?.call(),
    _CategoryAction.delete => onDelete?.call(),
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final options = [
      if (onRename != null) (_CategoryAction.rename, l10n.renameCategory),
      if (onDelete != null) (_CategoryAction.delete, l10n.deletePartConfirm),
    ];
    if (context.isCupertino) {
      return AppIconButton(
        icon: Icons.more_horiz_rounded,
        tooltip: l10n.categoryMenuTooltip,
        onPressed: () async {
          final action = await showAppChoiceSheet<_CategoryAction?>(
            context,
            title: categoryName,
            options: options,
            selected: null,
          );
          _run(action);
        },
      );
    }
    return PopupMenuButton<_CategoryAction>(
      tooltip: l10n.categoryMenuTooltip,
      icon: const Icon(Icons.more_vert_rounded),
      onSelected: _run,
      itemBuilder: (_) => [
        for (final (action, label) in options)
          PopupMenuItem(value: action, child: Text(label)),
      ],
    );
  }
}
