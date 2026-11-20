import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../icons/kanso_icon.dart';
import '../icons/kanso_icon_data.dart';
import 'round_icon_button.dart';

/// ‹ November 2026 › (DESIGN_SYSTEM.md §8 MonthSwitcher).
///
/// Pass `null` for [onNext] on the current period: the button fades out as
/// disabled (INTERACTIONS.md §5). An optional [trailing] widget sits on the
/// right ("14 transactions" on Activity).
class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({
    super.key,
    required this.label,
    required this.onPrevious,
    required this.onNext,
    required this.previousLabel,
    required this.nextLabel,
    this.trailing,
    this.centered = false,
  });

  final String label;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  /// TalkBack labels: "Previous month", "Next month" (localised).
  final String previousLabel;
  final String nextLabel;
  final Widget? trailing;

  /// Reports / Category report centre the label between the buttons.
  final bool centered;

  static const double _iconSize = 18;
  static const double _disabledOpacity = .35;

  /// The count on the right may take at most this part of the row.
  static const double _trailingShare = .4;

  @override
  Widget build(BuildContext context) {
    Widget button(KansoIconData icon, String semantics, VoidCallback? onTap) =>
        Opacity(
          opacity: onTap == null ? _disabledOpacity : 1,
          child: RoundIconButton(
            icon: icon,
            semanticLabel: semantics,
            onTap: onTap,
            size: KansoSizes.monthButton,
            iconSize: _iconSize,
          ),
        );

    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: centered ? TextAlign.center : TextAlign.start,
      style: KansoTypography.monthLabel.copyWith(
        color: context.kanso.colors.textPrimary,
      ),
    );

    if (centered) {
      return Row(
        children: [
          button(KansoIcons.back, previousLabel, onPrevious),
          Expanded(child: text),
          button(KansoIcons.chevronRight, nextLabel, onNext),
        ],
      );
    }
    // ‹ November 2026 ›   …   14 transactions. The month gets all the room
    // the count leaves, and shrinks a little rather than being cut
    // ("Novemb…" on the phone, M10).
    return LayoutBuilder(
      builder: (context, box) => Row(
        children: [
          Expanded(
            child: Row(
              children: [
                button(KansoIcons.back, previousLabel, onPrevious),
                const SizedBox(width: KansoSpacing.m),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: text,
                  ),
                ),
                const SizedBox(width: KansoSpacing.m),
                button(KansoIcons.chevronRight, nextLabel, onNext),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: KansoSpacing.m),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: box.maxWidth * _trailingShare,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: trailing,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
