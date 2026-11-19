import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../icons/kanso_icon.dart';
import '../icons/kanso_icon_data.dart';
import 'pressable.dart';

/// An option row in a picker sheet (Switch budget, Choose account,
/// Language…) with a radio circle that becomes a forest check when
/// selected (DESIGN_SYSTEM.md §8 SelectableRow).
class SelectableRow extends StatelessWidget {
  const SelectableRow({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.leading,
    this.subtitle,
    this.titleBadge,
    this.showRadio = true,
  });

  final String title;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? leading;
  final String? subtitle;
  final Widget? titleBadge;

  /// False for action rows such as "+ New wallet" (no radio circle).
  final bool showRadio;

  static const double _check = 26;
  static const double _checkIcon = 16;
  static const double _ringWidth = 1.5;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return Pressable(
      selected: selected,
      isButton: false,
      onTap: onTap == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              onTap!();
            },
      child: AnimatedContainer(
        duration: context.motion.fast,
        curve: KansoMotion.standard,
        padding: const EdgeInsets.symmetric(
          horizontal: KansoSpacing.ml,
          vertical: KansoSpacing.m,
        ),
        decoration: BoxDecoration(
          color: selected ? c.selectedRowBg : null,
          borderRadius: BorderRadius.circular(KansoRadii.fieldLarge),
          border: Border.all(
            color: selected
                ? c.selectedRowBorder
                : c.selectedRowBorder.withValues(alpha: 0),
          ),
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: KansoSpacing.ml),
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
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: KansoTypography.toggleSub.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (showRadio) ...[
              const SizedBox(width: KansoSpacing.ml),
              AnimatedContainer(
                duration: context.motion.fast,
                width: _check,
                height: _check,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? c.primary : null,
                  border: selected
                      ? null
                      : Border.all(color: c.textSecondary, width: _ringWidth),
                ),
                child: selected
                    ? KansoIcon(
                        KansoIcons.check,
                        color: c.onPrimary,
                        size: _checkIcon,
                      )
                    : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
