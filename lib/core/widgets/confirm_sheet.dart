import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../icons/kanso_icon.dart';
import '../icons/kanso_icon_data.dart';

/// Content of a confirmation sheet ("Delete this transaction?"):
/// danger icon · title · explanation · stacked buttons
/// (DESIGN_SYSTEM.md §8 ConfirmSheet). Show it with `showKansoSheet`.
class ConfirmSheet extends StatelessWidget {
  const ConfirmSheet({
    super.key,
    required this.title,
    required this.message,
    required this.actions,
    this.icon = KansoIcons.trash,
    this.danger = true,
  });

  final String title;

  /// Explanation; may contain a line break ("Migros · −₺642,80\nThe money…").
  final String message;

  /// Buttons, top to bottom (usually DangerButton + SecondaryButton).
  final List<Widget> actions;
  final KansoIconData icon;

  /// Red icon circle (delete). False for neutral confirmations (Exit demo).
  final bool danger;

  static const double _circle = 56;
  static const double _icon = 26;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: _circle,
            height: _circle,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: danger ? c.dangerBg : c.iconNeutralBg,
            ),
            child: KansoIcon(
              icon,
              size: _icon,
              color: danger ? c.danger : c.iconNeutralFg,
            ),
          ),
        ),
        const SizedBox(height: KansoSpacing.l),
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: KansoTypography.titleSheet.copyWith(color: c.textPrimary),
          ),
        ),
        const SizedBox(height: KansoSpacing.sm),
        Text(
          message,
          textAlign: TextAlign.center,
          style: KansoTypography.paragraph.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: KansoSpacing.xxxl),
        for (var i = 0; i < actions.length; i++) ...[
          if (i > 0) const SizedBox(height: KansoSpacing.m),
          actions[i],
        ],
      ],
    );
  }
}
