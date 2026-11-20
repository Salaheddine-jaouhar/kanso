import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/clock.dart';
import '../../core/dates/period_math.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/locale_case.dart';
import '../../core/widgets/date_picker_sheet.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_bottom_sheet.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_chip.dart';
import '../../core/widgets/kanso_fields.dart';
import '../../core/widgets/kanso_toast.dart';
import '../../core/widgets/toggle_row.dart';
import '../../data/data_providers.dart';
import '../../domain/budget/reports.dart';
import '../../domain/models/budget_period.dart';
import 'export/export_actions.dart';

enum _Format { pdf, csv }

enum _Period { thisMonth, lastSix, custom }

/// S69 Export sheet [DESIGN: ExportReport]. CSV (Excel) really writes a
/// file into Downloads/Kanso (M9-EXPORT, 20 Nov 2026); PDF stays
/// display-only and shows "Available in a later version" (DEC-10).
Future<void> showExportSheet(
  BuildContext context, {
  required BudgetPeriod period,
}) => showKansoSheet<void>(
  context: context,
  builder: (_) => _ExportSheet(period: period),
);

class _ExportSheet extends ConsumerStatefulWidget {
  const _ExportSheet({required this.period});

  /// The month Reports shows: "This month" means this period.
  final BudgetPeriod period;

  @override
  ConsumerState<_ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends ConsumerState<_ExportSheet> {
  _Format _format = _Format.pdf;
  _Period _period = _Period.thisMonth;
  bool _wallets = true;
  bool _busy = false;

  /// Custom: first and last day, inclusive (like the Activity filter).
  late PeriodRange _custom = PeriodRange(
    widget.period.range.start,
    _lastShownDay(),
  );

  DateTime _today() => dateOnly(ref.read(clockProvider).now());

  DateTime _lastShownDay() {
    final last = widget.period.range.lastDay;
    final today = _today();
    return last.isAfter(today) ? today : last;
  }

  /// The days to export (end exclusive).
  PeriodRange _range() {
    switch (_period) {
      case _Period.thisMonth:
        return widget.period.range;
      case _Period.lastSix:
        final periods = ref.read(periodsProvider).value ?? [widget.period];
        final i = periods.indexWhere((p) => p.id == widget.period.id);
        final six = i < 0 ? [widget.period] : lastSixPeriods(periods, i);
        return PeriodRange(six.first.range.start, widget.period.range.end);
      case _Period.custom:
        return PeriodRange(_custom.start, addDays(_custom.end, 1));
    }
  }

  Future<void> _pickDay({required bool start}) async {
    final picked = await showDatePickerSheet(
      context: context,
      selected: start ? _custom.start : _custom.end,
      today: _today(),
      last: _today(),
    );
    if (picked == null) return;
    var from = start ? picked : _custom.start;
    var to = start ? _custom.end : picked;
    if (to.isBefore(from)) (from, to) = (to, from);
    setState(() => _custom = PeriodRange(from, to));
  }

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context);
    if (_format == _Format.pdf) {
      KansoToast.show(context, l10n.toastLaterVersion, aboveBar: false);
      return;
    }
    setState(() => _busy = true);
    final saved = await ref
        .read(exportActionsProvider)
        .exportCsv(context, range: _range(), includeWallets: _wallets);
    if (!mounted) return;
    setState(() => _busy = false);
    if (saved) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final locale = Localizations.localeOf(context).toString();
    final day = DateFormat('d MMM y', locale);

    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(
        top: KansoSpacing.xl,
        bottom: KansoSpacing.sm,
      ),
      child: Text(
        title.toUpperCaseFor(context),
        style: KansoTypography.overline.copyWith(color: c.textSecondary),
      ),
    );

    Widget pills<T>(List<(T, String)> items, T selected, void Function(T) on) =>
        Row(
          children: [
            for (final (i, (value, label)) in items.indexed) ...[
              if (i > 0) const SizedBox(width: KansoSpacing.m),
              Expanded(
                child: KansoChip(
                  label: label,
                  expand: true,
                  selected: value == selected,
                  onTap: () => setState(() => on(value)),
                ),
              ),
            ],
          ],
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(title: l10n.exportTitle),
        section(l10n.exportFormat),
        pills(
          [(_Format.pdf, l10n.exportPdf), (_Format.csv, l10n.exportCsv)],
          _format,
          (v) => _format = v,
        ),
        section(l10n.sectionPeriod),
        pills(
          [
            (_Period.thisMonth, l10n.periodThisMonth),
            (_Period.lastSix, l10n.lastSixMonths),
            (_Period.custom, l10n.periodCustom),
          ],
          _period,
          (v) => _period = v,
        ),
        if (_period == _Period.custom) ...[
          const SizedBox(height: KansoSpacing.ml),
          Row(
            children: [
              Expanded(
                child: SelectField(
                  label: l10n.rangeFrom,
                  leading: KansoIcons.calendar,
                  value: day.format(_custom.start),
                  onTap: () => _pickDay(start: true),
                ),
              ),
              const SizedBox(width: KansoSpacing.ml),
              Expanded(
                child: SelectField(
                  label: l10n.rangeTo,
                  leading: KansoIcons.calendar,
                  value: day.format(_custom.end),
                  onTap: () => _pickDay(start: false),
                ),
              ),
            ],
          ),
        ],
        section(l10n.exportInclude),
        GlassCard(
          padding: const EdgeInsets.symmetric(
            horizontal: KansoSpacing.cardPadding,
          ),
          child: ToggleRow(
            title: l10n.exportWalletTransactions,
            value: _wallets,
            inCard: false,
            onChanged: (v) => setState(() => _wallets = v),
          ),
        ),
        const SizedBox(height: KansoSpacing.xxl),
        PrimaryButton(
          label: _format == _Format.pdf
              ? l10n.buttonExportPdf
              : l10n.buttonExportCsv,
          size: KansoButtonSize.sheet,
          onPressed: _busy ? null : _export,
        ),
      ],
    );
  }
}
