import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/money.dart';
import '../../core/money/money_format.dart';
import '../../data/data_providers.dart';
import '../../data/repositories/settings_repository.dart';
import '../../domain/reminders/bill_reminders.dart';
import '../app_lock/app_lock.dart';
import '../app_mode.dart';
import '../l10n/app_localizations.dart';
import 'reminders.dart';

/// Keeps Android's scheduled reminders the same as the real data
/// (Reminders, 26 Nov 2026). Sits around the whole app (KansoApp.builder)
/// and draws nothing itself.
///
/// While the real data is open and Reminders is on, every change (a bill
/// added, paid, its "Remind me" switched, Hide amounts, the language)
/// schedules the next two months again. In the demo nothing is touched:
/// the real bills' reminders already handed to Android stay as they are.
class ReminderSync extends ConsumerStatefulWidget {
  const ReminderSync({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ReminderSync> createState() => _ReminderSyncState();
}

class _ReminderSyncState extends ConsumerState<ReminderSync> {
  /// What was last handed to Android, so an unrelated change (an expense)
  /// does not schedule everything again.
  List<ScheduledNotice>? _last;

  @override
  Widget build(BuildContext context) {
    final on = ref.watch(remindersProvider);
    final real = ref.watch(appModeProvider) == AppMode.real;
    if (!on) _last = null;
    if (on && real) {
      final data = ref.watch(budgetDataProvider).value;
      final settings = ref.watch(settingsProvider).value;
      if (data != null && settings != null) {
        final l10n = AppLocalizations.of(context);
        final hide = settings.flag(SettingKeys.hideAmounts);
        final notices = [
          for (final r in billReminders(
            recurring: data.recurring,
            occurrences: data.occurrences,
            // The real clock (not the demo's).
            now: ref.read(lockNowProvider)(),
          ))
            ScheduledNotice(
              id: r.id,
              at: r.at,
              text: hide
                  ? l10n.reminderDueTomorrowHidden(r.name)
                  : l10n.reminderDueTomorrow(r.name, _amount(r.amount)),
            ),
        ];
        if (!_same(notices, _last)) {
          _last = notices;
          unawaited(
            ref
                .read(reminderPosterProvider)
                .replaceAll(notices, channelName: l10n.reminderChannel),
          );
        }
      }
    }
    return widget.child;
  }

  /// "₺5.000", or "₺642,80" when there are kuruş (as on the dashboard).
  static String _amount(Money m) => m.kurus % 100 == 0
      ? MoneyFormat.whole(m, sign: MoneySign.none)
      : MoneyFormat.full(m, sign: MoneySign.none);

  static bool _same(List<ScheduledNotice> a, List<ScheduledNotice>? b) {
    if (b == null || a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
