import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/clock.dart';
import '../../core/icons/icon_library.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/widgets/date_picker_sheet.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_fields.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/month_picker_sheet.dart';
import '../../core/widgets/selectable_row.dart';
import '../../data/data_providers.dart';
import '../../domain/export/export_scope.dart';
import '../reports/export/export_actions.dart';
import 'widgets/settings_parts.dart';

/// "Export my data" (Part B item 7, 25 Nov 2026): what to export
/// (everything / a month / a date range / a week), the format (PDF or
/// CSV), then Share opens the phone's share sheet.
class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key, this.month});

  /// Opened from a report (26 Nov 2026): that month is chosen at first.
  final DateTime? month;

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

enum _Kind { all, month, range, week }

class _ExportScreenState extends ConsumerState<ExportScreen> {
  _Kind _kind = _Kind.month;
  ExportFormat _format = ExportFormat.pdf;
  late DateTime _month = widget.month ?? _today;
  late DateTime _from = DateTime(_today.year, _today.month);
  late DateTime _to = _today;
  late DateTime _weekDay = _today;
  bool _sharing = false;

  DateTime get _today => dateOnlyOf(ref.read(clockProvider).now());

  static DateTime dateOnlyOf(DateTime d) => DateTime(d.year, d.month, d.day);

  ExportScope get _scope => switch (_kind) {
    _Kind.all => const ExportAll(),
    _Kind.month => ExportMonth(_month),
    _Kind.range => ExportRange(_from, _to),
    _Kind.week => ExportWeek(_weekDay),
  };

  String _label(AppLocalizations l10n, String locale) {
    final day = DateFormat('d MMM y', locale);
    return switch (_scope) {
      ExportAll() => l10n.exportAllLabel,
      ExportMonth(:final month) => DateFormat.yMMMM(locale).format(month),
      ExportRange(:final from, :final to) =>
        '${day.format(from)} – ${day.format(to)}',
      ExportWeek(:final monday, :final sunday) =>
        '${day.format(monday)} – ${day.format(sunday)}',
    };
  }

  Future<void> _share(String label) async {
    setState(() => _sharing = true);
    await ref
        .read(exportActionsProvider)
        .share(context, scope: _scope, format: _format, scopeLabel: label);
    if (mounted) setState(() => _sharing = false);
  }

  Future<DateTime?> _pickDay(DateTime selected) => showDatePickerSheet(
    context: context,
    selected: selected,
    today: _today,
    last: _today,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final locale = Localizations.localeOf(context).toString();
    final day = DateFormat('d MMM y', locale);
    final data = ref.watch(budgetDataProvider).value;
    final count = data == null
        ? 0
        : transactionsIn(data.transactions, _scope).length;
    final first = data == null || data.transactions.isEmpty
        ? _today
        : data.transactions
              .map((t) => t.date)
              .reduce((a, b) => a.isBefore(b) ? a : b);
    final label = _label(l10n, locale);

    Widget option(_Kind kind, String title) => SelectableRow(
      title: title,
      selected: _kind == kind,
      onTap: () => setState(() => _kind = kind),
    );

    Widget format(ExportFormat f, String title, String sub) => SelectableRow(
      title: title,
      subtitle: sub,
      selected: _format == f,
      onTap: () => setState(() => _format = f),
    );

    final fields = <Widget>[
      if (_kind == _Kind.month)
        SelectField(
          label: l10n.exportMonthField,
          leading: KansoIcons.calendar,
          value: DateFormat.yMMMM(locale).format(_month),
          onTap: () async {
            final m = await showMonthPickerSheet(
              context: context,
              selected: _month,
              first: first,
            );
            if (m != null) setState(() => _month = m);
          },
        ),
      if (_kind == _Kind.range)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SelectField(
                label: l10n.exportFrom,
                leading: KansoIcons.calendar,
                value: day.format(_from),
                onTap: () async {
                  final d = await _pickDay(_from);
                  if (d != null) setState(() => _from = d);
                },
              ),
            ),
            const SizedBox(width: KansoSpacing.ml),
            Expanded(
              child: SelectField(
                label: l10n.exportTo,
                leading: KansoIcons.calendar,
                value: day.format(_to),
                onTap: () async {
                  final d = await _pickDay(_to);
                  if (d != null) setState(() => _to = d);
                },
              ),
            ),
          ],
        ),
      if (_kind == _Kind.week)
        SelectField(
          label: l10n.exportWeekField,
          leading: KansoIcons.calendar,
          value: label,
          onTap: () async {
            final d = await _pickDay(_weekDay);
            if (d != null) setState(() => _weekDay = d);
          },
        ),
    ];

    return KansoScaffold(
      header: BackHeader(title: l10n.settingsExport),
      bottom: PrimaryButton(
        label: l10n.buttonShare,
        icon: iconNamed('lucide:share-2'),
        onPressed: count == 0 || _sharing ? null : () => _share(label),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionLabel(l10n.exportWhat),
          // Option rows as in the pickers (Language…): spaced, own card.
          for (final (i, (kind, title)) in [
            (_Kind.all, l10n.exportAll),
            (_Kind.month, l10n.exportMonth),
            (_Kind.range, l10n.exportRange),
            (_Kind.week, l10n.exportWeek),
          ].indexed) ...[
            if (i > 0) const SizedBox(height: KansoSpacing.sm),
            option(kind, title),
          ],
          if (fields.isNotEmpty) ...[
            const SizedBox(height: KansoSpacing.l),
            ...fields,
          ],
          SectionLabel(l10n.exportFormat),
          format(ExportFormat.pdf, 'PDF', l10n.exportPdfSub),
          const SizedBox(height: KansoSpacing.sm),
          format(ExportFormat.csv, 'CSV', l10n.exportCsvSub),
          const SizedBox(height: KansoSpacing.l),
          Text(
            count == 0 ? l10n.toastExportEmpty : l10n.transactionsCount(count),
            textAlign: TextAlign.center,
            style: KansoTypography.sub.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}
