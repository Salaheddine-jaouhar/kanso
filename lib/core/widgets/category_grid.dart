import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_palette.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../icons/kanso_icon.dart';
import 'category_icon.dart';
import 'glass_card.dart';
import 'glass_shadow.dart';
import 'pressable.dart';

/// One tile of a [CategoryGrid].
class CategoryGridItem {
  const CategoryGridItem({required this.icon, required this.label, this.color});

  final KansoIconData icon;
  final String label;

  /// Category colour, used when the tile is selected. Null for "More".
  final PaletteColor? color;
}

/// The category picker card on Add Expense / Add Income
/// (SCREEN_SPECIFICATIONS AddExpense "Grid card"): 5 columns, circle 52
/// with the name under it. Unselected circles are neutral; the selected
/// one takes its category colour with the double ring.
///
/// The screen decides which items to show (the board shows 9 categories
/// and "More" — 2 rows).
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<CategoryGridItem> items;

  /// Index into [items], or null when nothing is chosen yet.
  final int? selectedIndex;
  final ValueChanged<int> onSelected;

  static const int columns = 5;
  static const double circle = 52;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var start = 0; start < items.length; start += columns) {
      if (start > 0) rows.add(const SizedBox(height: KansoSpacing.ml));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = start; i < start + columns; i++)
              Expanded(
                // Empty cells keep the columns lined up on a short last row.
                child: i < items.length ? _tile(context, i) : const SizedBox(),
              ),
          ],
        ),
      );
    }
    return GlassCard(
      soft: true,
      padding: const EdgeInsets.fromLTRB(
        KansoSpacing.s,
        KansoSpacing.l,
        KansoSpacing.s,
        KansoSpacing.ml,
      ),
      child: Column(children: rows),
    );
  }

  Widget _tile(BuildContext context, int index) {
    final k = context.kanso;
    final item = items[index];
    final selected = index == selectedIndex;
    return Pressable(
      onTap: () => onSelected(index),
      semanticLabel: item.label,
      child: Column(
        children: [
          GlassShadow(
            shadows: selected ? null : k.shadows.gridItem,
            circle: true,
            child: CategoryIcon(
              icon: item.icon,
              color: item.color,
              style: CategoryIconStyle.neutral,
              size: circle,
              selected: selected,
            ),
          ),
          const SizedBox(height: KansoSpacing.sm),
          Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style:
                (selected
                        ? KansoTypography.gridLabelSelected
                        : KansoTypography.gridLabel)
                    .copyWith(color: k.colors.textPrimary),
          ),
        ],
      ),
    );
  }
}
