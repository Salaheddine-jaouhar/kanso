import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../core/haptics.dart';
import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_palette.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/money/money.dart';
import '../../core/widgets/amount_field.dart';
import '../../core/widgets/amount_input.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/confirm_sheet.dart';
import '../../core/widgets/day_grid.dart';
import '../../core/widgets/kanso_bottom_sheet.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_chip.dart';
import '../../core/widgets/kanso_fields.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_notes.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/round_icon_button.dart';
import '../../core/widgets/selectable_row.dart';
import '../../core/widgets/toggle_row.dart';
import '../../domain/models/account.dart';
import '../../domain/models/category.dart';
import '../../domain/models/recurring.dart';
import '../dashboard/dashboard_providers.dart';
import 'mark_paid_sheet.dart';
import 'recurring_actions.dart';
import '../../core/icons/icon_library.dart';

/// S51 New recurring and S52 Edit recurring [DESIGN: NewRecurring].
/// Weekly asks for a weekday, Yearly for a month and day [DERIVED].
class RecurringFormScreen extends ConsumerStatefulWidget {
  const RecurringFormScreen({super.key, this.editId});

  final String? editId;

  @override
  ConsumerState<RecurringFormScreen> createState() => _RecurringFormState();
}

class _RecurringFormState extends ConsumerState<RecurringFormScreen> {
  static const int _nameMax = 30;

  late final Recurring? _original = widget.editId == null
      ? null
      : ref
            .read(dashboardProvider)
            ?.data
            .recurring
            .where((r) => r.id == widget.editId)
            .firstOrNull;
  late final TextEditingController _name = TextEditingController(
    text: _original?.name ?? '',
  );
  late Money? _amount = _original?.amount;
  late RepeatEvery _repeat = _original?.repeat ?? RepeatEvery.monthly;
  late int? _day = _original?.dayOfMonth;
  late int? _weekday = _original?.weekday;
  late int? _month = _original?.monthOfYear;
  late String? _category = _original?.categoryId;
  late String _from = _original?.paidFromAccountId ?? Account.mainId;
  late bool _remind = _original?.remind ?? true;
  bool _saving = false;

  bool get _isEdit => _original != null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _valid =>
      _name.text.trim().isNotEmpty &&
      _amount != null &&
      _amount!.isPositive &&
      _category != null &&
      switch (_repeat) {
        RepeatEvery.monthly => _day != null,
        RepeatEvery.weekly => _weekday != null,
        RepeatEvery.yearly => _day != null && _month != null,
      };

  Future<void> _save(DashboardView view) async {
    setState(() => _saving = true);
    final r = Recurring(
      id: _original?.id ?? const Uuid().v4(),
      name: _name.text.trim(),
      amount: _amount!,
      repeat: _repeat,
      dayOfMonth: _repeat == RepeatEvery.weekly ? null : _day,
      weekday: _repeat == RepeatEvery.weekly ? _weekday : null,
      monthOfYear: _repeat == RepeatEvery.yearly ? _month : null,
      categoryId: _category!,
      paidFromAccountId: _from,
      remind: _remind,
      debtId: _original?.debtId,
      startDate: _original?.startDate ?? view.period.range.start,
    );
    final actions = ref.read(recurringActionsProvider);
    if (_isEdit) {
      await actions.update(r, view.period);
    } else {
      await actions.create(r, view.period);
    }
    await KansoHaptics.saved();
    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    final ok = await showKansoSheet<bool>(
      context: context,
      builder: (sheet) {
        final l10n = AppLocalizations.of(sheet);
        return ConfirmSheet(
          title: l10n.deleteCategoryTitle(_original!.name),
          message: l10n.deleteRecurringPaymentMessage,
          actions: [
            DangerButton(
              label: l10n.buttonDeleteRecurring,
              filled: true,
              onPressed: () => Navigator.of(sheet).pop(true),
            ),
            SecondaryButton(
              label: l10n.buttonKeepIt,
              onPressed: () => Navigator.of(sheet).pop(false),
            ),
          ],
        );
      },
    );
    if (ok != true) return;
    await ref.read(recurringActionsProvider).delete(_original!.id);
    if (mounted) context.pop();
  }

