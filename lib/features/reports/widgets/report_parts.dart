import 'package:flutter/widgets.dart';

import '../../../app/theme/kanso_palette.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../app/theme/kanso_theme.dart';
import '../../../app/theme/kanso_typography.dart';
import '../../../core/icons/kanso_icon.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/progress_bar.dart';

/// A Reports card [DESIGN: Reports]: Fraunces title, muted text on the
/// right ("Last 6 months", "₺28.000"), then the content.
class ReportCard extends StatelessWidget {
  const ReportCard({
    super.key,
    required this.title,
    required this.children,
    this.trailing,
    this.onTrailing,
  });

  final String title;
  final String? trailing;

  /// Makes [trailing] tappable ("₺21.200 · see all ›").
  final VoidCallback? onTrailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    final side = trailing == null
        ? null
        : Text(
            trailing!,
            textAlign: TextAlign.right,
            style: KansoTypography.sub.copyWith(color: c.textSecondary),
          );
    return GlassCard(
      radius: KansoRadii.cardLarge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: KansoTypography.titleCard.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ),
              if (side != null) ...[
                const SizedBox(width: KansoSpacing.m),
                // Large text or huge amounts: the side text wraps instead
                // of pushing the card out (M10 edge cases).
                Flexible(
                  child: onTrailing == null
                      ? side
                      : Pressable(
                          onTap: onTrailing,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: KansoSpacing.sm,
                            ),
                            child: side,
                          ),
                        ),
                ),
              ],
            ],
          ),
          const SizedBox(height: KansoSpacing.ml),
          ...children,
        ],
      ),
    );
  }
}

/// "● Income  ₺28.000" tile (one of three on Reports).
class ReportTile extends StatelessWidget {
  const ReportTile({
    super.key,
    required this.label,
    required this.amount,
    required this.dot,
  });

  final String label;
  final String amount;
  final Color dot;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return Semantics(
      container: true,
      label: '$label $amount',
      excludeSemantics: true,
      child: GlassCard(
        radius: KansoRadii.fieldLarge,
        padding: const EdgeInsets.symmetric(
          horizontal: KansoSpacing.l,
          vertical: KansoSpacing.ml,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                LegendDot(color: dot, size: KansoChartSizes.tileDot),
                const SizedBox(width: KansoSpacing.s),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KansoTypography.tileLabel.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: KansoSpacing.xs),
            // Long amounts (₺1.250.000) shrink instead of wrapping.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                amount,
                maxLines: 1,
                style: KansoTypography.amountTile.copyWith(
                  color: c.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small round colour dot of legends and tiles.
class LegendDot extends StatelessWidget {
  const LegendDot({
    super.key,
    required this.color,
    this.size = KansoChartSizes.legendDot,
  });

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}

/// "● Income   ● Used (spent, saved, bills)" legend row. A [dashed] entry
/// shows "- - -" before its label (the limit line).
class ChartLegend extends StatelessWidget {
  const ChartLegend({super.key, required this.entries});

  final List<({String label, Color color, bool dashed})> entries;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return Wrap(
      spacing: KansoSpacing.xxl,
      runSpacing: KansoSpacing.xs,
      children: [
        for (final e in entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (e.dashed) ...[
                // "- - -": the limit line's dashes.
                for (var i = 0; i < 3; i++)
                  Padding(
                    padding: const EdgeInsets.only(
                      right: KansoChartSizes.limitDashGap,
                    ),
                    child: SizedBox(
                      width: KansoChartSizes.limitDash,
                      height: KansoChartSizes.limitStroke,
                      child: ColoredBox(color: e.color),
                    ),
                  ),
                const SizedBox(width: KansoSpacing.xs),
              ] else ...[
                LegendDot(color: e.color),
                const SizedBox(width: KansoSpacing.sm),
              ],
              Flexible(
                child: Text(
                  e.label,
                  style: KansoTypography.tileLabel.copyWith(
                    color: e.dashed ? e.color : c.textSecondary,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// A "Where it went" / "Where income came from" row: filled icon circle,
/// name, amount, and a bar under them relative to the largest row.
class ReportBarRow extends StatelessWidget {
  const ReportBarRow({
    super.key,
    required this.icon,
    required this.color,
    required this.name,
    required this.amount,
    required this.share,
    this.onTap,
  });

  final KansoIconData icon;
  final PaletteColor color;
  final String name;
  final String amount;

  /// 0–1 of the largest row.
  final double share;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    final k = context.kanso;
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: KansoSpacing.s),
      child: Row(
        children: [
          CategoryIcon(
            icon: icon,
            color: color,
            style: CategoryIconStyle.filled,
            size: KansoChartSizes.reportRowIcon,
          ),
          const SizedBox(width: KansoSpacing.l),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KansoTypography.body.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: KansoSpacing.sm),
                    Text(
                      amount,
                      style: KansoTypography.body.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: KansoSpacing.s),
                KansoProgressBar(value: share, color: color.on(k.brightness)),
              ],
            ),
          ),
        ],
      ),
    );
    if (onTap == null) {
      return Semantics(
        container: true,
        label: '$name $amount',
        excludeSemantics: true,
        child: row,
      );
    }
    return Pressable(onTap: onTap, semanticLabel: '$name $amount', child: row);
  }
}
