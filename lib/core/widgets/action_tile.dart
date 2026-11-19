import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../icons/kanso_icon.dart';
import 'glass_card.dart';
import 'pressable.dart';

/// One of the three action tiles under a detail hero ("Add money",
/// "Move money out", "Edit wallet") [DESIGN: WalletDetail, GoalDetail]:
/// 68 px, radius 24, icon above a label. [filled] = the forest variant
/// (Goal detail "Add money").
class ActionTile extends StatelessWidget {
  const ActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final KansoIconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool filled;

  static const double height = 68;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    final fg = filled ? c.onPrimary : c.textPrimary;
    final content = SizedBox(
      height: height,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          KansoIcon(icon, color: fg, size: KansoSizes.iconSmall),
          const SizedBox(height: KansoSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: KansoTypography.label.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      child: filled
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: c.primary,
                borderRadius: BorderRadius.circular(KansoRadii.row),
              ),
              child: content,
            )
          : GlassCard(
              radius: KansoRadii.row,
              padding: const EdgeInsets.symmetric(horizontal: KansoSpacing.s),
              child: content,
            ),
    );
  }
}

/// Three [ActionTile]s side by side with the board's gaps.
class ActionTileRow extends StatelessWidget {
  const ActionTileRow({super.key, required this.tiles});

  final List<ActionTile> tiles;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (i, t) in tiles.indexed) ...[
        if (i > 0) const SizedBox(width: KansoSpacing.ml),
        Expanded(child: t),
      ],
    ],
  );
}
