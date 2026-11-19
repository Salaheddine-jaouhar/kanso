import 'package:flutter/widgets.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../app/theme/kanso_theme.dart';
import '../../../app/theme/kanso_typography.dart';
import '../../../core/icons/kanso_icon.dart';
import '../../../core/icons/kanso_icon_data.dart';
import '../../../core/money/money_format.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/pressable.dart';
import '../../../domain/receipts/receipt_draft.dart';

/// "Totals match" (Receipt board) or "Totals don't match" with Missing /
/// Extra and the two choices (ReceiptMismatch board, DEC-F).
class TotalsCard extends StatelessWidget {
  const TotalsCard({
    super.key,
    required this.draft,
    required this.onAddMissing,
    required this.onUseItemsTotal,
  });

  final ReceiptDraft draft;
  final VoidCallback onAddMissing;
  final VoidCallback onUseItemsTotal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final diff = draft.difference;

    if (diff == null || diff.isZero) {
      // No printed total read: only the items total, without claiming a
      // match [DERIVED — decision asked in the M8 report].
      final unread = diff == null;
      return GlassCard(
        child: Row(
          children: [
            if (unread)
              const CategoryIcon(
                icon: KansoIcons.receipt,
                style: CategoryIconStyle.neutral,
                size: KansoScanSizes.totalsIcon,
              )
            else
              Container(
                width: KansoScanSizes.totalsIcon,
                height: KansoScanSizes.totalsIcon,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.positiveBg,
                ),
                child: KansoIcon(
                  KansoIcons.check,
                  size: KansoSizes.iconSmall,
                  color: c.positive,
                ),
              ),
            const SizedBox(width: KansoSpacing.l),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    unread ? l10n.fieldTotalAmount : l10n.totalsMatch,
                    style: KansoTypography.accountName.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                  if (!unread)
                    Text(
                      l10n.totalsMatchSub,
                      style: KansoTypography.helper.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: KansoSpacing.sm),
            Text(
              MoneyFormat.full(draft.itemsTotal),
              style: KansoTypography.amountCard.copyWith(color: c.textPrimary),
            ),
          ],
        ),
      );
    }

    final missing = diff.isPositive;
    Widget pill(String label, VoidCallback onTap, {required bool primary}) =>
        Expanded(
          child: Pressable(
            onTap: onTap,
            semanticLabel: label,
            child: Container(
              padding: const EdgeInsets.symmetric(
                vertical: KansoSpacing.m,
                horizontal: KansoSpacing.s,
              ),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: primary ? c.primary : c.glassFill,
                borderRadius: BorderRadius.circular(
                  KansoScanSizes.pillButtonRadius,
                ),
                border: primary ? null : Border.all(color: c.glassBorder),
              ),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: KansoTypography.label.copyWith(
                  color: primary ? c.onPrimary : c.textPrimary,
                ),
              ),
            ),
          ),
        );

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: KansoSpacing.xl,
        vertical: KansoSpacing.l,
      ),
      decoration: BoxDecoration(
        color: c.warningBg,
        borderRadius: BorderRadius.circular(KansoScanSizes.totalsRadius),
        border: Border.all(color: c.warningBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: KansoScanSizes.totalsIcon,
                height: KansoScanSizes.totalsIcon,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.warningBg,
                  border: Border.all(color: c.warningBorder),
                ),
                child: KansoIcon(
                  KansoIcons.warning,
                  size: KansoSizes.iconSmall,
                  color: c.warning,
                ),
              ),
              const SizedBox(width: KansoSpacing.ml),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.totalsMismatch,
                      style: KansoTypography.body.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                    Text(
                      l10n.totalsMismatchSub(
                        MoneyFormat.full(draft.itemsTotal),
                        MoneyFormat.full(draft.printedTotal!),
                      ),
                      style: KansoTypography.helper.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: KansoSpacing.ml),
          Container(height: 1, color: c.warningBorder),
          const SizedBox(height: KansoSpacing.ml),
          Row(
            children: [
              Expanded(
                child: Text(
                  missing ? l10n.receiptMissing : l10n.receiptExtra,
                  style: KansoTypography.helper.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ),
              Text(
                MoneyFormat.full(diff.abs()),
                style: KansoTypography.amountMissing.copyWith(color: c.warning),
              ),
            ],
          ),
          const SizedBox(height: KansoSpacing.ml),
          Row(
            children: [
              // "Add missing item" only makes sense when something is
              // missing; with "Extra" only "Use items total" is offered
              // [DERIVED].
              if (missing) ...[
                pill(l10n.buttonAddMissingItem, onAddMissing, primary: true),
                const SizedBox(width: KansoSpacing.sm),
              ],
              pill(l10n.buttonUseItemsTotal, onUseItemsTotal, primary: false),
            ],
          ),
        ],
      ),
    );
  }
}
