import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../locale_case.dart';
import '../icons/kanso_icon.dart';
import '../icons/kanso_icon_data.dart';
import 'category_icon.dart';
import 'pressable.dart';
import 'glass_shadow.dart';

/// The account card on Add screens: icon · "Main bank" · "₺21.480" · ⌄
/// (DESIGN_SYSTEM.md §8 AccountSelector). Opens the Choose-account sheet.
///
/// With [overline] ("FROM" / "TO") it becomes the larger Transfer card.
class AccountSelector extends StatelessWidget {
  const AccountSelector({
    super.key,
    required this.icon,
    required this.name,
    required this.detail,
    required this.onTap,
    this.overline,
    this.iconWidget,
  });

  final KansoIconData icon;
  final String name;

  /// Balance or "₺4.220 left of ₺5.000".
  final String detail;
  final VoidCallback? onTap;

  /// "FROM" / "TO" on the Transfer screen (shown in capitals).
  final String? overline;

  /// Replaces the neutral circle, e.g. a coloured goal icon.
  final Widget? iconWidget;

  static const double _iconSize = 50;
  static const double _transferIconSize = 52;

  @override
  Widget build(BuildContext context) {
    final k = context.kanso;
    final c = k.colors;
    final transfer = overline != null;

    return GlassShadow(
      shadows: k.shadows.card,
      borderRadius: BorderRadius.circular(
        transfer ? KansoRadii.card : KansoRadii.row,
      ),
      child: Pressable(
        onTap: onTap,
        isButton: false,
        semanticLabel: [overline, name, detail].whereType<String>().join(', '),
        child: ExcludeSemantics(
          child: Container(
            padding: transfer
                ? const EdgeInsets.all(KansoSpacing.l)
                : const EdgeInsets.fromLTRB(
                    KansoSpacing.ml,
                    KansoSpacing.m,
                    KansoSpacing.xl,
                    KansoSpacing.m,
                  ),
            decoration: BoxDecoration(
              color: c.glassFill,
              borderRadius: BorderRadius.circular(
                transfer ? KansoRadii.card : KansoRadii.row,
              ),
              border: Border.all(color: c.glassBorder),
            ),
            child: Row(
              children: [
                iconWidget ??
                    CategoryIcon(
                      icon: icon,
                      style: CategoryIconStyle.neutral,
                      size: transfer ? _transferIconSize : _iconSize,
                    ),
                const SizedBox(width: KansoSpacing.l),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (transfer)
                        Text(
                          overline!.toUpperCaseFor(context),
                          style: KansoTypography.overline.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            (transfer
                                    ? KansoTypography.accountNameLarge
                                    : KansoTypography.accountName)
                                .copyWith(color: c.textPrimary),
                      ),
                      Text(
                        detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: transfer
                            ? KansoTypography.accountDetail.copyWith(
                                color: c.textSecondary,
                              )
                            : KansoTypography.body.copyWith(
                                color: c.textPrimary,
                              ),
                      ),
                    ],
                  ),
                ),
                KansoIcon(
                  KansoIcons.chevronDown,
                  color: c.textPrimary,
                  size: KansoSizes.iconSmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Round forest button that swaps From and To (DESIGN_SYSTEM.md §8).
class SwapButton extends StatelessWidget {
  const SwapButton({super.key, required this.onTap, required this.label});

  final VoidCallback? onTap;

  /// "Swap accounts" (localised).
  final String label;

  static const double _ring = 2;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        width: KansoSizes.swapButton,
        height: KansoSizes.swapButton,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c.primary,
          border: Border.all(color: c.bgBase, width: _ring),
          boxShadow: context.kanso.shadows.segmentSelected,
        ),
        child: KansoIcon(
          KansoIcons.swapVertical,
          color: c.onPrimary,
          size: KansoSizes.iconSmall,
        ),
      ),
    );
  }
}
