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
  /// Most of the title line a badge may take.
  static const double _badgeShare = .6;

  const ListRow({
    super.key,
    required this.title,
    this.leading,
    this.subtitle,
    this.subtitleWidget,
    this.titleBadge,
    this.titleTrailing,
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

  /// Value at the end of the *title line*, with the subtitle (e.g. a
  /// progress bar) running full width underneath — "Budget by category".
  final Widget? titleTrailing;

  /// Right-hand content, usually a [RowValue].
  final Widget? trailing;
  final bool chevron;

  /// Draws the line **above** this row. False for the first row in a card
  /// (in a loop: `showDivider: i > 0`).
  final bool showDivider;
  final VoidCallback? onTap;

  /// The right-hand value may use at most this share of the row; longer
  /// values shrink to fit, so titles always keep room (no overflow at
  /// large text sizes).
  static const double _maxTrailingShare = .45;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    final row = Container(
      decoration: BoxDecoration(
        border: showDivider ? Border(top: BorderSide(color: c.divider)) : null,
      ),
      padding: const EdgeInsets.symmetric(vertical: KansoSpacing.ml),
      child: LayoutBuilder(
        builder: (context, box) => Row(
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
                      // Title and badge share the left part; the title gets
                      // more room and is shortened ("…") first.
                      // The badge keeps its full text when it fits (up to
                      // 60 % of the room); the title is shortened first
                      // ("Limite yakın" was cut in Turkish, M10).
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, room) => Row(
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
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: room.maxWidth * _badgeShare,
                                  ),
                                  child: titleBadge,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      // The value sits at the right edge, as on the boards.
                      if (titleTrailing != null) ...[
                        const SizedBox(width: KansoSpacing.sm),
                        _fitted(titleTrailing!, box.maxWidth),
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
                      style: KansoTypography.sub.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: KansoSpacing.m),
              _fitted(trailing!, box.maxWidth),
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
      ),
    );
    if (onTap == null) return row;
    return Pressable(onTap: onTap, isButton: false, child: row);
  }

  Widget _fitted(Widget child, double rowWidth) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: rowWidth * _maxTrailingShare),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: child,
    ),
  );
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
