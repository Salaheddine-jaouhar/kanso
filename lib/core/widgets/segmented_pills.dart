import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../icons/kanso_icon.dart';
import 'pressable.dart';
import 'glass_shadow.dart';

/// One choice inside [SegmentedPills].
class SegmentItem<T> {
  const SegmentItem({
    required this.value,
    required this.label,
    this.icon,
    this.iconColor,
    this.iconColorSelected,
  });

  final T value;
  final String label;
  final KansoIconData? icon;

  /// Icon colour when not selected / when selected (TypeSwitch).
  final Color? iconColor;
  final Color? iconColorSelected;
}

/// Sizes and looks of [SegmentedPills] (DESIGN_SYSTEM.md §8).
enum SegmentedStyle {
  /// 52 px, sunken beige container (Income / Expense / Transfer).
  large,

  /// 38 px, sunken container (Weekly / Monthly / Yearly).
  small,

  /// 44 px on a glass container (I owe / Owed to me, Light / Dark / System).
  glass,
}

/// A row of equal-width choices with a forest pill under the selected one.
/// The pill slides to the new choice (ANIMATIONS.md P6).
class SegmentedPills<T> extends StatelessWidget {
  const SegmentedPills({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.style = SegmentedStyle.small,
  });

  final List<SegmentItem<T>> items;
  final T selected;
  final ValueChanged<T>? onChanged;
  final SegmentedStyle style;

  static const double _containerPadding = 4;
  static const double _glassHeight = 44;
  static const double _insetDepth = 6;

  /// Space kept between a choice's content and its edges.
  static const double _segmentInset = KansoSpacing.s;

  double get _itemHeight => switch (style) {
    SegmentedStyle.large => KansoSizes.segmentLarge,
    SegmentedStyle.small => KansoSizes.segmentSmall,
    SegmentedStyle.glass => _glassHeight,
  };

  @override
  Widget build(BuildContext context) {
    final k = context.kanso;
    final c = k.colors;
    final motion = context.motion;
    final index = items.indexWhere((i) => i.value == selected);
    final outerRadius = _itemHeight / 2 + _containerPadding;
    final glass = style == SegmentedStyle.glass;

    return GlassShadow(
      shadows: glass ? k.shadows.card : null,
      borderRadius: BorderRadius.circular(outerRadius),
      child: Container(
        padding: const EdgeInsets.all(_containerPadding),
        decoration: BoxDecoration(
          color: glass ? c.glassFill : null,
          // Sunken look (CSS inset shadow): darker along the inside top,
          // part of the rounded background so it follows the corners.
          gradient: glass
              ? null
              : LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.alphaBlend(c.segmentInset, c.segmentBg),
                    c.segmentBg,
                  ],
                  stops: [
                    0,
                    _insetDepth / (_itemHeight + 2 * _containerPadding),
                  ],
                ),
          borderRadius: BorderRadius.circular(outerRadius),
          border: Border.all(color: glass ? c.glassBorder : c.segmentInset),
        ),
        child: Stack(
          children: [
            // The sliding selected pill.
            if (index >= 0)
              Positioned.fill(
                child: AnimatedAlign(
                  duration: motion.medium,
                  curve: KansoMotion.standard,
                  alignment: Alignment(
                    items.length == 1 ? 0 : -1 + 2 * index / (items.length - 1),
                    0,
                  ),
                  child: FractionallySizedBox(
                    widthFactor: 1 / items.length,
                    child: Container(
                      height: _itemHeight,
                      decoration: BoxDecoration(
                        color: c.primary,
                        borderRadius: BorderRadius.circular(_itemHeight / 2),
                        boxShadow: k.shadows.segmentSelected,
                      ),
                    ),
                  ),
                ),
              ),
            Row(
              children: [
                for (final item in items)
                  Expanded(
                    child: _segment(context, item, item.value == selected),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _segment(BuildContext context, SegmentItem<T> item, bool isSelected) {
    final c = context.kanso.colors;
    final large = style == SegmentedStyle.large;
    final textStyle = large
        ? (isSelected
              ? KansoTypography.segmentLargeSelected
              : KansoTypography.segmentLarge)
        : (isSelected ? KansoTypography.chipSelected : KansoTypography.chip);
    final textColour = isSelected ? c.onPrimary : c.textPrimary;

    return Pressable(
      selected: isSelected,
      semanticLabel: item.label,
      onTap: onChanged == null || isSelected
          ? null
          : () {
              HapticFeedback.selectionClick();
              onChanged!(item.value);
            },
      child: SizedBox(
        height: _itemHeight,
        // A small margin inside each choice, and the content shrinks a
        // little when it does not fit: with four choices (Lend, 25 Nov
        // 2026) "Transfer" used to run into the next pill.
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _segmentInset),
          child: ExcludeSemantics(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (item.icon != null) ...[
                      AnimatedSwitcher(
                        duration: context.motion.fast,
                        child: KansoIcon(
                          item.icon!,
                          key: ValueKey(isSelected),
                          size: KansoSizes.iconSmall,
                          color:
                              (isSelected
                                  ? item.iconColorSelected
                                  : item.iconColor) ??
                              textColour,
                        ),
                      ),
                      const SizedBox(width: KansoSpacing.sm),
                    ],
                    AnimatedDefaultTextStyle(
                      duration: context.motion.fast,
                      style: textStyle.copyWith(color: textColour),
                      child: Text(item.label, maxLines: 1),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
