import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App lock (Part B item 5, built 25 Nov 2026 with Salaheddine's OK).
///
/// How it works, like WhatsApp:
/// - The phone's own lock is used: fingerprint / face when the phone has
///   them set up, otherwise (or as fallback) the phone's PIN / pattern.
///   Android's prompt decides; Kanso never sees the fingerprint or PIN.
/// - Phones with no screen lock at all use Kanso's own 4-digit PIN. Only a
///   salted hash of it is kept (made by Android's PBKDF2, MainActivity).
/// - Kanso locks on every fresh open, and after being away for the time
///   chosen in "Lock after" (at once / 1 min / 5 min).
///
/// The settings are app-level (like the demo / real mode flag), so the
/// lock protects the whole app. Nothing here uses the network.

/// How Kanso is unlocked.
enum LockMethod {
  /// The phone's biometrics / PIN / pattern (Android's prompt).
  device,

  /// Kanso's own PIN (phone without a screen lock).
  pin,
}

/// "Lock after" (Privacy and security). Values are the ones already
/// stored by the Privacy screen ("now", "1", "5").
enum LockAfter {
  now('now', Duration.zero),
  oneMinute('1', Duration(minutes: 1)),
  fiveMinutes('5', Duration(minutes: 5));

  const LockAfter(this.key, this.away);

  final String key;

  /// How long Kanso may be away before it locks again.
  final Duration away;

  static LockAfter of(String? key) =>
      values.where((v) => v.key == key).firstOrNull ?? LockAfter.now;
}

/// Where the lock settings are kept.
abstract interface class AppLockStore {
  bool get enabled;
  LockMethod get method;
  LockAfter get after;

  /// Kanso PIN: salt and hash (base64), null when not set.
  String? get pinSalt;
  String? get pinHash;

  Future<void> save({
    required bool enabled,
    required LockMethod method,
    required LockAfter after,
    String? pinSalt,
    String? pinHash,
  });
}

/// The phone's shared_preferences (same file as the mode flags).
class SharedPrefsLockStore implements AppLockStore {
  SharedPrefsLockStore(this._prefs);

  final SharedPreferences _prefs;

  static const String _enabled = 'lockEnabled';
  static const String _method = 'lockMethod';
  static const String _after = 'lockAfter';
  static const String _salt = 'lockPinSalt';
  static const String _hash = 'lockPinHash';

  static Future<SharedPrefsLockStore> load() async =>
      SharedPrefsLockStore(await SharedPreferences.getInstance());

  @override
  bool get enabled => _prefs.getBool(_enabled) ?? false;

  @override
  LockMethod get method =>
      LockMethod.values
          .where((m) => m.name == _prefs.getString(_method))
          .firstOrNull ??
      LockMethod.device;

  @override
  LockAfter get after => LockAfter.of(_prefs.getString(_after));

  @override
  String? get pinSalt => _prefs.getString(_salt);

  @override
  String? get pinHash => _prefs.getString(_hash);

  @override
  Future<void> save({
    required bool enabled,
    required LockMethod method,
    required LockAfter after,
    String? pinSalt,
    String? pinHash,
  }) async {
    await _prefs.setBool(_enabled, enabled);
    await _prefs.setString(_method, method.name);
    await _prefs.setString(_after, after.key);
    if (pinSalt == null || pinHash == null) {
      await _prefs.remove(_salt);
      await _prefs.remove(_hash);
    } else {
      await _prefs.setString(_salt, pinSalt);
      await _prefs.setString(_hash, pinHash);
    }
  }
}

/// In memory (tests).
class MemoryLockStore implements AppLockStore {
  MemoryLockStore({
    this.enabled = false,
    this.method = LockMethod.device,
    this.after = LockAfter.now,
    this.pinSalt,
    this.pinHash,
  });

  @override
  bool enabled;
  @override
  LockMethod method;
  @override
  LockAfter after;
  @override
  String? pinSalt;
  @override
  String? pinHash;

  @override
  Future<void> save({
    required bool enabled,
    required LockMethod method,
    required LockAfter after,
    String? pinSalt,
    String? pinHash,
  }) async {
    this.enabled = enabled;
    this.method = method;
    this.after = after;
    this.pinSalt = pinSalt;
    this.pinHash = pinHash;
  }
}

/// What the phone's prompt answered.
enum DeviceAuthResult {
  success,

  /// Cancelled or failed: Kanso stays locked.
  failed,

  /// The phone has no screen lock any more (removed in its settings).
  noLock,
}

/// The phone's own lock: biometrics with PIN / pattern fallback.
abstract interface class DeviceAuth {
  /// True when the phone has a screen lock (PIN, pattern, password or
  /// biometrics) that can confirm it's the owner.
  Future<bool> hasScreenLock();

  Future<DeviceAuthResult> authenticate(String reason);
}

/// Android's prompt through local_auth.
class LocalDeviceAuth implements DeviceAuth {
  final LocalAuthentication _auth = LocalAuthentication();

  @override
  Future<bool> hasScreenLock() async {
    try {
      return await _auth.isDeviceSupported();
    } on Exception {
      return false;
    }
  }

  @override
  Future<DeviceAuthResult> authenticate(String reason) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        // Fingerprint / face when set up, the phone's PIN / pattern
        // otherwise or as fallback.
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
      return ok ? DeviceAuthResult.success : DeviceAuthResult.failed;
    } on LocalAuthException catch (e) {
      return switch (e.code) {
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricHardware ||
        LocalAuthExceptionCode.noBiometricsEnrolled =>
          await hasScreenLock()
              ? DeviceAuthResult.failed
              : DeviceAuthResult.noLock,
        _ => DeviceAuthResult.failed,
      };
    } on PlatformException {
      return DeviceAuthResult.failed;
    }
  }
}

