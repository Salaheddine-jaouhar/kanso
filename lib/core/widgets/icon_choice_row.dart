import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../icons/kanso_icon.dart';
import '../icons/kanso_icon_data.dart';
import 'glass_card.dart';
import 'pressable.dart';

/// The icon choice of New wallet / New goal [DESIGN: NewWallet, NewGoal]:
/// a few round icons in a glass card; the chosen one is filled with
/// `primary` and has a white ring (O-18).
class IconChoiceRow extends StatelessWidget {
  const IconChoiceRow({
    super.key,
    required this.icons,
    required this.selected,
    required this.onSelected,
  });

  /// Icon keys (KansoIcons.byName).
  final List<String> icons;
  final String? selected;
  final ValueChanged<String> onSelected;

  static const double _size = 50;
  static const double _icon = 22;
  static const double _ring = 3;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return GlassCard(
      padding: const EdgeInsets.all(KansoSpacing.ml),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final key in icons)
            Pressable(
              selected: key == selected,
              semanticLabel: key,
              onTap: () {
                HapticFeedback.selectionClick();
                onSelected(key);
              },
              child: AnimatedContainer(
                duration: context.motion.fast,
                curve: KansoMotion.standard,
                width: _size,
                height: _size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: key == selected ? c.primary : c.iconNeutralBg,
                  boxShadow: key == selected
                      ? [
                          BoxShadow(
                            color: c.selectionRingOuter,
                            spreadRadius: _ring,
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: KansoIcon(
                  KansoIcons.byName[key] ?? KansoIcons.otherDots,
                  color: key == selected ? c.onPrimary : c.iconNeutralFg,
                  size: _icon,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
