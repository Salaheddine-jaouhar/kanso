import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/haptics.dart';
import '../../app/l10n/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/clock.dart';
import '../../core/dates/period_math.dart';
import '../../core/money/money.dart';
import '../../core/widgets/amount_field.dart';
import '../../core/widgets/amount_input.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/date_picker_sheet.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_bottom_sheet.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/selectable_row.dart';
import '../../domain/models/account.dart';
import '../../domain/models/recurring.dart';
import '../dashboard/dashboard_providers.dart';
import '../shared/recurring_icon.dart';
import 'recurring_actions.dart';

/// Label of a repeat: Weekly / Monthly / Yearly.
String repeatLabel(AppLocalizations l10n, RepeatEvery r) => switch (r) {
  RepeatEvery.weekly => l10n.periodWeekly,
  RepeatEvery.monthly => l10n.periodMonthly,
  RepeatEvery.yearly => l10n.periodYearly,
};

/// S53 Mark as paid [DESIGN: MarkPaid]: amount and account editable,
/// "Confirm payment", "Skip this month", and (O-RECUR) "Edit recurring
/// payment".
Future<void> showMarkPaidSheet(
  BuildContext context,
  Recurring recurring,
  Occurrence occurrence,
) => showKansoSheet<void>(
  context: context,
  builder: (_) => _MarkPaidSheet(recurring: recurring, occurrence: occurrence),
);

class _MarkPaidSheet extends ConsumerStatefulWidget {
  const _MarkPaidSheet({required this.recurring, required this.occurrence});

  final Recurring recurring;
  final Occurrence occurrence;

  @override
  ConsumerState<_MarkPaidSheet> createState() => _MarkPaidSheetState();
}

class _MarkPaidSheetState extends ConsumerState<_MarkPaidSheet> {
  static const double _icon = 48;

  late Money? _amount = widget.occurrence.plannedAmount;
  late String _from = widget.recurring.paidFromAccountId;
  late DateTime _date = dateOnly(ref.read(clockProvider).now());
  bool _saving = false;

  Future<void> _confirm() async {
    setState(() => _saving = true);
    await ref
        .read(recurringActionsProvider)
        .markPaid(
          recurring: widget.recurring,
          occurrence: widget.occurrence,
          amount: _amount!,
          fromAccountId: _from,
          date: _date == dateOnly(ref.read(clockProvider).now())
              ? ref.read(clockProvider).now()
              : DateTime(_date.year, _date.month, _date.day, 12),
        );
    await KansoHaptics.saved();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _pickAccount() async {
    final data = ref.read(dashboardProvider)!.data;
    final options = [
      for (final id in [Account.mainId, Account.cashId]) ?data.accountsById[id],
    ];
    final picked = await showKansoSheet<String>(
      context: context,
      builder: (sheet) {
        final l10n = AppLocalizations.of(sheet);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetTitle(title: l10n.paidFrom),
            for (final a in options)
              Padding(
                padding: const EdgeInsets.only(bottom: KansoSpacing.xs),
                child: SelectableRow(
                  title: a.name,
                  selected: a.id == _from,
                  onTap: () => Navigator.of(sheet).pop(a.id),
                ),
              ),
          ],
        );
      },
    );
    if (picked != null) setState(() => _from = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final view = ref.watch(dashboardProvider);
    if (view == null) return const SizedBox.shrink();
    final locale = Localizations.localeOf(context).toString();
    final day = DateFormat('d MMM', locale);
    final today = dateOnly(view.now);
    final r = widget.recurring;

    Widget tile(String label, String value, VoidCallback onTap) => Expanded(
      child: Pressable(
        isButton: false,
        semanticLabel: '$label $value',
        onTap: onTap,
        child: GlassCard(
          radius: KansoRadii.fieldLarge,
          padding: const EdgeInsets.symmetric(
            horizontal: KansoSpacing.xl,
            vertical: KansoSpacing.ml,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: KansoTypography.sub.copyWith(color: c.textSecondary),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: KansoTypography.body.copyWith(color: c.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CategoryIcon(
              icon: recurringIconOf(r, view.data),
              style: CategoryIconStyle.neutral,
              size: _icon,
            ),
            const SizedBox(width: KansoSpacing.l),
            Expanded(
              child: SheetTitle(
                title: l10n.markAsPaidTitle(r.name),
                sub: l10n.dueOn(
                  day.format(widget.occurrence.dueDate),
                  repeatLabel(l10n, r.repeat),
                ),
              ),
            ),
          ],
        ),
        AmountInput(
          initial: _amount,
          size: AmountFieldSize.large,
          clearLabel: l10n.a11yClearAmount,
          onChanged: (v) => setState(() => _amount = v),
        ),
        const SizedBox(height: KansoSpacing.ml),
        Row(
          children: [
            tile(
              l10n.paidFrom,
              view.data.accountsById[_from]?.name ?? '',
              _pickAccount,
            ),
            const SizedBox(width: KansoSpacing.ml),
            tile(
              l10n.fieldDate,
              _date == today
                  ? l10n.todayDate(day.format(_date))
                  : day.format(_date),
              () async {
                final picked = await showDatePickerSheet(
                  context: context,
                  selected: _date,
                  today: today,
                  last: today,
                );
                if (picked != null) setState(() => _date = picked);
              },
            ),
          ],
        ),
        const SizedBox(height: KansoSpacing.ml),
        Text(
          l10n.markPaidNote,
          textAlign: TextAlign.center,
          style: KansoTypography.sub.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: KansoSpacing.xl),
        PrimaryButton(
          label: l10n.buttonConfirmPayment,
          size: KansoButtonSize.compact,
          onPressed: _amount != null && _amount!.isPositive && !_saving
              ? _confirm
              : null,
        ),
        if (widget.occurrence.status == OccurrenceStatus.upcoming)
          QuietButton(
            label: l10n.buttonSkipThisMonth,
            onPressed: () async {
              await ref.read(recurringActionsProvider).skip(widget.occurrence);
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        QuietButton(
          label: l10n.editRecurringLink,
          onPressed: () {
            // Read the router before the sheet closes.
            final router = GoRouter.of(context);
            Navigator.of(context).pop();
            router.push(AppRoutes.recurringItem(r.id));
          },
        ),
      ],
    );
  }
}
