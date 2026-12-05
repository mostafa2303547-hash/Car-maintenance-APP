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
  });

  final List<CategoryTile> tiles;
  final ValueChanged<CategoryTile> onAddPart;

  /// Tapping a category that has parts.
  final ValueChanged<CategoryTile> onOpen;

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
    return CategoryCard(
      tile: tile,
      onAddPart: () => onAddPart(tile),
      onTap: tile.partCount > 0 ? () => onOpen(tile) : null,
    );
  }
}
