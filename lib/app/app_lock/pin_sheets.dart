import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/kanso_bottom_sheet.dart';
import '../../core/widgets/kanso_notes.dart';
import '../l10n/app_localizations.dart';
import '../theme/kanso_spacing.dart';
import '../theme/kanso_theme.dart';
import '../theme/kanso_typography.dart';
import 'app_lock.dart';
import 'pin_pad.dart';

/// Choose a Kanso PIN (twice). Returns the PIN, or null when closed.
Future<String?> showChoosePinSheet(BuildContext context) =>
    showKansoSheet<String>(
      context: context,
      builder: (_) => const _ChoosePin(),
    );

/// Asks for the Kanso PIN (turning the lock off). Returns true when right.
Future<bool> showConfirmPinSheet(BuildContext context) async =>
    await showKansoSheet<bool>(
      context: context,
      builder: (_) => const _ConfirmPin(),
    ) ??
    false;

class _ChoosePin extends StatefulWidget {
  const _ChoosePin();

  @override
  State<_ChoosePin> createState() => _ChoosePinState();
}

class _ChoosePinState extends State<_ChoosePin> {
  final GlobalKey<PinPadState> _pad = GlobalKey();
  String? _first;
  bool _mismatch = false;

  void _done(String pin) {
    final first = _first;
    if (first == null) {
      setState(() {
        _first = pin;
        _mismatch = false;
      });
      _pad.currentState?.clear();
    } else if (first == pin) {
      Navigator.of(context).pop(pin);
    } else {
      setState(() {
        _first = null;
        _mismatch = true;
      });
      _pad.currentState?.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(
          title: _first == null ? l10n.lockPinChoose : l10n.lockPinRepeat,
        ),
        KansoNote(text: l10n.lockPinNote),
        const SizedBox(height: KansoSpacing.xl),
        PinPad(
          key: _pad,
          length: AppLockController.pinLength,
          onComplete: _done,
        ),
        const SizedBox(height: KansoSpacing.ml),
        Text(
          _mismatch ? l10n.lockPinMismatch : '',
          textAlign: TextAlign.center,
          style: KansoTypography.sub.copyWith(color: c.accent),
        ),
      ],
    );
  }
}

class _ConfirmPin extends ConsumerStatefulWidget {
  const _ConfirmPin();

  @override
  ConsumerState<_ConfirmPin> createState() => _ConfirmPinState();
}

class _ConfirmPinState extends ConsumerState<_ConfirmPin> {
  final GlobalKey<PinPadState> _pad = GlobalKey();
  String _error = '';

  Future<void> _done(String pin) async {
    final l10n = AppLocalizations.of(context);
    final lock = ref.read(appLockProvider.notifier);
    final ok = await lock.confirmOwner(reason: '', pin: pin);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
      return;
    }
    _pad.currentState?.clear();
    setState(
      () => _error = lock.mustWait
          ? l10n.lockPinWait(AppLockController.pinWait.inSeconds)
          : l10n.lockPinWrong,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(title: l10n.lockPinEnter),
        const SizedBox(height: KansoSpacing.l),
        PinPad(
          key: _pad,
          length: AppLockController.pinLength,
          onComplete: _done,
        ),
        const SizedBox(height: KansoSpacing.ml),
        Text(
          _error,
          textAlign: TextAlign.center,
          style: KansoTypography.sub.copyWith(color: c.accent),
        ),
      ],
    );
  }
}
