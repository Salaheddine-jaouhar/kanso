import 'package:flutter/widgets.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/kanso_palette.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../app/theme/kanso_theme.dart';
import '../../../app/theme/kanso_typography.dart';
import '../../../core/icons/kanso_icon.dart';
import '../../../core/icons/kanso_icon_data.dart';
import '../../../core/money/money_format.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/pressable.dart';
import '../../../domain/models/category.dart';
import '../../../domain/models/transaction.dart';
import '../../../domain/receipts/receipt_draft.dart';
import 'confidence_chip.dart';
import '../../../core/icons/icon_library.dart';

/// One line on Review receipt [DESIGN: Receipt]: icon, name, category +
/// confidence chip, price. A line without a category is highlighted and
/// asks "Choose a category ›".
class ReceiptItemRow extends StatelessWidget {
  const ReceiptItemRow({
    super.key,
    required this.item,
    required this.category,
    required this.showDivider,
    required this.onTap,
    required this.onCategory,
  });

  final DraftItem item;

  /// The main category shown for the line; null while it "Needs you".
  final Category? category;
  final bool showDivider;

  /// Opens Edit item (S26).
  final VoidCallback onTap;

  /// Opens Choose category (S25).
  final VoidCallback onCategory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final cat = category;
    final needsYou = cat == null;

    final price = Text(
      MoneyFormat.full(item.amount),
      style: KansoTypography.body.copyWith(color: c.textPrimary),
    );

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          needsYou ? l10n.quotedName(item.name) : item.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: KansoTypography.accountName.copyWith(color: c.textPrimary),
        ),
        const SizedBox(height: KansoSpacing.xxs),
        if (needsYou) ...[
          Pressable(
            onTap: onCategory,
            semanticLabel: l10n.chooseACategory,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    l10n.chooseACategory,
                    style: KansoTypography.link.copyWith(color: c.warning),
                  ),
                ),
                KansoIcon(
                  KansoIcons.chevronRight,
                  size: KansoSizes.iconTiny,
                  color: c.warning,
                ),
              ],
            ),
          ),
          const SizedBox(height: KansoSpacing.xs),
          const ConfidenceChip(confidence: ItemConfidence.needsYou),
        ] else
          Wrap(
            spacing: KansoSpacing.sm,
            runSpacing: KansoSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Pressable(
                onTap: onCategory,
                semanticLabel: cat.name,
                child: Text(
                  cat.name,
                  style: KansoTypography.helper.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ),
              ConfidenceChip(confidence: item.confidence),
            ],
          ),
      ],
    );

    final row = Row(
      children: [
        needsYou
            ? const CategoryIcon(
                icon: KansoIcons.question,
                style: CategoryIconStyle.dashed,
                size: KansoScanSizes.itemIcon,
              )
            : CategoryIcon(
                icon: iconNamed(cat.icon) ?? KansoIcons.otherDots,
                color: KansoPalette.byKey(cat.colorKey),
                size: KansoScanSizes.itemIcon,
              ),
        const SizedBox(width: KansoSpacing.l),
        Expanded(child: details),
        const SizedBox(width: KansoSpacing.sm),
        price,
      ],
    );

    if (needsYou) {
      return Padding(
        padding: const EdgeInsets.only(top: KansoSpacing.sm),
        child: Pressable(
          onTap: onTap,
          isButton: false,
          semanticLabel: item.name,
          child: Container(
            padding: const EdgeInsets.all(KansoSpacing.ml),
            decoration: BoxDecoration(
              color: c.warningBg,
              borderRadius: BorderRadius.circular(
                KansoScanSizes.needsRowRadius,
              ),
              border: Border.all(color: c.warningBorder),
            ),
            child: row,
          ),
        ),
      );
    }
    return Pressable(
      onTap: onTap,
      isButton: false,
      semanticLabel: item.name,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: KansoSpacing.ml),
        decoration: BoxDecoration(
          border: showDivider
              ? Border(top: BorderSide(color: c.divider))
              : null,
        ),
        child: row,
      ),
    );
  }
}
