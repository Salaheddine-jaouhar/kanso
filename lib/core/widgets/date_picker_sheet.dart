// derived, not designed (DEC-9)

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../dates/period_math.dart';
import '../icons/kanso_icon_data.dart';
import 'kanso_bottom_sheet.dart';
import 'kanso_buttons.dart';
import 'pressable.dart';
import 'round_icon_button.dart';

/// S19 Date picker: a month grid with Fraunces month title, previous /
/// next buttons, selected day as a 40-px primary circle, today with an
/// accent ring, and "Today" / "Done" (SCREEN_SPECIFICATIONS Part B).
///
/// [last] is the latest day allowed (transactions: today).
Future<DateTime?> showDatePickerSheet({
  required BuildContext context,
  required DateTime selected,
  required DateTime today,
  DateTime? last,
}) => showKansoSheet<DateTime>(
  context: context,
  builder: (_) => _DatePicker(
    selected: dateOnly(selected),
    today: dateOnly(today),
    last: last == null ? null : dateOnly(last),
  ),
);

class _DatePicker extends StatefulWidget {
  const _DatePicker({required this.selected, required this.today, this.last});

  final DateTime selected;
  final DateTime today;
  final DateTime? last;

  @override
  State<_DatePicker> createState() => _DatePickerState();
}

class _DatePickerState extends State<_DatePicker> {
  late DateTime _selected = widget.selected;
  late DateTime _month = DateTime(_selected.year, _selected.month);

  static const double _cell = 40;
  static const double _todayRing = 1.5;

  bool _allowed(DateTime d) => widget.last == null || !d.isAfter(widget.last!);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final locale = Localizations.localeOf(context).toString();
    final firstWeekday = DateTime(_month.year, _month.month).weekday; // 1 = Mon
    final days = daysInMonth(_month.year, _month.month);
    final nextMonth = DateTime(_month.year, _month.month + 1);
    final canGoNext = _allowed(nextMonth);
    // Weekday initials starting Monday, in the UI language.
    final weekdays = [
      for (var i = 0; i < 7; i++)
        DateFormat.E(locale)
            .format(DateTime(2024, 1, 1 + i)), // 1 Jan 2024 = Mon
    ];

    Widget dayCell(int day) {
      final d = DateTime(_month.year, _month.month, day);
      final selected = d == _selected;
      final isToday = d == widget.today;
      final allowed = _allowed(d);
      return Pressable(
        selected: selected,
        semanticLabel: DateFormat.yMMMMd(locale).format(d),
        onTap: allowed
            ? () {
                HapticFeedback.selectionClick();
                setState(() => _selected = d);
              }
            : null,
        child: Center(
          child: AnimatedContainer(
            duration: context.motion.fast,
            curve: KansoMotion.standard,
            width: _cell,
            height: _cell,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? c.primary : null,
              border: isToday && !selected
                  ? Border.all(color: c.accent, width: _todayRing)
                  : null,
            ),
            child: Text(
              '$day',
              style: KansoTypography.bodyRegular.copyWith(
                color: selected
                    ? c.onPrimary
                    : allowed
                    ? c.textPrimary
                    : c.textSecondary.withValues(alpha: .4),
              ),
            ),
          ),
        ),
      );
    }

    final cells = <Widget>[
      for (var i = 1; i < firstWeekday; i++) const SizedBox.shrink(),
      for (var d = 1; d <= days; d++) dayCell(d),
    ];
    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += 7) {
      final week = cells.sublist(
        i,
        i + 7 > cells.length ? cells.length : i + 7,
      );
      rows.add(
        SizedBox(
          height: _cell + KansoSpacing.xs,
          child: Row(
            children: [
              for (var j = 0; j < 7; j++)
                Expanded(child: j < week.length ? week[j] : const SizedBox()),
            ],
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            RoundIconButton(
              icon: KansoIcons.back,
              semanticLabel: l10n.a11yPreviousMonth,
              onTap: () => setState(
                () => _month = DateTime(_month.year, _month.month - 1),
              ),
            ),
            Expanded(
              child: Text(
                DateFormat.yMMMM(locale).format(_month),
                textAlign: TextAlign.center,
                style: KansoTypography.monthLabel.copyWith(
                  color: c.textPrimary,
                ),
              ),
            ),
            RoundIconButton(
              icon: KansoIcons.chevronRight,
              semanticLabel: l10n.a11yNextMonth,
              onTap: canGoNext
                  ? () => setState(() => _month = nextMonth)
                  : null,
            ),
          ],
        ),
        const SizedBox(height: KansoSpacing.l),
        Row(
          children: [
            for (final w in weekdays)
              Expanded(
                child: Text(
                  w,
                  textAlign: TextAlign.center,
                  style: KansoTypography.sub.copyWith(color: c.textSecondary),
                ),
              ),
          ],
        ),
        const SizedBox(height: KansoSpacing.sm),
        ...rows,
        const SizedBox(height: KansoSpacing.l),
        Row(
          children: [
            Expanded(
              child: QuietButton(
                label: l10n.buttonToday,
                onPressed: () => setState(() {
                  _selected = widget.today;
                  _month = DateTime(widget.today.year, widget.today.month);
                }),
              ),
            ),
            const SizedBox(width: KansoSpacing.sm),
            Expanded(
              child: PrimaryButton(
                label: l10n.buttonDone,
                size: KansoButtonSize.sheet,
                onPressed: () => Navigator.of(context).pop(_selected),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
