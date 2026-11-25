import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_notes.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/segmented_pills.dart';
import '../../data/data_providers.dart';
import '../../data/repositories/settings_repository.dart';
import 'settings_actions.dart';
import 'widgets/settings_parts.dart';
import '../../core/widgets/kanso_toast.dart';

/// S74 Privacy [DESIGN: Privacy / PrivacyDark].
///
/// App lock rows are display-only (DEC-10): they remember their value and
/// nothing locks. "Hide amounts on the dashboard" works (DEC-H). The
/// board's "Hide in the recent apps view" row is removed (DEC-H).
class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final s = ref.watch(settingsProvider).value ?? const {};
    final actions = ref.read(settingsActionsProvider);
    void flag(String key, bool v) => actions.setFlag(key, v);
    void later() =>
        KansoToast.show(context, l10n.toastLaterVersion, aboveBar: false);

    return KansoScaffold(
      header: BackHeader(title: l10n.screenPrivacy),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionLabel(l10n.sectionAppLock),
          SettingsCard(
            children: [
              SettingsToggleRow(
                first: true,
                icon: KansoIcons.lock,
                title: l10n.lockApp,
                subtitle: l10n.lockAppSub,
                // Not built yet: stays off, says so (feedback 25 Nov 2026).
                value: false,
                onChanged: (_) => later(),
              ),
              SettingsToggleRow(
                icon: KansoIcons.phone,
                title: l10n.useFingerprint,
                value: false,
                onChanged: (_) => later(),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              KansoSpacing.ml,
              KansoSpacing.xl,
              KansoSpacing.ml,
              KansoSpacing.sm,
            ),
            child: Text(
              l10n.lockAfter,
              style: KansoTypography.label.copyWith(color: c.textPrimary),
            ),
          ),
          SegmentedPills<String>(
            items: [
              SegmentItem(value: 'now', label: l10n.lockAtOnce),
              SegmentItem(value: '1', label: l10n.lockOneMin),
              SegmentItem(value: '5', label: l10n.lockFiveMin),
            ],
            selected: s[SettingKeys.lockAfterDisplay] ?? 'now',
            onChanged: (v) => actions.setText(SettingKeys.lockAfterDisplay, v),
          ),
          SectionLabel(l10n.sectionHideNumbers),
          SettingsCard(
            children: [
              SettingsToggleRow(
                first: true,
                icon: KansoIcons.eye,
                title: l10n.hideAmounts,
                subtitle: l10n.hideAmountsSub,
                value: s.flag(SettingKeys.hideAmounts),
                onChanged: (v) => flag(SettingKeys.hideAmounts, v),
              ),
            ],
          ),
          const SizedBox(height: KansoSpacing.blockGap),
          KansoNote(text: l10n.privacyInfo),
        ],
      ),
    );
  }
}
