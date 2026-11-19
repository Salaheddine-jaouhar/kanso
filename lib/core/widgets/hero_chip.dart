import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_colors.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_typography.dart';
import 'pressable.dart';

/// One of the three small glass chips on the hero: Spent / Saved /
/// Fixed bills (DESIGN_SYSTEM.md §8 HeroChip).
///
/// Put three in a Row, each wrapped in `Expanded`.
class HeroChip extends StatelessWidget {
  const HeroChip({
    super.key,
    required this.label,
    required this.value,
    this.dotColor,
    this.sub,
    this.onTap,
  });

  final String label;

  /// Already formatted amount, e.g. "₺6.400".
  final String value;

  /// Coloured dot before the label (hidden on the empty dashboard).
  final Color? dotColor;

  /// Optional small line under the value ("₺4.000 paid").
  final String? sub;
  final VoidCallback? onTap;

  static const double _dot = 8;

  @override
  Widget build(BuildContext context) {
    final chip = Container(
      padding: const EdgeInsets.all(KansoSpacing.m),
      decoration: BoxDecoration(
        color: KansoHeroColors.chipBg,
        borderRadius: BorderRadius.circular(KansoRadii.chip),
        border: Border.all(color: KansoHeroColors.chipBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (dotColor != null) ...[
                Container(
                  width: _dot,
                  height: _dot,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dotColor,
                  ),
                ),
                const SizedBox(width: KansoSpacing.s),
              ],
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: KansoTypography.heroChipLabel.copyWith(
                    color: KansoHeroColors.muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: KansoSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              // Empty dashboard (no dot): plain Inter value [DESIGN: EmptyHome].
              style:
                  (dotColor == null
                          ? KansoTypography.amountChipPlain
                          : KansoTypography.amountChip)
                      .copyWith(color: KansoHeroColors.text),
            ),
          ),
          if (sub != null)
            Text(
              sub!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: KansoTypography.heroChipSub.copyWith(
                color: KansoHeroColors.accent,
              ),
            ),
        ],
      ),
    );
    if (onTap == null) return chip;
    return Pressable(onTap: onTap, semanticLabel: '$label $value', child: chip);
  }
}
