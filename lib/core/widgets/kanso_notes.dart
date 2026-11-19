import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../icons/kanso_icon.dart';
import '../icons/kanso_icon_data.dart';

/// The kinds of note (DESIGN_SYSTEM.md §8 InfoNote / WarningNote).
enum NoteKind { info, warning }

/// A rounded note that explains something before the user confirms:
/// sage for information, copper for warnings.
class KansoNote extends StatelessWidget {
  const KansoNote({super.key, required this.text, this.kind = NoteKind.info});

  final String text;
  final NoteKind kind;

  static const double _iconSize = 22;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    final warning = kind == NoteKind.warning;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: KansoSpacing.l,
        vertical: KansoSpacing.ml,
      ),
      decoration: BoxDecoration(
        color: warning ? c.warningBg : c.infoNoteBg,
        borderRadius: BorderRadius.circular(KansoRadii.field),
        border: Border.all(color: warning ? c.warningBorder : c.infoNoteBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KansoIcon(
            warning ? KansoIcons.warning : KansoIcons.info,
            size: _iconSize,
            color: warning ? c.warning : c.iconNeutralFg,
          ),
          const SizedBox(width: KansoSpacing.m),
          Expanded(
            child: Text(
              text,
              style: KansoTypography.note.copyWith(
                color: warning ? c.warning : c.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small muted line with an info icon (TransferOther loan hint).
class HintLine extends StatelessWidget {
  const HintLine({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KansoIcon(
          KansoIcons.info,
          size: KansoSizes.iconTiny,
          color: c.textSecondary,
        ),
        const SizedBox(width: KansoSpacing.s),
        Expanded(
          child: Text(
            text,
            style: KansoTypography.hint.copyWith(color: c.textSecondary),
          ),
        ),
      ],
    );
  }
}

/// Badge variants (DESIGN_SYSTEM.md §8 Badge).
enum BadgeKind {
  /// Copper on copper tint: "Near limit", "Wallet".
  accent,

  /// Copper on a green tint: "Recurring".
  neutralAccent,

  /// Green on a green tint: receipt "Sure" [DESIGN: TransactionDetail].
  positive,
}

/// A tiny pill label next to a title.
class KansoBadge extends StatelessWidget {
  const KansoBadge({
    super.key,
    required this.text,
    this.kind = BadgeKind.accent,
  });

  final String text;
  final BadgeKind kind;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: KansoSpacing.sm,
        vertical: 1,
      ),
      decoration: BoxDecoration(
        color: switch (kind) {
          BadgeKind.accent => c.warningBg,
          BadgeKind.neutralAccent => c.progressTrackSoft,
          BadgeKind.positive => c.positiveBg,
        },
        borderRadius: BorderRadius.circular(KansoRadii.badge),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: KansoTypography.badge.copyWith(
          color: kind == BadgeKind.positive ? c.positive : c.accent,
        ),
      ),
    );
  }
}
