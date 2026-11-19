import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_mode.dart';
import '../../core/dates/period_math.dart';
import '../../core/money/money.dart';
import '../../data/data_providers.dart';
import '../../domain/budget/budget_data.dart';
import '../../domain/models/transaction.dart';
import '../dashboard/dashboard_providers.dart';
import 'activity_filter.dart';

/// The Activity filter, kept while the app runs (back to defaults when
/// the mode changes).
class ActivityFilterNotifier extends Notifier<ActivityFilter> {
  @override
  ActivityFilter build() {
    ref.watch(appModeProvider);
    return const ActivityFilter();
  }

  void set(ActivityFilter filter) => state = filter;
  void update(ActivityFilter Function(ActivityFilter) change) =>
      state = change(state);
}

final activityFilterProvider =
    NotifierProvider<ActivityFilterNotifier, ActivityFilter>(
      ActivityFilterNotifier.new,
    );

/// One day of the list: its date, net total and transactions.
class ActivityDay {
  const ActivityDay(this.day, this.total, this.transactions);

  final DateTime day;
  final Money total;
  final List<Txn> transactions;
}

class ActivityView {
  const ActivityView({
    required this.data,
    required this.range,
    required this.days,
    required this.count,
    required this.hasAnyTransaction,
    required this.atCurrentPeriod,
    required this.atFirstPeriod,
  });

  final BudgetData data;
  final PeriodRange range;
  final List<ActivityDay> days;
  final int count;

  /// False → S28 "No transactions yet".
  final bool hasAnyTransaction;

  /// The month switcher's "next" is off on the current period.
  final bool atCurrentPeriod;
  final bool atFirstPeriod;
}

ActivityView? _compute(Ref ref, ActivityFilter filter) {
  final data = ref.watch(budgetDataProvider).value;
  final periods = ref.watch(periodsProvider).value;
  final period = ref.watch(currentPeriodProvider);
  if (data == null || periods == null || periods.isEmpty || period == null) {
    return null;
  }
  final current = periods.indexWhere((p) => p.id == period.id);
  final range = filter.range(periods, current);
  final list = filter.apply(
    data,
    range,
    categoryName: (id) => data.categoriesById[id]?.name ?? '',
  );
  final days = <ActivityDay>[];
  for (final t in list) {
    final day = dateOnly(t.date);
    if (days.isEmpty || days.last.day != day) {
      days.add(ActivityDay(day, Money.zero, []));
    }
    days.last.transactions.add(t);
  }
  return ActivityView(
    data: data,
    range: range,
    days: [
      for (final d in days)
        ActivityDay(d.day, dayTotal(d.transactions), d.transactions),
    ],
    count: list.length,
    hasAnyTransaction: data.transactions.isNotEmpty,
    atCurrentPeriod:
        filter.customRange != null || current + filter.monthOffset >= current,
    atFirstPeriod:
        filter.customRange != null || current + filter.monthOffset <= 0,
  );
}

final activityViewProvider = Provider<ActivityView?>(
  (ref) => _compute(ref, ref.watch(activityFilterProvider)),
);

/// Result count for a filter that is not applied yet (filter sheet).
final activityCountProvider = Provider.family<int, ActivityFilter>(
  (ref, filter) => _compute(ref, filter)?.count ?? 0,
);
