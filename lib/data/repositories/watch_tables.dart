import 'package:drift/drift.dart';

/// A stream that gives [load]'s result now and again every time one of
/// [tables] changes.
///
/// Why: screens must update by themselves after a save (ARCHITECTURE §3).
/// Drift tells us when a table changed; we simply read again. The data
/// is small (a few thousand rows at most), so reading again is quick.
Stream<T> watchTables<T>(
  DatabaseConnectionUser db,
  List<ResultSetImplementation<dynamic, dynamic>> tables,
  Future<T> Function() load,
) async* {
  yield await load();
  await for (final _ in db.tableUpdates(TableUpdateQuery.onAllTables(tables))) {
    yield await load();
  }
}
