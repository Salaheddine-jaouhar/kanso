import 'package:flutter/widgets.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/kanso_colors.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../app/theme/kanso_theme.dart';
import '../../../app/theme/kanso_typography.dart';
import '../../../domain/models/transaction.dart';

/// "● Sure" / "● Please check" / "● Needs you" (DESIGN_SYSTEM §8
/// ConfidenceChip, colours from the Receipt board).
class ConfidenceChip extends StatelessWidget {
  const ConfidenceChip({super.key, required this.confidence});

  final ItemConfidence confidence;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = KansoScanColors.of(context.kanso.brightness);
    final (String text, Color bg, Color fg, Color dot) = switch (confidence) {
      ItemConfidence.sure => (
        l10n.confidenceSure,
        s.sureBg,
        s.sureText,
        KansoScanPaper.sureDot,
      ),
      ItemConfidence.check => (
        l10n.confidenceCheck,
        s.checkBg,
        s.checkText,
        KansoScanPaper.checkDot,
      ),
      ItemConfidence.needsYou => (
        l10n.confidenceNeedsYou,
        s.needsBg,
        s.needsText,
        KansoScanPaper.needsDot,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: KansoSpacing.m,
        vertical: KansoSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(KansoRadii.badge),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: KansoScanSizes.confidenceDot,
            height: KansoScanSizes.confidenceDot,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: KansoSpacing.s),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: KansoTypography.confidence.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}
