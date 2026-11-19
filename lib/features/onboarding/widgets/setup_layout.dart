import 'package:flutter/widgets.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../app/theme/kanso_theme.dart';
import '../../../app/theme/kanso_typography.dart';
import '../../../core/widgets/kanso_scaffold.dart';
import '../../../core/widgets/step_dots.dart';

/// The frame shared by the three setup steps [DESIGN: SetupBudget,
/// SetupBills]: step dots at the top (3 steps with DEC-1), no header,
/// big title, sub line, content, and the buttons fixed at the bottom.
class SetupLayout extends StatelessWidget {
  const SetupLayout({
    super.key,
    required this.step,
    required this.title,
    required this.sub,
    required this.children,
    required this.bottom,
  });

  static const int steps = 3;

  /// Zero-based: 0 balances, 1 budget, 2 bills.
  final int step;
  final String title;
  final String sub;
  final List<Widget> children;
  final Widget bottom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    return KansoScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: StepDots(
              count: steps,
              current: step,
              semanticLabel: l10n.a11yStepOf(step + 1, steps),
            ),
          ),
          const SizedBox(height: KansoSpacing.xxxl + KansoSpacing.xs),
          Semantics(
            header: true,
            child: Text(
              title,
              style: KansoTypography.titleSetup.copyWith(color: c.textPrimary),
            ),
          ),
          const SizedBox(height: KansoSpacing.sm),
          Text(
            sub,
            style: KansoTypography.setupSub.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: KansoSpacing.xxxl),
          ...children,
        ],
      ),
      bottom: bottom,
    );
  }
}
