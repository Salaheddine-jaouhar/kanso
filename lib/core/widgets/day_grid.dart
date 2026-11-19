import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import 'pressable.dart';

/// Days 1–31 in a 7-column grid (S71 "Month starts on" picker, derived;
/// also the due day of a fixed bill). Selected day: primary fill.
class DayGrid extends StatelessWidget {
  const DayGrid({super.key, required this.selected, required this.onSelected});

  final int? selected;
  final ValueChanged<int> onSelected;

  static const int _columns = 7;
  static const int _days = 31;
  static const double _gap = KansoSpacing.s;
  static const double _cellHeight = 42;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    final motion = context.motion;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cell = (constraints.maxWidth - _gap * (_columns - 1)) / _columns;
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (var day = 1; day <= _days; day++)
              SizedBox(
                width: cell,
                height: _cellHeight,
                child: Pressable(
                  selected: day == selected,
                  semanticLabel: '$day',
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onSelected(day);
                  },
                  child: AnimatedContainer(
                    duration: motion.fast,
                    curve: KansoMotion.standard,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: day == selected ? c.primary : c.glassFill,
                      borderRadius: BorderRadius.circular(KansoRadii.chip),
                      border: Border.all(
                        color: day == selected ? c.primary : c.glassBorder,
                      ),
                    ),
                    child: Text(
                      '$day',
                      style: KansoTypography.label.copyWith(
                        color: day == selected ? c.onPrimary : c.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