/// Hashes Kanso's own PIN (Android's PBKDF2 in MainActivity).
abstract interface class PinHasher {
  Future<Uint8List> hash(String pin, Uint8List salt);
}

class PlatformPinHasher implements PinHasher {
  static const MethodChannel _channel = MethodChannel('kanso/lock');

  @override
  Future<Uint8List> hash(String pin, Uint8List salt) async => (await _channel
      .invokeMethod<Uint8List>('hashPin', {'pin': pin, 'salt': salt}))!;
}

/// Everything the lock screen and Privacy screen show.
class AppLockState {
  const AppLockState({
    required this.enabled,
    required this.method,
    required this.after,
    required this.locked,
    this.wrongPins = 0,
    this.waitUntil,
  });

  final bool enabled;
  final LockMethod method;
  final LockAfter after;

  /// The lock screen is shown.
  final bool locked;

  /// Wrong Kanso PINs in a row (5 → a 30 s wait before the next try).
  final int wrongPins;
  final DateTime? waitUntil;

  AppLockState copyWith({
    bool? enabled,
    LockMethod? method,
    LockAfter? after,
    bool? locked,
    int? wrongPins,
    DateTime? waitUntil,
    bool clearWait = false,
  }) => AppLockState(
    enabled: enabled ?? this.enabled,
    method: method ?? this.method,
    after: after ?? this.after,
    locked: locked ?? this.locked,
    wrongPins: wrongPins ?? this.wrongPins,
    waitUntil: clearWait ? null : waitUntil ?? this.waitUntil,
  );
}

/// Replaced in main.dart (shared_preferences) and in tests.
final appLockStoreProvider = Provider<AppLockStore>((ref) => MemoryLockStore());
final deviceAuthProvider = Provider<DeviceAuth>((ref) => LocalDeviceAuth());
final pinHasherProvider = Provider<PinHasher>((ref) => PlatformPinHasher());

/// The real time of day (the demo's clock is frozen; locking is not).
final lockNowProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The App lock: state and every action on it.
class AppLockController extends Notifier<AppLockState> {
  /// Wrong PINs before a wait, and the wait.
  static const int maxWrongPins = 5;
  static const Duration pinWait = Duration(seconds: 30);
  static const int pinLength = 4;

  DateTime? _leftAt;
  bool _authenticating = false;
  int _outside = 0;

  AppLockStore get _store => ref.read(appLockStoreProvider);
  DateTime _now() => ref.read(lockNowProvider)();

  @override
  AppLockState build() {
    final s = ref.watch(appLockStoreProvider);
    // A fresh open is always locked when the lock is on.
    return AppLockState(
      enabled: s.enabled,
      method: s.method,
      after: s.after,
      locked: s.enabled,
    );
  }

  // ── Leaving and coming back ────────────────────────────────────────────

  /// Kanso went to the background.
  void left() {
    if (_authenticating || _outside > 0) return;
    _leftAt ??= _now();
  }

  /// Kanso is visible again: lock when it was away long enough.
  void returned() {
    final left = _leftAt;
    _leftAt = null;
    if (left == null || !state.enabled || state.locked) return;
    if (_now().difference(left) >= state.after.away) {
      state = state.copyWith(locked: true);
    }
  }

  /// Runs [action] (share sheet, gallery, saving a file…) without counting
  /// the time spent in the other app as "away".
  Future<T> whileOutside<T>(Future<T> Function() action) async {
    _outside++;
    try {
      return await action();
    } finally {
      _outside--;
    }
  }

