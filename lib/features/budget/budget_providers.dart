import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dates/period_math.dart';
import '../../core/money/money.dart';
import '../../data/data_providers.dart';
import '../../domain/budget/reports.dart';
import '../dashboard/dashboard_providers.dart';

/// Weekly / Monthly / Yearly on the donut card.
enum DonutMode { weekly, monthly, yearly }

/// The chosen mode, kept while the app runs (INTERACTIONS §6).
class DonutModeNotifier extends Notifier<DonutMode> {
  @override
  DonutMode build() => DonutMode.monthly;

  void select(DonutMode mode) => state = mode;
}

final donutModeProvider = NotifierProvider<DonutModeNotifier, DonutMode>(
  DonutModeNotifier.new,
);

/// The donut of the chosen mode, with what goes under "USED".
class DonutView {
  const DonutView({required this.donut, this.ofBudget, this.window});

  final DonutData donut;

  /// Monthly / Yearly: "of ₺28.000".
  final Money? ofBudget;

  /// Weekly: the 7 days ("10 – 16 Nov", DEC-G).
  final PeriodRange? window;
}

final donutViewProvider = Provider<DonutView?>((ref) {
  final view = ref.watch(dashboardProvider);
  final periods = ref.watch(periodsProvider).value;
  if (view == null || periods == null) return null;
  final engine = view.engine;
  return switch (ref.watch(donutModeProvider)) {
    DonutMode.monthly => DonutView(
      donut: engine.monthlyDonutOf(view.figures),
      ofBudget: view.figures.budget,
    ),
    DonutMode.weekly => DonutView(
      donut: engine.weeklyDonutOn(view.now),
      window: weeklyWindow(view.now),
    ),
    DonutMode.yearly => () {
      final y = engine.yearlyDonutOf(periods, view.now.year, today: view.now);
      return DonutView(donut: y.donut, ofBudget: y.budgets);
    }(),
  };
});
