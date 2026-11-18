import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_colors.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../icons/kanso_icon.dart';
import 'pressable.dart';
import 'glass_shadow.dart';

/// 46-px round glass button with one icon: back, close, scan, + …
/// (DESIGN_SYSTEM.md §8 RoundIconButton).
///
/// [semanticLabel] is required because the icon is the only content
/// (DESIGN_SYSTEM.md §10: "Back", "Scan receipt", …).
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
    this.size = KansoSizes.roundButton,
    this.iconSize = KansoSizes.roundButtonIcon,
    this.onDark = false,
  });

  final KansoIconData icon;
  final String semanticLabel;
  final VoidCallback? onTap;
  final double size;
  final double iconSize;

  /// Variant for dark backgrounds (camera screen): see-through white.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final k = context.kanso;
    return Pressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: GlassShadow(
        shadows: onDark ? null : k.shadows.roundButton,
        circle: true,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: onDark ? KansoOnDarkColors.fill : k.colors.glassFill,
            border: Border.all(
              color: onDark ? KansoOnDarkColors.border : k.colors.glassBorder,
            ),
          ),
          child: KansoIcon(
            icon,
            size: iconSize,
            color: onDark ? KansoOnDarkColors.icon : k.colors.iconNeutralFg,
          ),
        ),
      ),
    );
  }
}
