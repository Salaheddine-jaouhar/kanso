import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../icons/kanso_icon.dart';
import '../icons/kanso_icon_data.dart';
import 'glass_card.dart';
import 'pressable.dart';

/// Amount sizes used on different screens (DESIGN_SYSTEM.md §3).
enum AmountFieldSize {
  /// 62 — Add Expense / Income.
  display,

  /// 46 — Transfer.
  transfer,

  /// 44 — sheets, New goal / debt / recurring.
  large,
}

/// The big amount card: "₺0,00" centred in Fraunces with a blinking caret
/// and a round × button (DESIGN_SYSTEM.md §8 AmountField).
///
/// This widget only *shows* the amount. The screen owns the hidden number
/// field that receives typing (INTERACTIONS.md §0) and passes the formatted
/// text in [display] — wired up in Milestone 5 with the money parser.
class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.display,
    required this.clearLabel,
    this.helperText,
    this.focused = false,
    this.onTap,
    this.onClear,
    this.size = AmountFieldSize.display,
  });

  /// Already formatted amount, e.g. "₺642,80".
  final String display;

  /// TalkBack label of the × button ("Clear amount").
  final String clearLabel;

  /// Line under the card ("Tap to enter amount").
  final String? helperText;

  /// Shows the blinking caret.
  final bool focused;
  final VoidCallback? onTap;

  /// Null hides the × button.
  final VoidCallback? onClear;
  final AmountFieldSize size;

  static const double _clearIcon = 18;
  static const double _clearStroke = 2.2;
  static const double _caretHeightFactor = .87;

  TextStyle get _style => switch (size) {
    AmountFieldSize.display => KansoTypography.displayAmount,
    AmountFieldSize.transfer => KansoTypography.amountTransfer,
    AmountFieldSize.large => KansoTypography.amountL,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    final style = _style.copyWith(color: c.textPrimary);
    final caretHeight = (style.fontSize ?? 0) * _caretHeightFactor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Pressable(
          onTap: onTap,
          isButton: false,
          semanticLabel: display,
          child: GlassCard(
            radius: KansoRadii.card,
            padding: const EdgeInsets.fromLTRB(
              KansoSpacing.xxxl,
              KansoSpacing.xl,
              KansoSpacing.xl,
              KansoSpacing.xl,
            ),
            child: Row(
              children: [
                // Keeps the amount optically centred against the × button.
                if (onClear != null)
                  const SizedBox(width: KansoSizes.clearButton),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ExcludeSemantics(
                          child: Text(display, maxLines: 1, style: style),
                        ),
                        if (focused) _Caret(height: caretHeight),
                      ],
                    ),
                  ),
                ),
                if (onClear != null)
                  _ClearButton(label: clearLabel, onTap: onClear!),
              ],
            ),
          ),
        ),
        if (helperText != null) ...[
          const SizedBox(height: KansoSpacing.sm),
          Text(
            helperText!,
            textAlign: TextAlign.center,
            style: KansoTypography.helper.copyWith(color: c.textSecondary),
          ),
        ],
      ],
    );
  }
}

class _ClearButton extends StatelessWidget {
  const _ClearButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        width: KansoSizes.clearButton,
        height: KansoSizes.clearButton,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c.clearButtonBg,
        ),
        alignment: Alignment.center,
        child: KansoIcon(
          KansoIcons.close,
          color: c.iconNeutralFg,
          size: AmountField._clearIcon,
          strokeWidth: AmountField._clearStroke,
        ),
      ),
    );
  }
}

/// 3-px forest caret that blinks while the field is focused.
/// Stays solid when the phone asks to remove animations.
class _Caret extends StatefulWidget {
  const _Caret({required this.height});

  final double height;

  @override
  State<_Caret> createState() => _CaretState();
}

class _CaretState extends State<_Caret> with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.motion;
    if (motion.reduced) {
      _controller?.dispose();
      _controller = null;
    } else {
      _controller ??= AnimationController(
        vsync: this,
        duration: motion.caretBlink,
      )..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final caret = Container(
      margin: const EdgeInsets.only(left: KansoSpacing.xs),
      width: KansoSizes.caretWidth,
      height: widget.height,
      decoration: BoxDecoration(
        color: context.kanso.colors.caret,
        borderRadius: BorderRadius.circular(KansoSizes.caretWidth / 2),
      ),
    );
    final controller = _controller;
    if (controller == null) return caret;
    return FadeTransition(opacity: controller, child: caret);
  }
}
