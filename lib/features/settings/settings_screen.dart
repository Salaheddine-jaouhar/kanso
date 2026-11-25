import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_info.dart';
import '../../app/app_mode.dart';
import '../../app/app_preferences.dart';
import '../../app/l10n/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/l10n_extras.dart';
import '../../core/widgets/confirm_sheet.dart';
import '../../core/widgets/kanso_bottom_sheet.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/kanso_toast.dart';
import '../../core/widgets/segmented_pills.dart';
import '../../data/data_providers.dart';
import '../../data/repositories/settings_repository.dart';
import '../onboarding/onboarding_actions.dart';
import '../reports/export/export_actions.dart';
import 'settings_sheets.dart';
import 'widgets/settings_parts.dart';
import '../../core/icons/icon_library.dart';
import '../../app/app_lock/app_lock.dart';

/// S70 Settings [DESIGN: Settings / SettingsDark].
///
/// Not on the board, placed as Salaheddine chose (M9-SETTINGS, 20 Nov
/// 2026): "Your name" first in GENERAL; "Exit demo" in its own card at
/// the bottom (demo only). In real mode the same card holds "Try the
/// demo" (Salaheddine, 21 Nov 2026: a way back into the demo after
/// setup; Welcome is no longer shown then). Reminders opens a small sheet; "Your data stays
/// on this device" opens Privacy; "Export my data" writes every
/// transaction to a CSV file (M9-EXPORT).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value ?? const {};
    final demo = ref.watch(appModeProvider) == AppMode.demo;
    final locale = ref.watch(localeProvider);
    final startDay = settings.integer(SettingKeys.monthStartDay);
    final name = settings[SettingKeys.userName];

    return KansoScaffold(
      header: BackHeader(title: l10n.screenSettings),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionLabel(l10n.sectionAppearance),
          // P18: the whole app cross-fades (KansoApp themeAnimation).
          SegmentedPills<ThemeMode>(
            items: [
              SegmentItem(value: ThemeMode.light, label: l10n.themeLight),
              SegmentItem(value: ThemeMode.dark, label: l10n.themeDark),
              SegmentItem(value: ThemeMode.system, label: l10n.themeSystem),
            ],
            selected: ref.watch(themeModeProvider),
            onChanged: ref.read(themeModeProvider.notifier).select,
          ),
          SectionLabel(l10n.sectionGeneral),
          SettingsCard(
            children: [
              SettingsRow(
                first: true,
                icon: KansoIcons.person,
                title: l10n.fieldYourName,
                value: name == null || name.isEmpty
                    ? l10n.settingsNameNotSet
                    : name,
                onTap: () => showNameSheet(context, name),
              ),
              SettingsRow(
                icon: KansoIcons.lira,
                title: l10n.settingsCurrency,
                value: l10n.currencyTry,
                onTap: () => showCurrencySheet(context),
              ),
              SettingsRow(
                icon: KansoIcons.calendar,
                title: l10n.monthStartsOn,
                value: startDay == null ? null : l10n.dayOrdinalOf(startDay),
                onTap: () => showMonthStartSheet(context, startDay),
              ),
              SettingsRow(
                icon: KansoIcons.language,
                title: l10n.settingsLanguage,
                value: switch (locale?.languageCode) {
                  'en' => l10n.languageEnglish,
                  'tr' => l10n.languageTurkish,
                  _ => l10n.languagePhoneShort,
                },
                onTap: () => showLanguageSheet(context),
              ),
              SettingsRow(
                icon: KansoIcons.bell,
                title: l10n.settingsReminders,
                // Not built yet: no switch that saves and sends nothing
                // (feedback 25 Nov 2026).
                value: l10n.valueComingSoon,
                onTap: () => KansoToast.show(
                  context,
                  l10n.toastLaterVersion,
                  aboveBar: false,
                ),
              ),
            ],
          ),
          SectionLabel(l10n.sectionDataSecurity),
          SettingsCard(
            children: [
              SettingsRow(
                first: true,
                icon: KansoIcons.cloud,
                title: l10n.settingsBackup,
                value: l10n.valueComingSoon,
                onTap: () => context.push(AppRoutes.settingsBackup),
              ),
              SettingsRow(
                icon: KansoIcons.lock,
                title: l10n.settingsPrivacy,
                // The real state of the App lock (Part B item 5).
                value: ref.watch(appLockProvider).enabled
                    ? l10n.appLockOn
                    : l10n.appLockOff,
                onTap: () => context.push(AppRoutes.settingsPrivacy),
              ),
              SettingsRow(
                icon: KansoIcons.fileExport,
                title: l10n.settingsExport,
                value: l10n.settingsExportValue,
                onTap: () => ref.read(exportActionsProvider).exportCsv(context),
              ),
            ],
          ),
          SectionLabel(l10n.sectionAbout),
          SettingsCard(
            children: [
              SettingsRow(
                first: true,
                icon: KansoIcons.info,
                title: l10n.settingsAbout,
                value: AppInfo.version,
                onTap: () => context.push(AppRoutes.settingsAbout),
              ),
              SettingsRow(
                icon: KansoIcons.shield,
                title: l10n.settingsDataStays,
                onTap: () => context.push(AppRoutes.settingsPrivacy),
              ),
            ],
          ),
          const SizedBox(height: KansoSpacing.sectionGap),
          SettingsCard(
            children: [
              if (demo)
                SettingsRow(
                  first: true,
                  action: true,
                  // Leaving, not going back (feedback 25 Nov 2026, B6).
                  icon: iconNamed('lucide:log-out') ?? KansoIcons.back,
                  title: l10n.exitDemo,
                  onTap: () => _confirmExit(context, ref),
                )
              else
                const _TryDemoRow(),
            ],
          ),
        ],
      ),
    );
  }

  /// INTERACTIONS §11: ConfirmSheet "Leave the demo?" → real mode →
  /// Welcome (or the real dashboard if setup was done before).
  Future<void> _confirmExit(BuildContext context, WidgetRef ref) async {
    final leave = await showKansoSheet<bool>(
      context: context,
      builder: (sheet) {
        final l10n = AppLocalizations.of(sheet);
        return ConfirmSheet(
          title: l10n.exitDemoTitle,
          message: l10n.exitDemoMessage,
          icon: KansoIcons.info,
          danger: false,
          actions: [
            PrimaryButton(
              label: l10n.exitDemo,
              size: KansoButtonSize.sheet,
              onPressed: () => Navigator.of(sheet).pop(true),
            ),
            SecondaryButton(
              label: l10n.buttonStayInDemo,
              onPressed: () => Navigator.of(sheet).pop(false),
            ),
          ],
        );
      },
    );
    if (leave != true || !context.mounted) return;
    final next = await ref.read(onboardingActionsProvider).exitDemo();
    if (context.mounted) context.go(next);
  }
}

/// Real mode: "Try the demo" opens a fresh demo, exactly like Welcome's
/// button. The demo has its own database, so the user's data is not
/// touched; "Exit demo" brings them back to their own dashboard.
class _TryDemoRow extends ConsumerStatefulWidget {
  const _TryDemoRow();

  @override
  ConsumerState<_TryDemoRow> createState() => _TryDemoRowState();
}

class _TryDemoRowState extends ConsumerState<_TryDemoRow> {
  /// Loading the demo takes a moment; a second tap must not load it twice.
  bool _busy = false;

  Future<void> _open() async {
    setState(() => _busy = true);
    // Taken before the switch: once the demo is active, Settings replaces
    // this row with "Exit demo", so the row is gone when loading ends.
    final router = GoRouter.of(context);
    final next = await ref.read(onboardingActionsProvider).tryDemo();
    router.go(next);
  }

  @override
  Widget build(BuildContext context) => SettingsRow(
    first: true,
    action: true,
    icon: KansoIcons.eye,
    title: AppLocalizations.of(context).welcomeTryDemo,
    onTap: _busy ? null : _open,
  );
}
