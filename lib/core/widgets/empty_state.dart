import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../icons/kanso_icon.dart';

/// Centred "nothing here yet" block: big icon circle, title, text and
/// buttons (DESIGN_SYSTEM.md §8 EmptyState; e.g. "No transactions yet").
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actions = const [],
  });

  final KansoIconData icon;
  final String title;
  final String message;

  /// Pill buttons, side by side when they fit, otherwise stacked.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: KansoSizes.emptyCircle,
          height: KansoSizes.emptyCircle,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: c.iconNeutralBg,
          ),
          child: KansoIcon(
            icon,
            size: KansoSizes.emptyIcon,
            color: c.iconNeutralFg,
          ),
        ),
        const SizedBox(height: KansoSpacing.xxxl),
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: KansoTypography.titleEmpty.copyWith(color: c.textPrimary),
          ),
        ),
        const SizedBox(height: KansoSpacing.sm),
        Text(
          message,
          textAlign: TextAlign.center,
          style: KansoTypography.paragraph.copyWith(color: c.textSecondary),
        ),
        if (actions.isNotEmpty) ...[
          const SizedBox(height: KansoSpacing.xxxl),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: KansoSpacing.m,
            runSpacing: KansoSpacing.m,
            children: actions,
          ),
        ],
      ],
    );
  }
}
