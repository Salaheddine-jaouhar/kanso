import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_palette.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/clock.dart';
import '../../core/dates/period_math.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_notes.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/kanso_toast.dart';
import '../../data/data_providers.dart';
import '../../data/repositories/settings_repository.dart';
import 'settings_actions.dart';
import 'widgets/settings_parts.dart';

/// S72 / S73 Backup [DESIGN: Backup, BackupNone] — display-only (DEC-10).
///
/// No backup can exist in this version, so real mode always shows "Never"
/// (S73). The demo shows the designed "has backup" state (S72) from its
/// settings. Toggles remember their value; "Save to", "Back up now" and
/// "Restore from a file" show "Available in a later version".
class BackupScreen extends ConsumerWidget {
  const BackupScreen({super.key});

  static const double _summaryIcon = 56;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final s = ref.watch(settingsProvider).value ?? const {};
    final count = ref.watch(budgetDataProvider).value?.transactions.length;
    final actions = ref.read(settingsActionsProvider);
    final last = DateTime.tryParse(s[SettingKeys.backupLastDisplay] ?? '');
    final today = dateOnly(ref.watch(clockProvider).now());
    final locale = Localizations.localeOf(context).toString();
    void later() =>
        KansoToast.show(context, l10n.toastLaterVersion, aboveBar: false);
    final weekly = s.flag(SettingKeys.backupWeeklyDisplay);

    return KansoScaffold(
      header: KansoHeader(title: l10n.screenBackup),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(
            label: l10n.buttonBackUpNow,
            icon: KansoIcons.upArrow,
            interLabel: true,
            size: KansoButtonSize.sheet,
            onPressed: later,
          ),
          const SizedBox(height: KansoSpacing.ml),
          SecondaryButton(
            label: l10n.buttonRestoreFile,
            icon: KansoIcons.download,
            onPressed: later,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassCard(
            radius: KansoRadii.hero,
            padding: const EdgeInsets.all(KansoSpacing.heroPadding),
            child: Column(
              children: [
                CategoryIcon(
                  icon: last == null ? KansoIcons.fileExport : KansoIcons.cloud,
                  style: last == null
                      ? CategoryIconStyle.tinted
                      : CategoryIconStyle.neutral,
                  color: last == null ? KansoPalette.copper : null,
                  size: _summaryIcon,
                ),
                const SizedBox(height: KansoSpacing.ml),
                Text(
                  last == null ? l10n.backupNoneLabel : l10n.backupLastLabel,
                  style: KansoTypography.helper.copyWith(
                    color: c.textSecondary,
                  ),
                ),
                const SizedBox(height: KansoSpacing.xs),
                Text(
                  last == null
                      ? l10n.backupNever
                      : dateOnly(last) == today
                      ? l10n.backupTodayAt(DateFormat.Hm(locale).format(last))
                      : DateFormat('d MMM, HH:mm', locale).format(last),
                  textAlign: TextAlign.center,
                  style: KansoTypography.titleScan.copyWith(
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: KansoSpacing.xs),
                Text(
                  last == null
                      ? l10n.backupOnlyHere
                      : l10n.backupSizeCount(
                          s[SettingKeys.backupSizeDisplay] ?? '',
                          count ?? 0,
                        ),
                  textAlign: TextAlign.center,
                  style: KansoTypography.bodyRegular.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (last == null) ...[
            const SizedBox(height: KansoSpacing.blockGap),
            KansoNote(text: l10n.backupWarning, kind: NoteKind.warning),
          ],
          SectionLabel(l10n.sectionAutoBackup),
          SettingsCard(
            children: [
              SettingsToggleRow(
                first: true,
                icon: KansoIcons.upArrow,
                title: l10n.backupWeekly,
                subtitle: weekly ? l10n.backupWeeklySub : l10n.valueOff,
                value: weekly,
                onChanged: (v) =>
                    actions.setFlag(SettingKeys.backupWeeklyDisplay, v),
              ),
              SettingsRow(
                icon: KansoIcons.cloud,
                title: l10n.backupSaveTo,
                value: l10n.backupFolder,
                onTap: later,
              ),
              SettingsToggleRow(
                icon: KansoIcons.lock,
                title: l10n.backupPassword,
                subtitle: l10n.backupPasswordSub,
                value: s.flag(SettingKeys.backupPasswordDisplay),
                onChanged: (v) =>
                    actions.setFlag(SettingKeys.backupPasswordDisplay, v),
              ),
            ],
          ),
          const SizedBox(height: KansoSpacing.blockGap),
          KansoNote(text: l10n.backupInfo),
        ],
      ),
    );
  }
}
