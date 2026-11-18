import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_theme.dart';

/// Makes anything tappable the Kanso way: it shrinks slightly while pressed
/// (ANIMATIONS.md P9) instead of showing Material's ink ripple.
///
/// Also tells TalkBack it is a button, with [semanticLabel] if given.
/// When [onTap] is null the child is shown as disabled (not tappable).
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    required this.onTap,
    this.semanticLabel,
    this.isButton = true,
    this.selected,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  /// False for tappable rows/cards that TalkBack should not call "button".
  final bool isButton;

  /// For selectable items (chips, segments): tells TalkBack if selected.
  final bool? selected;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: widget.isButton,
      enabled: enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapUp: enabled ? (_) => _setPressed(false) : null,
        onTapCancel: enabled ? () => _setPressed(false) : null,
        child: AnimatedScale(
          scale: _pressed ? KansoMotion.pressScale : 1,
          duration: context.motion.fast,
          curve: KansoMotion.standard,
          child: widget.child,
        ),
      ),
    );
  }
}