  Future<T?> _pick<T>(
    String title,
    List<(T, String, Widget?)> options,
    T? now,
  ) => showKansoSheet<T>(
    context: context,
    builder: (sheet) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(title: title),
        for (final (value, label, leading) in options)
          Padding(
            padding: const EdgeInsets.only(bottom: KansoSpacing.xs),
            child: SelectableRow(
              leading: leading,
              title: label,
              selected: value == now,
              onTap: () => Navigator.of(sheet).pop(value),
            ),
          ),
      ],
    ),
  );

  Future<void> _pickDay() async {
    final day = await showKansoSheet<int>(
      context: context,
      builder: (sheet) {
        final l10n = AppLocalizations.of(sheet);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetTitle(title: l10n.dayOfTheMonth),
            DayGrid(
              selected: _day,
              onSelected: (d) => Navigator.of(sheet).pop(d),
            ),
            const SizedBox(height: KansoSpacing.l),
            KansoNote(text: l10n.monthStartShorterNote),
          ],
        );
      },
    );
    if (day != null) setState(() => _day = day);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(dashboardProvider);
    final header = KansoHeader(
      title: _isEdit ? l10n.screenEditRecurring : l10n.screenNewRecurring,
      leading: RoundIconButton(
        icon: KansoIcons.back,
        semanticLabel: l10n.a11yBack,
        onTap: () => context.pop(),
      ),
    );
    if (view == null) {
      return KansoScaffold(header: header, body: const SizedBox.shrink());
    }
    final data = view.data;
    final locale = Localizations.localeOf(context).toString();
    final category = data.categoriesById[_category];
    final parent = data.categoriesById[category?.parentId];
    final categoryLabel = category == null
        ? null
        : parent == null
        ? category.name
        : '${parent.name} · ${category.name}';

    // Expense categories: each main one followed by its subcategories.
    final mains = [
      for (final c in data.categories)
        if (c.type == CategoryType.expense &&
            c.isMain &&
            !c.isDeleted &&
            !c.isUncategorized)
          c,
    ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final categoryOptions = <(String, String, Widget?)>[
      for (final m in mains) ...[
        (
          m.id,
          m.name,
          CategoryIcon(
            icon: iconNamed(m.icon) ?? KansoIcons.otherDots,
            color: KansoPalette.byKey(m.colorKey),
          ),
        ),
        for (final s in data.categories)
          if (s.parentId == m.id && !s.isDeleted)
            (s.id, '${m.name} · ${s.name}', null),
      ],
    ];
    final weekdayNames = [
      for (var i = 1; i <= 7; i++)
        DateFormat.EEEE(locale)
            .format(DateTime(2024, 1, i)), // 1 Jan 2024 = Mon
    ];
    final monthNames = [
      for (var m = 1; m <= 12; m++)
        DateFormat.MMMM(locale).format(DateTime(2024, m)),
    ];

    return KansoScaffold(
      header: header,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(
            label: _isEdit ? l10n.buttonSaveChanges : l10n.buttonSaveRecurring,
            size: KansoButtonSize.compact,
            onPressed: _valid && !_saving ? () => _save(view) : null,
          ),
          if (_isEdit) ...[
            const SizedBox(height: KansoSpacing.sm),
            DangerButton(label: l10n.buttonDeleteRecurring, onPressed: _delete),
          ],
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KansoTextField(
            label: l10n.fieldName,
            controller: _name,
            maxLength: _nameMax,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: KansoSpacing.l),
          FieldLabel(text: l10n.fieldAmount),
          AmountInput(
            initial: _amount,
            size: AmountFieldSize.large,
            clearLabel: l10n.a11yClearAmount,
            onChanged: (v) => setState(() => _amount = v),
          ),
          const SizedBox(height: KansoSpacing.l),
          FieldLabel(text: l10n.fieldRepeats),
          Row(
            children: [
              for (final (i, r) in RepeatEvery.values.indexed) ...[
                if (i > 0) const SizedBox(width: KansoSpacing.sm),
                Expanded(
                  child: KansoChip(
                    label: repeatLabel(l10n, r),
                    compact: true,
                    selected: _repeat == r,
                    onTap: () => setState(() => _repeat = r),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: KansoSpacing.l),
          if (_repeat == RepeatEvery.weekly)
            SelectField(
              label: l10n.fieldWeekday,
              value: _weekday == null ? null : weekdayNames[_weekday! - 1],
              placeholder: l10n.fieldWeekday,
              chevronDown: true,
              onTap: () async {
                final w = await _pick<int>(l10n.fieldWeekday, [
                  for (var i = 1; i <= 7; i++) (i, weekdayNames[i - 1], null),
                ], _weekday);
                if (w != null) setState(() => _weekday = w);
              },
            )
          else ...[
            if (_repeat == RepeatEvery.yearly) ...[
              SelectField(
                label: l10n.fieldMonthOfYear,
                value: _month == null ? null : monthNames[_month! - 1],
                placeholder: l10n.fieldMonthOfYear,
                chevronDown: true,
                onTap: () async {
                  final m = await _pick<int>(l10n.fieldMonthOfYear, [
                    for (var i = 1; i <= 12; i++) (i, monthNames[i - 1], null),
                  ], _month);
                  if (m != null) setState(() => _month = m);
                },
              ),
              const SizedBox(height: KansoSpacing.l),
            ],
            SelectField(
              label: l10n.dayOfTheMonth,
              value: _day?.toString(),
              placeholder: l10n.dayOfTheMonth,
              chevronDown: true,
              onTap: _pickDay,
            ),
          ],
          const SizedBox(height: KansoSpacing.l),
          SelectField(
            label: l10n.fieldCategory,
            value: categoryLabel,
            placeholder: l10n.fieldCategory,
            chevronDown: true,
            onTap: () async {
              final id = await _pick<String>(
                l10n.fieldCategory,
                categoryOptions,
                _category,
              );
              if (id != null) setState(() => _category = id);
            },
          ),
          const SizedBox(height: KansoSpacing.l),
          // Main bank or Cash only (O-3).
          SelectField(
            label: l10n.paidFrom,
            value: data.accountsById[_from]?.name,
            chevronDown: true,
            onTap: () async {
              final id = await _pick<String>(l10n.paidFrom, [
                for (final id in [Account.mainId, Account.cashId])
                  if (data.accountsById[id] case final a?) (a.id, a.name, null),
              ], _from);
              if (id != null) setState(() => _from = id);
            },
          ),
          const SizedBox(height: KansoSpacing.l),
          // Display-only (DEC-10): the switch is remembered, nothing more.
          ToggleRow(
            title: l10n.remindMe,
            subtitle: l10n.remindMeSub,
            value: _remind,
            onChanged: (v) => setState(() => _remind = v),
          ),
          const SizedBox(height: KansoSpacing.l),
          KansoNote(text: l10n.recurringNote),
        ],
      ),
    );
  }
}
