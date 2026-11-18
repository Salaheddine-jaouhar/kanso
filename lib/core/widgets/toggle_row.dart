import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import 'kanso_toggle.dart';
import 'glass_shadow.dart';

/// A glass card with a title, an explanation and a switch
/// ("Add to this month's budget") — DESIGN_SYSTEM.md §8 ToggleRow.
///
/// Tapping anywhere on the card flips the switch.
class ToggleRow extends StatelessWidget {
  const ToggleRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.inCard = true,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  /// False when several toggles share one card (Backup, Privacy).
  final bool inCard;

  @override
  Widget build(BuildContext context) {
    final k = context.kanso;
    final c = k.colors;
    final content = MergeSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: KansoTypography.toggleTitle.copyWith(
                      color: c.textPrimary,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: KansoTypography.toggleSub.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: KansoSpacing.ml),
            KansoToggle(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
    if (!inCard) return content;
    return GlassShadow(
      shadows: k.shadows.card,
      borderRadius: BorderRadius.circular(KansoRadii.field),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: KansoSpacing.xl,
          vertical: KansoSpacing.s,
        ),
        decoration: BoxDecoration(
          color: c.glassFill,
          borderRadius: BorderRadius.circular(KansoRadii.field),
          border: Border.all(color: c.glassBorder),
        ),
        child: content,
      ),
    );
  }
}
