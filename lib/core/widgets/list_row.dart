import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../icons/kanso_icon.dart';
import '../icons/kanso_icon_data.dart';
import 'pressable.dart';

/// A row inside a card: icon circle · title and subtitle · value on the
/// right · optional chevron (DESIGN_SYSTEM.md §8 ListRow).
///
/// Rows in one card are separated by a 1 px line; pass [showDivider] false
/// for the first row.
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.leading,
    this.subtitle,
    this.subtitleWidget,
    this.titleBadge,
    this.trailing,
    this.chevron = false,
    this.showDivider = true,
    this.onTap,
  });

  final String title;
  final Widget? leading;
  final String? subtitle;

  /// Use instead of [subtitle] when the subtitle has a badge (wallet name).
  final Widget? subtitleWidget;

  /// Small badge right after the title ("Near limit", "Recurring").
  final Widget? titleBadge;

  /// Right-hand content, usually a [RowValue].
  final Widget? trailing;
  final bool chevron;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    final row = Container(
      decoration: BoxDecoration(
        border: showDivider ? Border(top: BorderSide(color: c.divider)) : null,
      ),
      padding: const EdgeInsets.symmetric(vertical: KansoSpacing.ml),
      child: Row(
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: KansoSpacing.l),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KansoTypography.body.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                    if (titleBadge != null) ...[
                      const SizedBox(width: KansoSpacing.sm),
                      titleBadge!,
                    ],
                  ],
                ),
                if (subtitleWidget != null)
                  subtitleWidget!
                else if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: KansoTypography.sub.copyWith(color: c.textSecondary),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: KansoSpacing.m),
            trailing!,
          ],
          if (chevron) ...[
            const SizedBox(width: KansoSpacing.s),
            KansoIcon(
              KansoIcons.chevronRight,
              color: c.textSecondary,
              size: KansoSizes.iconSmall,
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return row;
    return Pressable(onTap: onTap, isButton: false, child: row);
  }
}

/// How an amount on the right of a row is coloured (DESIGN_SYSTEM.md §4).
enum RowValueTone { normal, muted, positive, accent, danger }

/// The value on the right of a [ListRow], with an optional small line
/// under it ("in 2 days", "Paid").
class RowValue extends StatelessWidget {
  const RowValue(
    this.text, {
    super.key,
    this.tone = RowValueTone.normal,
    this.sub,
    this.subTone = RowValueTone.muted,
  });

  final String text;
  final RowValueTone tone;
  final String? sub;
  final RowValueTone subTone;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    Color colourFor(RowValueTone t) => switch (t) {
      RowValueTone.normal => c.textPrimary,
      RowValueTone.muted => c.textSecondary,
      RowValueTone.positive => c.positive,
      RowValueTone.accent => c.accent,
      RowValueTone.danger => c.danger,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          text,
          maxLines: 1,
          style: KansoTypography.body.copyWith(color: colourFor(tone)),
        ),
        if (sub != null)
          Text(
            sub!,
            maxLines: 1,
            style: KansoTypography.sub.copyWith(
              color: colourFor(subTone),
              fontWeight: subTone == RowValueTone.muted
                  ? null
                  : FontWeight.w600,
            ),
          ),
      ],
    );
  }
}
