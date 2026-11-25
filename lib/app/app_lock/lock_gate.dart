import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_lock.dart';
import 'lock_screen.dart';

/// Wraps the whole app (KansoApp's builder): notes when Kanso goes to the
/// background and comes back (for "Lock after"), and covers everything,
/// sheets included, with the lock screen while locked. The app keeps its
/// place underneath, so unlocking returns to the same screen.
class LockGate extends ConsumerStatefulWidget {
  const LockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate> {
  late final AppLifecycleListener _life = AppLifecycleListener(
    onHide: () => ref.read(appLockProvider.notifier).left(),
    onShow: () => ref.read(appLockProvider.notifier).returned(),
  );

  @override
  void initState() {
    super.initState();
    _life; // start listening
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locked = ref.watch(appLockProvider.select((s) => s.locked));
    return Stack(
      fit: StackFit.expand,
      children: [
        // Hidden from touch and screen readers while locked.
        ExcludeSemantics(
          excluding: locked,
          child: IgnorePointer(ignoring: locked, child: widget.child),
        ),
        if (locked) const LockScreen(),
      ],
    );
  }
}
