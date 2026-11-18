import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';

/// Kanso's on/off switch: 48×28 track, 22-px white knob
/// (DESIGN_SYSTEM.md §8 ToggleRow → KansoToggle).
///
/// Off style: white knob on a pale track — one style everywhere (O-17).
class KansoToggle extends StatelessWidget {
  const KansoToggle({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    final motion = context.motion;
    final enabled = onChanged != null;
    return Semantics(
      toggled: value,
      enabled: enabled,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled
            ? () {
                HapticFeedback.selectionClick();
                onChanged!(!value);
              }
            : null,
        // Bigger invisible tap area than the 28-px track (min 44 px).
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: KansoSpacing.sm),
          child: AnimatedContainer(
            duration: motion.fast,
            curve: KansoMotion.standard,
            width: KansoSizes.toggleWidth,
            height: KansoSizes.toggleHeight,
            padding: const EdgeInsets.all(KansoSizes.toggleInset),
            decoration: BoxDecoration(
              color: value ? c.primary : c.toggleOffTrack,
              borderRadius: BorderRadius.circular(KansoSizes.toggleHeight / 2),
            ),
            child: AnimatedAlign(
              duration: motion.fast,
              curve: KansoMotion.standard,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: KansoSizes.toggleKnob,
                height: KansoSizes.toggleKnob,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.toggleKnob,
                  boxShadow: context.kanso.shadows.gridItem,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
