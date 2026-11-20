import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../icons/kanso_icon.dart';
import 'pressable.dart';
import 'glass_shadow.dart';

/// A selectable pill: filter chips, type chips, suggestion chips
/// (DESIGN_SYSTEM.md §8 ChipSelect). Put several in a `Wrap`.
///
/// The parent decides single or multi selection; this chip only shows
/// [selected] and reports taps.
class KansoChip extends StatelessWidget {
  const KansoChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.compact = false,
    this.expand = false,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final KansoIconData? icon;

  /// 38-px high type chips on Activity (default is the 9×16 filter chip).
  final bool compact;

  /// Fills the width it is given, label centred (Export sheet pills, which
  /// share a row equally) [DESIGN: ExportReport].
  final bool expand;

  static const EdgeInsets _padding = EdgeInsets.symmetric(
    horizontal: KansoSpacing.xl,
    vertical: 9,
  );
  static const EdgeInsets _expandPadding = EdgeInsets.symmetric(
    horizontal: KansoSpacing.m,
  );

  Widget _fit(Widget text) =>
      expand ? FittedBox(fit: BoxFit.scaleDown, child: text) : text;

  static const EdgeInsets _compactPadding = EdgeInsets.symmetric(
    horizontal: KansoSpacing.xxl,
  );

  @override
  Widget build(BuildContext context) {
    final k = context.kanso;
    final c = k.colors;
    final fg = selected ? c.onPrimary : c.textPrimary;
    return GlassShadow(
      shadows: selected ? k.shadows.segmentSelected : k.shadows.roundButton,
      borderRadius: BorderRadius.circular(KansoRadii.field),
      child: Pressable(
        selected: selected,
        semanticLabel: label,
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap!();
              },
        child: AnimatedContainer(
          duration: context.motion.fast,
          curve: KansoMotion.standard,
          height: compact
              ? KansoSizes.segmentSmall
              : expand
              ? KansoSizes.pillTall
              : null,
          padding: compact
              ? _compactPadding
              : expand
              ? _expandPadding
              : _padding,
          decoration: BoxDecoration(
            color: selected ? c.primary : c.glassFill,
            borderRadius: BorderRadius.circular(KansoRadii.field),
            border: Border.all(color: selected ? c.primary : c.glassBorder),
          ),
          child: ExcludeSemantics(
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  KansoIcon(icon!, color: fg, size: KansoSizes.iconTiny),
                  const SizedBox(width: KansoSpacing.s),
                ],
                Flexible(
                  // Shared-row pills shrink a long label a little instead
                  // of cutting it ("Last 6 months", Turkish words).
                  child: _fit(
                    Text(
                      label,
                      maxLines: 1,
                      overflow: expand ? null : TextOverflow.ellipsis,
                      style:
                          (selected
                                  ? KansoTypography.chipSelected
                                  : KansoTypography.chip)
                              .copyWith(color: fg),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
