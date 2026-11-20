// derived, not designed (DEC-9)

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/haptics.dart';
import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../app/theme/kanso_theme.dart';
import '../../../app/theme/kanso_typography.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_format.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/amount_input.dart';
import '../../../core/widgets/counting_money.dart';
import '../../../core/widgets/kanso_bottom_sheet.dart';
import '../../../core/widgets/kanso_buttons.dart';
import '../../../core/widgets/kanso_notes.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/database_provider.dart';
import '../../../data/repositories/periods_repository.dart';
import '../../../domain/models/budget_period.dart';
import '../../../domain/models/transaction.dart';
import '../dashboard_providers.dart';

/// What the new-month card says about the month that just ended.
class NewMonthInfo {
  const NewMonthInfo({
    required this.period,
    required this.previous,
    required this.leftoverMoved,
    required this.overspent,
  });

  final BudgetPeriod period;
  final BudgetPeriod? previous;

  /// The month-end leftover moved to Savings (zero if none).
  final Money leftoverMoved;

  /// How much the previous period went over budget (zero if not).
  final Money overspent;
}

/// Non-null when the current period's card was not confirmed yet
/// (FINANCIAL_LOGIC §5.3, INTERACTIONS §2 "First open in a new period").
final newMonthInfoProvider = Provider<NewMonthInfo?>((ref) {
  final view = ref.watch(dashboardProvider);
  final periods = ref.watch(periodsProvider).value;
  if (view == null || periods == null || view.period.newMonthCardShown) {
    return null;
  }
  final index = periods.indexWhere((p) => p.id == view.period.id);
  final previous = index > 0 ? periods[index - 1] : null;
  var leftover = Money.zero;
  var overspent = Money.zero;
  if (previous != null) {
    for (final t in view.data.transactions) {
      if (t.kind == TxnKind.monthEnd && previous.range.contains(t.date)) {
        leftover += t.amount;
      }
    }
    final f = view.engine.periodFigures(
      previous,
      today: previous.range.lastDay,
    );
    if (f.isOverBudget) overspent = -f.remaining;
  }
  return NewMonthInfo(
    period: view.period,
    previous: previous,
    leftoverMoved: leftover,
    overspent: overspent,
  );
});

/// S10 New-month card: cannot be dismissed until "Start the month".
Future<void> showNewMonthSheet(BuildContext context, NewMonthInfo info) =>
    showKansoSheet<void>(
      context: context,
      dismissible: false,
      builder: (_) => _NewMonthSheet(info: info),
    );

class _NewMonthSheet extends ConsumerStatefulWidget {
  const _NewMonthSheet({required this.info});

  final NewMonthInfo info;

  @override
  ConsumerState<_NewMonthSheet> createState() => _NewMonthSheetState();
}

class _NewMonthSheetState extends ConsumerState<_NewMonthSheet> {
  // Prefilled with last period's budget (O-1).
  late Money? _budget = widget.info.period.baseBudget;
  bool _saving = false;

  Future<void> _start() async {
    setState(() => _saving = true);
    final repo = PeriodsRepository(ref.read(databaseProvider));
    await repo.setBaseBudget(widget.info.period.id, _budget!);
    await repo.markNewMonthCardShown(widget.info.period.id);
    await KansoHaptics.saved();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final locale = Localizations.localeOf(context).toString();
    // Live: if the data changes while the card is open, it follows.
    final info = ref.watch(newMonthInfoProvider) ?? widget.info;
    final range = info.period.range;
    final sameMonth = range.start.month == range.lastDay.month;
    final label =
        '${DateFormat(sameMonth ? 'd' : 'd MMM', locale).format(range.start)}'
        ' – ${DateFormat('d MMMM', locale).format(range.lastDay)}';
    final previousMonth = info.previous == null
        ? ''
        : DateFormat('MMMM', locale).format(info.previous!.range.start);
    final fixedBills = ref.watch(dashboardProvider)?.figures.fixedBills;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(title: l10n.newMonthTitle, sub: label),
        if (info.leftoverMoved.isPositive) ...[
          // P20: the leftover counts up once as the card opens.
          CountingMoney(
            value: info.leftoverMoved,
            countFromZero: true,
            builder: (context, shown) => KansoNote(
              text: l10n.newMonthLeftover(
                MoneyFormat.whole(shown),
                previousMonth,
              ),
            ),
          ),
          const SizedBox(height: KansoSpacing.l),
        ] else if (info.overspent.isPositive) ...[
          KansoNote(
            kind: NoteKind.warning,
            text: l10n.newMonthOverspent(
              previousMonth,
              MoneyFormat.whole(info.overspent),
            ),
          ),
          const SizedBox(height: KansoSpacing.l),
        ],
        AmountInput(
          initial: _budget,
          size: AmountFieldSize.large,
          clearLabel: l10n.a11yClearAmount,
          onChanged: (v) => setState(() => _budget = v),
        ),
        if (fixedBills != null) ...[
          const SizedBox(height: KansoSpacing.ml),
          Text(
            l10n.newMonthFixedBills(MoneyFormat.whole(fixedBills)),
            textAlign: TextAlign.center,
            style: KansoTypography.sub.copyWith(color: c.textSecondary),
          ),
        ],
        const SizedBox(height: KansoSpacing.xxl),
        PrimaryButton(
          label: l10n.buttonStartMonth,
          size: KansoButtonSize.sheet,
          onPressed: _budget != null && _budget!.isPositive && !_saving
              ? _start
              : null,
        ),
      ],
    );
  }
}
