import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_mode.dart';
import '../../app/l10n/app_localizations.dart';
import '../../app/reminders/reminders.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_notes.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/kanso_toast.dart';
import 'widgets/settings_parts.dart';

/// Settings → Reminders (built 26 Nov 2026, not on a board: made from the
/// Privacy page's parts, DEC-9). One switch, "Remind me before bills are
/// due"; turning it on asks Android for permission to show notifications.
/// Each bill's own "Remind me" decides per bill (Recurring). In the demo
/// a note says the reminders come from the real data only.
class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen> {
  bool _busy = false;

  Future<void> _toggle(bool on) async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context);
    final reminders = ref.read(remindersProvider.notifier);
    try {
      if (on) {
        final allowed = await reminders.turnOn();
        if (!allowed && mounted) {
          KansoToast.show(context, l10n.remindersDenied, aboveBar: false);
        }
      } else {
        await reminders.turnOff();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final demo = ref.watch(appModeProvider) == AppMode.demo;
    return KansoScaffold(
      header: BackHeader(title: l10n.screenReminders),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingsCard(
            children: [
              SettingsToggleRow(
                first: true,
                icon: KansoIcons.bell,
                title: l10n.remindersToggle,
                subtitle: l10n.remindersToggleSub,
                value: ref.watch(remindersProvider),
                onChanged: _toggle,
              ),
            ],
          ),
          const SizedBox(height: KansoSpacing.blockGap),
          KansoNote(text: l10n.remindersInfo),
          if (demo) ...[
            const SizedBox(height: KansoSpacing.ml),
            KansoNote(text: l10n.remindersDemoNote),
          ],
        ],
      ),
    );
  }
}