  // ── Unlocking ──────────────────────────────────────────────────────────

  /// The phone's prompt. Cancel / fail = stays locked. A phone whose
  /// screen lock was removed opens (its owner removed it with its PIN).
  Future<bool> unlockWithDevice(String reason) async {
    final result = await _withPrompt(
      () => ref.read(deviceAuthProvider).authenticate(reason),
    );
    if (result == DeviceAuthResult.failed) return false;
    state = state.copyWith(locked: false);
    return true;
  }

  /// Kanso's own PIN. Wrong 5 times → wait 30 s.
  Future<bool> unlockWithPin(String pin) async {
    if (!await _pinMatches(pin)) return false;
    state = state.copyWith(locked: false);
    return true;
  }

  /// True while a 5-wrong-PIN wait is running.
  bool get mustWait {
    final until = state.waitUntil;
    return until != null && _now().isBefore(until);
  }

  Future<bool> _pinMatches(String pin) async {
    if (mustWait) return false;
    final salt = _store.pinSalt;
    final hash = _store.pinHash;
    if (salt == null || hash == null) return false;
    final got = await ref.read(pinHasherProvider).hash(pin, base64Decode(salt));
    final ok = _sameBytes(got, base64Decode(hash));
    if (ok) {
      state = state.copyWith(wrongPins: 0, clearWait: true);
    } else {
      final wrong = state.wrongPins + 1;
      state = state.copyWith(
        wrongPins: wrong >= maxWrongPins ? 0 : wrong,
        waitUntil: wrong >= maxWrongPins ? _now().add(pinWait) : null,
      );
    }
    return ok;
  }

  // ── Privacy and security ───────────────────────────────────────────────

  /// True when the phone has a screen lock (otherwise a Kanso PIN).
  Future<bool> phoneHasScreenLock() =>
      ref.read(deviceAuthProvider).hasScreenLock();

  /// Turns the lock on with the phone's lock, after the owner confirms.
  Future<bool> enableWithDevice(String reason) async {
    final result = await _withPrompt(
      () => ref.read(deviceAuthProvider).authenticate(reason),
    );
    if (result != DeviceAuthResult.success) return false;
    await _save(enabled: true, method: LockMethod.device);
    return true;
  }

  /// Turns the lock on with a new Kanso PIN.
  Future<void> enableWithPin(String pin) async {
    final salt = _randomSalt();
    final hash = await ref.read(pinHasherProvider).hash(pin, salt);
    await _save(
      enabled: true,
      method: LockMethod.pin,
      pinSalt: base64Encode(salt),
      pinHash: base64Encode(hash),
    );
  }

  /// Turns the lock off; the caller has confirmed it's the owner.
  Future<void> disable() => _save(enabled: false, method: state.method);

  /// Confirms it's the owner before turning the lock off.
  Future<bool> confirmOwner({required String reason, String? pin}) async {
    if (state.method == LockMethod.pin) {
      return pin != null && await _pinMatches(pin);
    }
    final r = await _withPrompt(
      () => ref.read(deviceAuthProvider).authenticate(reason),
    );
    return r != DeviceAuthResult.failed;
  }

  Future<void> setAfter(LockAfter after) async {
    await _store.save(
      enabled: state.enabled,
      method: state.method,
      after: after,
      pinSalt: _store.pinSalt,
      pinHash: _store.pinHash,
    );
    state = state.copyWith(after: after);
  }

  Future<void> _save({
    required bool enabled,
    required LockMethod method,
    String? pinSalt,
    String? pinHash,
  }) async {
    await _store.save(
      enabled: enabled,
      method: method,
      after: state.after,
      // Turning off forgets the Kanso PIN.
      pinSalt: enabled ? pinSalt ?? _store.pinSalt : null,
      pinHash: enabled ? pinHash ?? _store.pinHash : null,
    );
    state = state.copyWith(enabled: enabled, method: method, locked: false);
  }

  /// The prompt itself sends Kanso to the background for a moment (the
  /// phone's PIN screen is another app): that must not lock it again.
  Future<T> _withPrompt<T>(Future<T> Function() prompt) async {
    _authenticating = true;
    try {
      return await prompt();
    } finally {
      _authenticating = false;
      _leftAt = null;
    }
  }

  static Uint8List _randomSalt() {
    final r = Random.secure();
    return Uint8List.fromList(List.generate(16, (_) => r.nextInt(256)));
  }

  /// Compares every byte, so the time taken says nothing about the PIN.
  static bool _sameBytes(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}

final appLockProvider = NotifierProvider<AppLockController, AppLockState>(
  AppLockController.new,
);
