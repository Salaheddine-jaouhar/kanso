import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_shadows.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../icons/kanso_icon.dart';
import '../icons/kanso_icon_data.dart';
import 'pressable.dart';
import 'glass_shadow.dart';

/// One tab of the bottom bar.
class BottomBarTab {
  const BottomBarTab({required this.icon, required this.label});

  final KansoIconData icon;
  final String label;
}

/// The floating glass bottom bar: Home · Activity · + · Budget · More
/// (DESIGN_SYSTEM.md §8 KansoBottomBar). Real blur behind it (DEC-13).
///
/// The forest pill slides to the active tab (ANIMATIONS.md P3).
class KansoBottomBar extends StatelessWidget {
  const KansoBottomBar({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onTabSelected,
    required this.onAdd,
    required this.addLabel,
  }) : assert(tabs.length == 4, 'Kanso has exactly four tabs');

  /// Exactly four: Home, Activity, Budget, More.
  final List<BottomBarTab> tabs;
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  /// The centre + button (opens Add Expense).
  final VoidCallback onAdd;

  /// TalkBack label of +: "Add transaction".
  final String addLabel;

  static const double _padding = 8;
  static const double _tabPadding = 8;
  static const double _tabIcon = 22;
  static const double _fabIcon = 26;
  static const double _fabStroke = 2.4;
  static const double _labelGap = 3;

  @override
  Widget build(BuildContext context) {
    final k = context.kanso;
    final c = k.colors;
    final motion = context.motion;
    final radius = BorderRadius.circular(KansoRadii.sheet);

    return GlassShadow(
      shadows: k.shadows.bottomBar,
      borderRadius: radius,
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: KansoBlur.bottomBar,
            sigmaY: KansoBlur.bottomBar,
          ),
          child: Container(
            padding: const EdgeInsets.all(_padding),
            decoration: BoxDecoration(
              color: c.glassFill,
              borderRadius: radius,
              border: Border.all(color: c.glassBorder),
            ),
            child: LayoutBuilder(
              builder: (context, box) {
                // Five slots spread evenly: tab, tab, +, tab, tab.
                const widths = [
                  KansoSizes.navTabWidth,
                  KansoSizes.navTabWidth,
                  KansoSizes.fab,
                  KansoSizes.navTabWidth,
                  KansoSizes.navTabWidth,
                ];
                final gap = (box.maxWidth - widths.reduce((a, b) => a + b)) / 4;
                double leftOf(int slot) {
                  var x = 0.0;
                  for (var i = 0; i < slot; i++) {
                    x += widths[i] + gap;
                  }
                  return x;
                }

                // Tab index 0,1,2,3 → slot 0,1,3,4 (slot 2 is the + button).
                int slotOf(int tab) => tab < 2 ? tab : tab + 1;

                return SizedBox(
                  height: KansoSizes.fab,
                  child: Stack(
                    children: [
                      AnimatedPositioned(
                        duration: motion.medium,
                        curve: KansoMotion.standard,
                        left: leftOf(slotOf(currentIndex)),
                        top: 0,
                        bottom: 0,
                        width: KansoSizes.navTabWidth,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: c.primary,
                            borderRadius: BorderRadius.circular(KansoRadii.row),
                          ),
                        ),
                      ),
                      for (var t = 0; t < tabs.length; t++)
                        Positioned(
                          left: leftOf(slotOf(t)),
                          top: 0,
                          bottom: 0,
                          width: KansoSizes.navTabWidth,
                          child: _tab(context, t),
                        ),
                      Positioned(
                        left: leftOf(2),
                        top: 0,
                        width: KansoSizes.fab,
                        height: KansoSizes.fab,
                        child: _fab(context),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, int index) {
    final c = context.kanso.colors;
    final active = index == currentIndex;
    final colour = active ? c.onPrimary : c.textSecondary;
    final tab = tabs[index];
    return Pressable(
      selected: active,
      semanticLabel: tab.label,
      onTap: () {
        HapticFeedback.selectionClick();
        onTabSelected(index);
      },
      child: Padding(
        padding: const EdgeInsets.all(_tabPadding),
        child: ExcludeSemantics(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              KansoIcon(tab.icon, color: colour, size: _tabIcon),
              const SizedBox(height: _labelGap),
              AnimatedDefaultTextStyle(
                duration: context.motion.fast,
                style:
                    (active
                            ? KansoTypography.navLabelActive
                            : KansoTypography.navLabel)
                        .copyWith(color: colour),
                // Longer labels ("Ana sayfa", "Hareketler") shrink a little
                // instead of being cut off; the tab keeps the board width.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(tab.label, maxLines: 1, softWrap: false),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fab(BuildContext context) {
    final k = context.kanso;
    return Pressable(
      onTap: onAdd,
      semanticLabel: addLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: k.colors.fab,
          boxShadow: k.shadows.fab,
        ),
        child: Center(
          child: KansoIcon(
            KansoIcons.plus,
            color: k.colors.onFab,
            size: _fabIcon,
            strokeWidth: _fabStroke,
          ),
        ),
      ),
    );
  }
}
