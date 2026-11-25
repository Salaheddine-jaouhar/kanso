import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../money/money.dart';
import '../money/money_input.dart';
import 'amount_field.dart';

/// An amount you can type (INTERACTIONS §0 "Amount entry"): the visible
/// [AmountField] card plus a hidden number field that receives the
/// phone's number keyboard. Tapping the card opens the keyboard; × clears.
///
/// Reports the amount through [onChanged] (null = nothing typed).
class AmountInput extends StatefulWidget {
  const AmountInput({
    super.key,
    required this.onChanged,
    required this.clearLabel,
    this.initial,
    this.autofocus = false,
    this.helperText,
    this.size = AmountFieldSize.display,
  });

  final ValueChanged<Money?> onChanged;
  final String clearLabel;
  final Money? initial;
  final bool autofocus;
  final String? helperText;
  final AmountFieldSize size;

  @override
  State<AmountInput> createState() => _AmountInputState();
}

class _AmountInputState extends State<AmountInput> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initial == null ? '' : MoneyInput.typingOf(widget.initial!),
  );
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _changed(String value) {
    setState(() {});
    widget.onChanged(MoneyInput.valueOfTyping(value));
  }

  /// Tap on the card. Closing the keyboard (phone's back / hide button)
  /// keeps the field focused, so asking for focus again would do nothing:
  /// in that case the keyboard is asked to show itself.
  void _open() {
    if (_focus.hasFocus) {
      SystemChannels.textInput.invokeMethod<void>('TextInput.show');
    } else {
      _focus.requestFocus();
    }
  }

  void _clear() {
    _text.clear();
    _changed('');
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // The real text field: invisible, 1 px, but focusable, so the
        // keyboard opens and typing arrives here.
        Positioned(
          left: 0,
          top: 0,
          width: 1,
          height: 1,
          child: Opacity(
            opacity: 0,
            child: TextField(
              controller: _text,
              focusNode: _focus,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                // Refuse any keystroke that would make the text invalid.
                TextInputFormatter.withFunction(
                  (oldValue, newValue) =>
                      MoneyInput.isValidTyping(newValue.text)
                      ? newValue
                      : oldValue,
                ),
              ],
              onChanged: _changed,
              showCursor: false,
              enableInteractiveSelection: false,
              decoration: null,
            ),
          ),
        ),
        AmountField(
          display: MoneyInput.displayTyping(_text.text),
          focused: _focus.hasFocus,
          helperText: widget.helperText,
          clearLabel: widget.clearLabel,
          size: widget.size,
          onTap: _open,
          onClear: _text.text.isEmpty ? null : _clear,
        ),
      ],
    );
  }
}
