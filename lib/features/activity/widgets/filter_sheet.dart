import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../app/theme/kanso_theme.dart';
import '../../../app/theme/kanso_typography.dart';
import '../../../core/clock.dart';
import '../../../core/dates/period_math.dart';
import '../../../core/icons/kanso_icon_data.dart';
import '../../../core/locale_case.dart';
import '../../../core/widgets/date_picker_sheet.dart';
import '../../../core/widgets/kanso_bottom_sheet.dart';
import '../../../core/widgets/kanso_buttons.dart';
import '../../../core/widgets/kanso_chip.dart';
import '../../../core/widgets/kanso_fields.dart';
import '../../../core/widgets/toggle_row.dart';
import '../../../data/data_providers.dart';
import '../../../domain/models/account.dart';
import '../../../domain/models/category.dart';
import '../activity_filter.dart';
import '../activity_providers.dart';

/// S30 Filter sheet [DESIGN: ActivityFilter]: type, period, categories,
/// accounts, wallet switch; "Show N results" counts live; "Reset" clears.
Future<void> showFilterSheet(BuildContext context) => showKansoSheet<void>(
  context: context,
  builder: (_) => const _FilterSheet(),
);

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet();

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  // Edited here; applied with the button.
  late ActivityFilter _f = ref.read(activityFilterProvider);

  Set<String> _toggle(Set<String> set, String id) =>
      set.contains(id) ? ({...set}..remove(id)) : {...set, id};

  Future<void> _customDate({required bool start}) async {
    final today = dateOnly(ref.read(clockProvider).now());
    final current = _f.customRange ?? PeriodRange(today, today);
    final picked = await showDatePickerSheet(
      context: context,
      selected: start ? current.start : current.end,
      today: today,
      last: today,
    );
    if (picked == null) return;
    var from = start ? picked : current.start;
    var to = start ? current.end : picked;
    if (to.isBefore(from)) (from, to) = (to, from);
    setState(() => _f = _f.copyWith(customRange: PeriodRange(from, to)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final locale = Localizations.localeOf(context).toString();
    final count = ref.watch(activityCountProvider(_f));
    final accounts = [
      for (final a in ref.watch(accountsProvider).value ?? <Account>[])
        if (!a.isDeleted && a.type != AccountType.other) a,
    ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final wallets = [
      for (final a in accounts)
        if (a.type == AccountType.wallet) a,
    ];
    final categories = [
      for (final cat in ref.watch(categoriesProvider).value ?? <Category>[])
        if (cat.isMain && !cat.isDeleted && cat.type == CategoryType.expense)
          cat,
    ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    Widget section(String title, List<Widget> chips) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            top: KansoSpacing.l,
            bottom: KansoSpacing.sm,
          ),
          child: Text(
            title.toUpperCaseFor(context),
            style: KansoTypography.overline.copyWith(color: c.textSecondary),
          ),
        ),
        Wrap(
          spacing: KansoSpacing.sm,
          runSpacing: KansoSpacing.sm,
          children: chips,
        ),
      ],
    );

    final today = dateOnly(ref.watch(clockProvider).now());
    final custom = _f.customRange;
    final day = DateFormat('d MMM y', locale);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(
          title: l10n.filterTitle,
          trailing: QuietButton(
            label: l10n.buttonReset,
            onPressed: () =>
                setState(() => _f = ActivityFilter(search: _f.search)),
          ),
        ),
        section(l10n.sectionType, [
          for (final (type, label) in [
            (TypeFilter.all, l10n.typeAll),
            (TypeFilter.expense, l10n.typeExpense),
            (TypeFilter.income, l10n.typeIncome),
            (TypeFilter.transfer, l10n.typeTransfer),
          ])
            KansoChip(
              label: label,
              selected: _f.type == type,
              onTap: () => setState(() => _f = _f.copyWith(type: type)),
            ),
        ]),
        section(l10n.sectionPeriod, [
          for (final (p, label) in [
            (PeriodFilter.thisMonth, l10n.periodThisMonth),
            (PeriodFilter.lastMonth, l10n.periodLastMonth),
            (PeriodFilter.threeMonths, l10n.periodThreeMonths),
            (PeriodFilter.custom, l10n.periodCustom),
          ])
            KansoChip(
              label: label,
              selected: _f.period == p,
              onTap: () => setState(
                () => _f = switch (p) {
                  PeriodFilter.thisMonth => _f.copyWith(
                    monthOffset: 0,
                    threeMonths: false,
                    clearCustom: true,
                  ),
                  PeriodFilter.lastMonth => _f.copyWith(
                    monthOffset: -1,
                    threeMonths: false,
                    clearCustom: true,
                  ),
                  PeriodFilter.threeMonths => _f.copyWith(
                    monthOffset: 0,
                    threeMonths: true,
                    clearCustom: true,
                  ),
                  PeriodFilter.custom => _f.copyWith(
                    customRange: PeriodRange(
                      DateTime(today.year, today.month),
                      today,
                    ),
                  ),
                },
              ),
            ),
        ]),
        if (custom != null) ...[
          const SizedBox(height: KansoSpacing.ml),
          Row(
            children: [
              Expanded(
                child: SelectField(
                  label: l10n.rangeFrom,
                  leading: KansoIcons.calendar,
                  value: day.format(custom.start),
                  onTap: () => _customDate(start: true),
                ),
              ),
              const SizedBox(width: KansoSpacing.ml),
              Expanded(
                child: SelectField(
                  label: l10n.rangeTo,
                  leading: KansoIcons.calendar,
                  value: day.format(custom.end),
                  onTap: () => _customDate(start: false),
                ),
              ),
            ],
          ),
        ],
        section(l10n.fieldCategory, [
          for (final cat in categories)
            KansoChip(
              label: cat.name,
              selected: _f.categories.contains(cat.id),
              onTap: () => setState(
                () => _f = _f.copyWith(
                  categories: _toggle(_f.categories, cat.id),
                ),
              ),
            ),
          KansoChip(
            label: l10n.chipFixedBills,
            selected: _f.categories.contains(ActivityFilter.fixedBillsKey),
            onTap: () => setState(
              () => _f = _f.copyWith(
                categories: _toggle(
                  _f.categories,
                  ActivityFilter.fixedBillsKey,
                ),
              ),
            ),
          ),
        ]),
        section(l10n.fieldAccount, [
          for (final a in accounts)
            KansoChip(
              label: a.name,
              selected: _f.accounts.contains(a.id),
              onTap: () => setState(
                () => _f = _f.copyWith(accounts: _toggle(_f.accounts, a.id)),
              ),
            ),
        ]),
        if (wallets.isNotEmpty) ...[
          const SizedBox(height: KansoSpacing.l),
          ToggleRow(
            title: l10n.includeWallets,
            subtitle: l10n.includeWalletsSub(wallets.first.name),
            value: _f.includeWallets,
            onChanged: (v) =>
                setState(() => _f = _f.copyWith(includeWallets: v)),
          ),
        ],
        const SizedBox(height: KansoSpacing.xxl),
        PrimaryButton(
          label: l10n.showResults(count),
          size: KansoButtonSize.compact,
          onPressed: () {
            ref.read(activityFilterProvider.notifier).set(_f);
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}
