// derived, not designed (DEC-9)

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../icons/kanso_icon_data.dart';
import 'kanso_bottom_sheet.dart';
import 'kanso_buttons.dart';
import 'kanso_chip.dart';
import 'round_icon_button.dart';

/// A month–year picker (goal target date, S19 note: "Goal target date
/// uses a month–year picker"). Returns the first day of the chosen month,
/// or `DateTime(0)` for "No target date".
Future<DateTime?> showMonthPickerSheet({
  required BuildContext context,
  required DateTime? selected,
  required DateTime first,
}) => showKansoSheet<DateTime>(
  context: context,
  builder: (_) => _MonthPicker(selected: selected, first: first),
);

class _MonthPicker extends StatefulWidget {
  const _MonthPicker({required this.selected, required this.first});

  final DateTime? selected;
  final DateTime first;

  @override
  State<_MonthPicker> createState() => _MonthPickerState();
}

class _MonthPickerState extends State<_MonthPicker> {
  late int _year = (widget.selected ?? widget.first).year;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final locale = Localizations.localeOf(context).toString();
    bool allowed(int m) => !DateTime(
      _year,
      m + 1,
    ).isBefore(DateTime(widget.first.year, widget.first.month + 1));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            RoundIconButton(
              icon: KansoIcons.back,
              semanticLabel: l10n.a11yPreviousMonth,
              onTap: _year > widget.first.year
                  ? () => setState(() => _year--)
                  : null,
            ),
            Expanded(
              child: Text(
                '$_year',
                textAlign: TextAlign.center,
                style: KansoTypography.monthLabel.copyWith(
                  color: c.textPrimary,
                ),
              ),
            ),
            RoundIconButton(
              icon: KansoIcons.chevronRight,
              semanticLabel: l10n.a11yNextMonth,
              onTap: () => setState(() => _year++),
            ),
          ],
        ),
        const SizedBox(height: KansoSpacing.l),
        Wrap(
          spacing: KansoSpacing.sm,
          runSpacing: KansoSpacing.sm,
          alignment: WrapAlignment.center,
          children: [
            for (var m = 1; m <= 12; m++)
              KansoChip(
                label: DateFormat.MMM(locale).format(DateTime(_year, m)),
                selected:
                    widget.selected?.year == _year &&
                    widget.selected?.month == m,
                onTap: allowed(m)
                    ? () => Navigator.of(context).pop(DateTime(_year, m))
                    : null,
              ),
          ],
        ),
        const SizedBox(height: KansoSpacing.l),
        QuietButton(
          label: l10n.noTargetDate,
          onPressed: () => Navigator.of(context).pop(DateTime(0)),
        ),
      ],
    );
  }
}
