import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:kanso/data/db/app_database.dart';

/// The fixed "now" written into createdAt / updatedAt in tests (UTC).
final DateTime testNowUtc = DateTime.utc(2026, 11, 16, 17, 15);

/// A fresh database that lives in memory only, with the default rows —
/// exactly what a new phone install gets, minus the file.
AppDatabase openTestDatabase() {
  // Several test databases may be open in one test run; that is fine here.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory(), nowUtc: () => testNowUtc);
}
