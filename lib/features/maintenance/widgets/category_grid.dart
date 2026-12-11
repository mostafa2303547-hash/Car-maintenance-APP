import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../controllers/categories_controller.dart';
import 'category_card.dart';

/// The category cards, two per row. Both cards in a row get the height of
/// the taller one, so long names and Arabic text never get cut off.
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    super.key,
    required this.tiles,
    required this.onAddPart,
    required this.onOpen,
    this.onRename,
    this.onDelete,
  });

  final List<CategoryTile> tiles;
  final ValueChanged<CategoryTile> onAddPart;

  /// Tapping a category that has parts.
  final ValueChanged<CategoryTile> onOpen;

  /// Custom categories only; built-in cards never get them.
  final ValueChanged<CategoryTile>? onRename;
  final ValueChanged<CategoryTile>? onDelete;

  static const _columns = 2;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var row = 0; row < tiles.length; row += _columns) ...[
          if (row > 0) const SizedBox(height: AppSpace.s3),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = row; i < row + _columns; i++) ...[
                  if (i > row) const SizedBox(width: AppSpace.s3),
                  Expanded(
                    child: i < tiles.length
                        ? _card(tiles[i])
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _card(CategoryTile tile) {
    final onRename = this.onRename;
    final onDelete = this.onDelete;
    final custom = !tile.isBuiltIn;
    return CategoryCard(
      tile: tile,
      onAddPart: () => onAddPart(tile),
      onTap: tile.partCount > 0 ? () => onOpen(tile) : null,
      onRename: custom && onRename != null ? () => onRename(tile) : null,
      onDelete: custom && onDelete != null ? () => onDelete(tile) : null,
    );
  }
}
