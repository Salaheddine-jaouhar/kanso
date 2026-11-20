// derived, not designed (DEC-9) — S71 Settings pickers.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/haptics.dart';
import '../../app/app_preferences.dart';
import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/widgets/day_grid.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_bottom_sheet.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_fields.dart';
import '../../core/widgets/kanso_notes.dart';
import '../../core/widgets/selectable_row.dart';
import '../../core/widgets/toggle_row.dart';
import '../../data/data_providers.dart';
import '../../data/repositories/settings_repository.dart';
import 'settings_actions.dart';

/// Currency: Turkish lira only, with "More currencies later."
Future<void> showCurrencySheet(BuildContext context) => showKansoSheet<void>(
  context: context,
  builder: (sheet) {
    final l10n = AppLocalizations.of(sheet);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(title: l10n.settingsCurrency),
        SelectableRow(
          title: l10n.currencyTry,
          selected: true,
          onTap: () => Navigator.of(sheet).pop(),
        ),
        const SizedBox(height: KansoSpacing.ml),
        Text(
          l10n.currencyLater,
          textAlign: TextAlign.center,
          style: KansoTypography.helper.copyWith(
            color: sheet.kanso.colors.textSecondary,
          ),
        ),
      ],
    );
  },
);

/// Month starts on: the 1–31 grid. Saved on tap; applies from the next
/// period (O-8).
Future<void> showMonthStartSheet(BuildContext context, int? current) =>
    showKansoSheet<void>(
      context: context,
      builder: (sheet) => Consumer(
        builder: (sheet, ref, _) {
          final l10n = AppLocalizations.of(sheet);
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SheetTitle(title: l10n.monthStartsOn),
              DayGrid(
                selected: current,
                onSelected: (day) async {
                  await ref.read(settingsActionsProvider).setMonthStartDay(day);
                  if (sheet.mounted) Navigator.of(sheet).pop();
                },
              ),
              const SizedBox(height: KansoSpacing.l),
              KansoNote(
                text:
                    '${l10n.monthStartShorterNote} '
                    '${l10n.monthStartNextPeriod}',
              ),
            ],
          );
        },
      ),
    );

/// Language: English · Türkçe · Use phone language. The app changes
/// language at once (DEC-15).
Future<void> showLanguageSheet(BuildContext context) => showKansoSheet<void>(
  context: context,
  builder: (sheet) => Consumer(
    builder: (sheet, ref, _) {
      final l10n = AppLocalizations.of(sheet);
      final current = ref.watch(localeProvider)?.languageCode;
      Widget row(String title, String? code) => SelectableRow(
        title: title,
        selected: current == code,
        onTap: () async {
          Navigator.of(sheet).pop();
          await ref
              .read(localeProvider.notifier)
              .select(code == null ? null : Locale(code));
        },
      );
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetTitle(title: l10n.settingsLanguage),
          row(l10n.languageEnglish, 'en'),
          const SizedBox(height: KansoSpacing.sm),
          row(l10n.languageTurkish, 'tr'),
          const SizedBox(height: KansoSpacing.sm),
          row(l10n.languagePhone, null),
        ],
      );
    },
  ),
);

/// Your name: a text field and Save (DEC-D). Empty = no name.
Future<void> showNameSheet(BuildContext context, String? current) =>
    showKansoSheet<void>(
      context: context,
      builder: (_) => _NameSheet(current: current),
    );

class _NameSheet extends ConsumerStatefulWidget {
  const _NameSheet({required this.current});

  final String? current;

  @override
  ConsumerState<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends ConsumerState<_NameSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.current ?? '',
  );

  /// Same limit as the setup field (S03).
  static const int _maxLength = 30;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await ref.read(settingsActionsProvider).setName(_name.text);
    await KansoHaptics.saved();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(title: l10n.fieldYourName),
        KansoTextField(
          controller: _name,
          autofocus: true,
          maxLength: _maxLength,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: KansoSpacing.xxl),
        PrimaryButton(
          label: l10n.buttonSave,
          size: KansoButtonSize.sheet,
          onPressed: _save,
        ),
      ],
    );
  }
}

/// Reminders (display-only, DEC-10, M9-REMINDERS): one toggle that is
/// remembered, nothing is ever scheduled.
Future<void> showRemindersSheet(BuildContext context) => showKansoSheet<void>(
  context: context,
  builder: (sheet) => Consumer(
    builder: (sheet, ref, _) {
      final l10n = AppLocalizations.of(sheet);
      final on =
          ref
              .watch(settingsProvider)
              .value
              ?.flag(SettingKeys.remindersDisplay) ??
          false;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetTitle(title: l10n.settingsReminders),
          GlassCard(
            padding: const EdgeInsets.symmetric(
              horizontal: KansoSpacing.cardPadding,
            ),
            child: ToggleRow(
              title: l10n.remindersToggle,
              value: on,
              inCard: false,
              onChanged: (v) => ref
                  .read(settingsActionsProvider)
                  .setFlag(SettingKeys.remindersDisplay, v),
            ),
          ),
        ],
      );
    },
  ),
);
