import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';

/// Setup progress dots (DESIGN_SYSTEM.md §8 StepDots): 10-px dots,
/// the current one in forest.
class StepDots extends StatelessWidget {
  const StepDots({
    super.key,
    required this.count,
    required this.current,
    this.semanticLabel,
  });

  final int count;

  /// Zero-based index of the current step.
  final int current;

  /// e.g. "Step 1 of 3" (localised by the caller).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < count; i++) ...[
              if (i > 0) const SizedBox(width: KansoSpacing.s),
              AnimatedContainer(
                duration: context.motion.medium,
                curve: KansoMotion.standard,
                width: KansoSizes.stepDot,
                height: KansoSizes.stepDot,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == current ? c.primary : c.stepDotOff,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
