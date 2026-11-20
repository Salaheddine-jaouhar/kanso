import 'package:flutter/widgets.dart';

import '../../app/theme/kanso_motion.dart';
import '../../app/theme/kanso_theme.dart';
import '../money/money.dart';

/// Shows an amount that counts from its old value to the new one when it
/// changes (ANIMATIONS.md P11, `data`, on whole kuruş — never a double).
/// The first time it appears it shows the final value straight away,
/// unless [countFromZero] is set (the new-month leftover, P20).
class CountingMoney extends StatefulWidget {
  const CountingMoney({
    super.key,
    required this.value,
    required this.builder,
    this.countFromZero = false,
  });

  final Money value;

  /// Count up from ₺0 the first time instead of showing the value at once.
  final bool countFromZero;

  /// Builds the text for the value shown in this frame.
  final Widget Function(BuildContext context, Money shown) builder;

  @override
  State<CountingMoney> createState() => _CountingMoneyState();
}

class _CountingMoneyState extends State<CountingMoney> {
  late Money _from = widget.countFromZero ? Money.zero : widget.value;

  @override
  void didUpdateWidget(CountingMoney old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) _from = old.value;
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      // A new key restarts the count from the old value.
      key: ValueKey(widget.value),
      tween: IntTween(begin: _from.kurus, end: widget.value.kurus),
      duration: context.motion.data,
      curve: KansoMotion.standard,
      builder: (context, kurus, _) => widget.builder(context, Money(kurus)),
    );
  }
}
