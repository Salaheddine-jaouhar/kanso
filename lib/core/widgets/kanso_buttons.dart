import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../icons/kanso_icon.dart';
import 'pressable.dart';
import 'glass_shadow.dart';

/// Button heights from the boards (DESIGN_SYSTEM.md §8 PrimaryButton).
enum KansoButtonSize {
  /// 62 px — main screen buttons ("Add Expense").
  normal(KansoSizes.buttonHeight),

  /// 58 px — compact ("Save recurring payment", sheets).
  compact(KansoSizes.buttonHeightCompact),

  /// 56 px — sheet and inline buttons ("Delete transaction").
  sheet(KansoSizes.buttonHeightSheet);

  const KansoButtonSize(this.height);
  final double height;
}

/// Opacity of a disabled button (DESIGN_SYSTEM.md §8).
const double _disabledOpacity = .45;

/// Shared look of every Kanso pill button. Private: use the four public
/// buttons below.
class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.onPressed,
    required this.size,
    required this.background,
    required this.foreground,
    required this.textStyle,
    this.border,
    this.shadows,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final KansoButtonSize size;
  final Color? background;
  final Color foreground;
  final TextStyle textStyle;
  final Color? border;
  final List<BoxShadow>? shadows;
  final KansoIconData? icon;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return AnimatedOpacity(
      opacity: enabled ? 1 : _disabledOpacity,
      duration: context.motion.medium,
      child: Pressable(
        onTap: onPressed,
        semanticLabel: label,
        child: GlassShadow(
          shadows: enabled ? shadows : null,
          borderRadius: BorderRadius.circular(size.height / 2),
          child: Container(
            constraints: BoxConstraints(minHeight: size.height),
            padding: const EdgeInsets.symmetric(horizontal: KansoSpacing.xxxl),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(size.height / 2),
              border: border == null
                  ? null
                  : Border.all(color: border!, width: 1.5),
            ),
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    KansoIcon(
                      icon!,
                      color: foreground,
                      size: KansoSizes.iconSmall,
                    ),
                    const SizedBox(width: KansoSpacing.sm),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textStyle.copyWith(color: foreground),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The big forest-green button ("Add Expense", "Confirm payment").
/// Disabled (faded) when [onPressed] is null.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = KansoButtonSize.normal,
    this.icon,
    this.interLabel = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final KansoButtonSize size;
  final KansoIconData? icon;

  /// Inter 16/600 label, used for buttons in pairs and sheets
  /// ("Move the money first", "Edit"). Default is the Fraunces label.
  final bool interLabel;

  @override
  Widget build(BuildContext context) {
    final k = context.kanso;
    return _PillButton(
      label: label,
      onPressed: onPressed,
      size: size,
      background: k.colors.primary,
      foreground: k.colors.onPrimary,
      textStyle: interLabel
          ? KansoTypography.buttonInter
          : size == KansoButtonSize.normal
          ? KansoTypography.buttonPrimary
          : KansoTypography.buttonPrimaryCompact,
      shadows: k.shadows.primaryButton,
      icon: icon,
    );
  }
}

/// Glass button with dark text ("Keep it", "Enter manually instead").
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = KansoButtonSize.sheet,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final KansoButtonSize size;
  final KansoIconData? icon;

  @override
  Widget build(BuildContext context) {
    final k = context.kanso;
    return _PillButton(
      label: label,
      onPressed: onPressed,
      size: size,
      background: k.colors.glassFill,
      foreground: k.colors.textPrimary,
      textStyle: KansoTypography.buttonInter,
      border: k.colors.glassBorder,
      shadows: k.shadows.roundButton,
      icon: icon,
    );
  }
}

/// Destructive button: copper-red outline, or filled for the final
/// confirmation ("Delete transaction").
class DangerButton extends StatelessWidget {
  const DangerButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.filled = false,
    this.size = KansoButtonSize.sheet,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool filled;
  final KansoButtonSize size;
  final KansoIconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return _PillButton(
      label: label,
      onPressed: onPressed,
      size: size,
      background: filled ? c.danger : null,
      foreground: filled ? c.onPrimary : c.danger,
      textStyle: KansoTypography.buttonInter,
      border: filled ? null : c.dangerBorder,
      icon: icon,
    );
  }
}

/// Quiet text-only button ("Skip for now", "Skip this month").
class QuietButton extends StatelessWidget {
  const QuietButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: onPressed != null ? 1 : _disabledOpacity,
      duration: context.motion.medium,
      child: Pressable(
        onTap: onPressed,
        semanticLabel: label,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: KansoSpacing.minTouch),
          child: Center(
            child: ExcludeSemantics(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: KansoTypography.buttonQuiet.copyWith(
                  color: context.kanso.colors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Copper text link ("Edit", "See all ›").
class KansoLink extends StatelessWidget {
  const KansoLink({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onPressed,
      semanticLabel: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: KansoSpacing.minTouch,
          minWidth: KansoSpacing.minTouch,
        ),
        child: Center(
          child: ExcludeSemantics(
            child: Text(
              label,
              style: KansoTypography.link.copyWith(
                color: context.kanso.colors.accent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
