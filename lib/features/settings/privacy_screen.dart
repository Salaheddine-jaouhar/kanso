import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_lock/app_lock.dart';
import '../../app/app_lock/pin_sheets.dart';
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

/// S74 Privacy [DESIGN: Privacy / PrivacyDark].
///
/// App lock is real (Part B item 5, 25 Nov 2026): turning it on asks the
/// phone's lock (or, on a phone without one, a new Kanso PIN); turning it
/// off asks again. "Lock after" sets when Kanso locks after leaving. The
/// board's "Use fingerprint" row is gone: Android's prompt uses the
/// fingerprint whenever the phone has one, with the phone's PIN as
/// fallback. "Hide amounts on the dashboard" works (DEC-H). The board's
/// "Hide in the recent apps view" row is removed (DEC-H).
class PrivacyScreen extends ConsumerStatefulWidget {
  const PrivacyScreen({super.key});

  @override
  ConsumerState<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends ConsumerState<PrivacyScreen> {
  bool _busy = false;

  Future<void> _toggleLock(bool on) async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context);
    final lock = ref.read(appLockProvider.notifier);
    try {
      if (on) {
        if (await lock.phoneHasScreenLock()) {
          await lock.enableWithDevice(l10n.lockReasonTurnOn);
        } else if (mounted) {
          final pin = await showChoosePinSheet(context);
          if (pin != null) await lock.enableWithPin(pin);
        }
      } else {
        final method = ref.read(appLockProvider).method;
        final ok = method == LockMethod.pin
            ? mounted && await showConfirmPinSheet(context)
            : await lock.confirmOwner(reason: l10n.lockReasonTurnOff);
        if (ok) await lock.disable();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final s = ref.watch(settingsProvider).value ?? const {};
    final actions = ref.read(settingsActionsProvider);
    final lock = ref.watch(appLockProvider);
    void flag(String key, bool v) => actions.setFlag(key, v);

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
                value: lock.enabled,
                onChanged: _toggleLock,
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
          SegmentedPills<LockAfter>(
            items: [
              SegmentItem(value: LockAfter.now, label: l10n.lockAtOnce),
              SegmentItem(value: LockAfter.oneMinute, label: l10n.lockOneMin),
              SegmentItem(
                value: LockAfter.fiveMinutes,
                label: l10n.lockFiveMin,
              ),
            ],
            selected: lock.after,
            onChanged: ref.read(appLockProvider.notifier).setAfter,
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
