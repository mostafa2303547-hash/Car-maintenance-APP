import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/categories_controller.dart';
import 'category_name.dart';
import 'reminder_text.dart';

/// One category in the grid: icon, name, the worst part's status chip and
/// reminder text. An empty category shows the grey chip and an Add part
/// button instead of the text. A custom category also has a menu with
/// Rename and Delete.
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

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpace.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CategoryIcon(tile.key),
                  const Spacer(),
                  if (onRename != null || onDelete != null)
                    _CategoryMenu(onRename: onRename, onDelete: onDelete),
                ],
              ),
              const SizedBox(height: AppSpace.s3),
              Text(
                categoryDisplayName(l10n, tile.key, tile.customName),
                style: textTheme.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpace.s2),
              // StatusChip cannot wrap; on a narrow card or with a large font
              // it shrinks instead of overflowing.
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
              ] else ...[
                const SizedBox(height: AppSpace.s1),
                TextButton.icon(
                  onPressed: onAddPart,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.addPart),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

enum _CategoryAction { rename, delete }

/// The ⋮ menu of a custom category card.
class _CategoryMenu extends StatelessWidget {
  const _CategoryMenu({this.onRename, this.onDelete});

  final VoidCallback? onRename;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopupMenuButton<_CategoryAction>(
      tooltip: l10n.categoryMenuTooltip,
      icon: const Icon(Icons.more_vert_rounded),
      onSelected: (action) => switch (action) {
        _CategoryAction.rename => onRename?.call(),
        _CategoryAction.delete => onDelete?.call(),
      },
      itemBuilder: (_) => [
        if (onRename != null)
          PopupMenuItem(
            value: _CategoryAction.rename,
            child: Text(l10n.renameCategory),
          ),
        if (onDelete != null)
          PopupMenuItem(
            value: _CategoryAction.delete,
            child: Text(l10n.deletePartConfirm),
          ),
      ],
    );
  }
}
