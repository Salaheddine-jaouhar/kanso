import 'dart:developer' as developer;

/// A tiny logger, so we never use `print` (CLAUDE.md §7).
///
/// Messages appear in the `flutter run` console and in DevTools, tagged
/// "kanso". Nothing is ever sent anywhere: Kanso has no network access.
///
/// Usage: `log.info('Demo database opened');`
class KansoLogger {
  const KansoLogger();

  static const String _name = 'kanso';

  // Levels follow the `package:logging` convention that DevTools understands.
  static const int _info = 800;
  static const int _warning = 900;
  static const int _error = 1000;

  void info(String message) =>
      developer.log(message, name: _name, level: _info);

  void warning(String message) =>
      developer.log(message, name: _name, level: _warning);

  void error(String message, [Object? error, StackTrace? stackTrace]) =>
      developer.log(
        message,
        name: _name,
        level: _error,
        error: error,
        stackTrace: stackTrace,
      );
}

/// The app-wide logger.
const KansoLogger log = KansoLogger();
