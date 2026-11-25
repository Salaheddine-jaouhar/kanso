import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../core/icons/kanso_icon.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/widgets/pressable.dart';
import '../l10n/app_localizations.dart';
import '../theme/kanso_spacing.dart';
import '../theme/kanso_theme.dart';
import '../theme/kanso_typography.dart';

/// Kanso's own PIN entry (App lock on a phone without a screen lock):
/// four dots and a 3 × 4 number pad. Calls [onComplete] with the 4 digits;
/// the caller decides what happens next and calls [PinPadState.clear].
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.length,
    required this.onComplete,
    this.enabled = true,
  });

  final int length;
  final ValueChanged<String> onComplete;
  final bool enabled;

  @override
  State<PinPad> createState() => PinPadState();
}

class PinPadState extends State<PinPad> {
  static const double _key = 72;
  static const double _dot = 14;

  String _digits = '';

  /// Empties the dots (after a wrong PIN or between the two setup steps).
  void clear() => setState(() => _digits = '');

  void _press(String d) {
    if (!widget.enabled || _digits.length >= widget.length) return;
    HapticFeedback.selectionClick();
    setState(() => _digits += d);
    if (_digits.length == widget.length) widget.onComplete(_digits);
  }

  void _delete() {
    if (_digits.isEmpty) return;
    setState(() => _digits = _digits.substring(0, _digits.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    final l10n = AppLocalizations.of(context);

    Widget key(String d) => Pressable(
      semanticLabel: d,
      onTap: widget.enabled ? () => _press(d) : null,
      child: Container(
        width: _key,
        height: _key,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c.iconNeutralBg,
        ),
        child: Text(
          d,
          style: KansoTypography.amountCard.copyWith(color: c.textPrimary),
        ),
      ),
    );

    final rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: '${_digits.length} / ${widget.length}',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < widget.length; i++)
                Container(
                  width: _dot,
                  height: _dot,
                  margin: const EdgeInsets.symmetric(
                    horizontal: KansoSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < _digits.length ? c.primary : null,
                    border: Border.all(color: c.primary),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: KansoSpacing.xxl),
        for (final row in rows) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, d) in row.indexed) ...[
                if (i > 0) const SizedBox(width: KansoSpacing.xl),
                key(d),
              ],
            ],
          ),
          const SizedBox(height: KansoSpacing.ml),
        ],
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: _key),
            const SizedBox(width: KansoSpacing.xl),
            key('0'),
            const SizedBox(width: KansoSpacing.xl),
            Pressable(
              semanticLabel: l10n.a11yDeleteDigit,
              onTap: _delete,
              child: SizedBox(
                width: _key,
                height: _key,
                child: Center(
                  child: KansoIcon(KansoIcons.back, color: c.textPrimary),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
