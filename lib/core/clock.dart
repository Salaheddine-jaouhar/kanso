import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/app_mode.dart';

/// The one place Kanso asks "what time is it?".
///
/// Why not call `DateTime.now()` directly? Because the demo must always
/// behave as if it were 16 Nov 2026, 20:15, so every number on the design
/// boards appears exactly ("14 days left", "Good evening") and month-end
/// never runs in the demo (DATA_MODEL.md §4.2, O-22). Tests use a fixed
/// clock too, so results never depend on the day they run.
///
/// Rule (ARCHITECTURE.md §4): no other file calls `DateTime.now()`.
abstract interface class Clock {
  /// The current local date and time.
  DateTime now();
}

/// The phone's real clock. Used in real mode.
class RealClock implements Clock {
  const RealClock();

  @override
  DateTime now() => DateTime.now();
}

/// A clock frozen at one moment. Used in demo mode and in tests.
class FixedClock implements Clock {
  const FixedClock(this._moment);

  /// The moment the demo dataset was designed around: 16 Nov 2026, 20:15.
  static final FixedClock demo = FixedClock(DateTime(2026, 11, 16, 20, 15));

  final DateTime _moment;

  @override
  DateTime now() => _moment;
}

/// Gives every part of the app the clock to use: the real clock in real
/// mode, the frozen demo moment in demo mode (DATA_MODEL §4.2, O-22).
final clockProvider = Provider<Clock>(
  (ref) => switch (ref.watch(appModeProvider)) {
    AppMode.real => const RealClock(),
    AppMode.demo => FixedClock.demo,
  },
);
