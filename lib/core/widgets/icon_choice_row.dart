import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../icons/icon_library.dart';
import '../icons/kanso_icon.dart';
import '../icons/kanso_icon_data.dart';
import 'glass_card.dart';
import 'pressable.dart';

/// The icon choice of New wallet / New goal [DESIGN: NewWallet, NewGoal]:
/// a few round icons in a glass card; the chosen one is filled with
/// `primary` and has a white ring (O-18).
///
/// With [onMore] (wallets, feedback 25 Nov 2026) a last round button with
/// a magnifier opens the whole icon library. A chosen icon that is not
/// one of [icons] takes the last place, so the choice is always visible.
class IconChoiceRow extends StatelessWidget {
  const IconChoiceRow({
    super.key,
    required this.icons,
    required this.selected,
    required this.onSelected,
    this.onMore,
    this.moreLabel,
  });

  /// Icon keys (Kanso icon names or library keys, see [iconNamed]).
  final List<String> icons;
  final String? selected;
  final ValueChanged<String> onSelected;

  /// Opens the icon library; null = no library button.
  final VoidCallback? onMore;

  /// Screen-reader label of the library button.
  final String? moreLabel;

  static const double _size = 50;
  static const double _icon = 22;
  static const double _ring = 3;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    final shown = [...icons];
    final pick = selected;
    if (pick != null && !shown.contains(pick) && shown.isNotEmpty) {
      shown[shown.length - 1] = pick;
    }
    final count = shown.length + (onMore == null ? 0 : 1);

    return GlassCard(
      padding: const EdgeInsets.all(KansoSpacing.ml),
      child: LayoutBuilder(
        builder: (context, box) {
          // Narrow phones: the circles shrink so every one still fits.
          final size = math.min(
            _size,
            (box.maxWidth - KansoSpacing.xs * (count - 1)) / count,
          );
          final iconSize = _icon * size / _size;
          Widget circle({required bool chosen, required KansoIconData icon}) =>
              AnimatedContainer(
                duration: context.motion.fast,
                curve: KansoMotion.standard,
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: chosen ? c.primary : c.iconNeutralBg,
                  boxShadow: chosen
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
                  icon,
                  color: chosen ? c.onPrimary : c.iconNeutralFg,
                  size: iconSize,
                ),
              );

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final key in shown)
                Pressable(
                  selected: key == selected,
                  semanticLabel: key,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onSelected(key);
                  },
                  child: circle(
                    chosen: key == selected,
                    icon: iconNamed(key) ?? KansoIcons.otherDots,
                  ),
                ),
              if (onMore != null)
                Pressable(
                  semanticLabel: moreLabel,
                  onTap: onMore!,
                  child: circle(chosen: false, icon: KansoIcons.search),
                ),
            ],
          );
        },
      ),
    );
  }
}
