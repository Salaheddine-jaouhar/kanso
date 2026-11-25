import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_logo.dart';
import '../l10n/app_localizations.dart';
import '../theme/kanso_spacing.dart';
import '../theme/kanso_theme.dart';
import '../theme/kanso_typography.dart';
import 'app_lock.dart';
import 'pin_pad.dart';

/// What covers the whole app while it is locked. With the phone's lock,
/// Android's prompt opens at once; cancelling it leaves this screen and an
/// "Unlock" button. With a Kanso PIN, the number pad.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  static const double _mark = 72;

  final GlobalKey<PinPadState> _pad = GlobalKey();
  bool _prompting = false;
  String? _error;
  Timer? _waitTicker;

  @override
  void initState() {
    super.initState();
    // The prompt opens by itself, as in WhatsApp.
    if (ref.read(appLockProvider).method == LockMethod.device) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _prompt());
    }
  }

  @override
  void dispose() {
    _waitTicker?.cancel();
    super.dispose();
  }

  Future<void> _prompt() async {
    if (_prompting || !mounted) return;
    setState(() => _prompting = true);
    final reason = AppLocalizations.of(context).lockReasonUnlock;
    await ref.read(appLockProvider.notifier).unlockWithDevice(reason);
    if (mounted) setState(() => _prompting = false);
  }

  Future<void> _pin(String pin) async {
    final l10n = AppLocalizations.of(context);
    final lock = ref.read(appLockProvider.notifier);
    final ok = await lock.unlockWithPin(pin);
    if (ok || !mounted) return;
    _pad.currentState?.clear();
    setState(() => _error = lock.mustWait ? null : l10n.lockPinWrong);
    if (lock.mustWait) _tickWait();
  }

  /// Redraws once a second while the 30 s wait runs.
  void _tickWait() {
    _waitTicker?.cancel();
    _waitTicker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (!ref.read(appLockProvider.notifier).mustWait) t.cancel();
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final state = ref.watch(appLockProvider);
    final lock = ref.read(appLockProvider.notifier);
    final pin = state.method == LockMethod.pin;
    final wait = state.waitUntil;
    final secondsLeft = wait == null || !lock.mustWait
        ? 0
        : wait.difference(ref.read(lockNowProvider)()).inSeconds + 1;

    return ColoredBox(
      color: c.bgBase,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(KansoSpacing.pageHorizontal),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const KansoLogoMark(size: _mark),
                const SizedBox(height: KansoSpacing.xl),
                Text(
                  pin ? l10n.lockPinEnter : l10n.lockScreenTitle,
                  textAlign: TextAlign.center,
                  style: KansoTypography.titleScreen.copyWith(
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: KansoSpacing.xxl),
                if (pin) ...[
                  PinPad(
                    key: _pad,
                    length: AppLockController.pinLength,
                    enabled: secondsLeft == 0,
                    onComplete: _pin,
                  ),
                  const SizedBox(height: KansoSpacing.l),
                  Text(
                    secondsLeft > 0
                        ? l10n.lockPinWait(secondsLeft)
                        : _error ?? '',
                    textAlign: TextAlign.center,
                    style: KansoTypography.sub.copyWith(color: c.accent),
                  ),
                ] else
                  PrimaryButton(
                    label: l10n.lockUnlock,
                    size: KansoButtonSize.compact,
                    onPressed: _prompting ? null : _prompt,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
