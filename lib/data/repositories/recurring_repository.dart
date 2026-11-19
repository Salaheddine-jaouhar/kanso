import 'package:drift/drift.dart';

import '../../domain/models/recurring.dart';
import '../db/app_database.dart';
import 'watch_tables.dart';

/// Recurring payments and their due dates (DATA_MODEL §2.8).
class RecurringRepository {
  RecurringRepository(this._db);

  final AppDatabase _db;

  /// Every recurring payment, including deleted ones (history).
  Future<List<Recurring>> getAll() async {
    final rows = await _db.select(_db.recurringPayments).get();
    return [for (final r in rows) r.toModel()];
  }

  Stream<List<Recurring>> watchAll() =>
      watchTables(_db, [_db.recurringPayments], getAll);

  Future<List<Occurrence>> getOccurrences() async {
    final rows = await (_db.select(
      _db.recurringOccurrences,
    )..orderBy([(o) => OrderingTerm.asc(o.dueDate)])).get();
    return [for (final r in rows) r.toModel()];
  }

  Stream<List<Occurrence>> watchOccurrences() =>
      watchTables(_db, [_db.recurringOccurrences], getOccurrences);

  Future<void> add(Recurring recurring) => _db
      .into(_db.recurringPayments)
      .insert(recurringCompanion(recurring, _db.nowUtc()));

  /// S52 save: name, amount, schedule, category, account, remind.
  Future<void> update(Recurring r) =>
      (_db.update(
        _db.recurringPayments,
      )..where((x) => x.id.equals(r.id))).write(
        recurringCompanion(
          r,
          _db.nowUtc(),
        ).copyWith(createdAt: const Value.absent()),
      );

  /// After an edit, the not-yet-paid dates are made again from the new
  /// schedule (DATA_MODEL §2.8: "only upcoming ones are regenerated").
  Future<void> replaceUpcoming(String recurringId, List<Occurrence> fresh) =>
      _db.transaction(() async {
        await (_db.delete(_db.recurringOccurrences)..where(
              (o) =>
                  o.recurringId.equals(recurringId) &
                  o.status.equalsValue(OccurrenceStatus.upcoming),
            ))
            .go();
        await addMissingOccurrences(fresh);
      });

  /// Adds occurrences that do not exist yet. One already there (same
  /// payment, same day) is left exactly as it is — paid stays paid — so
  /// this can run at every app start without making copies.
  Future<void> addMissingOccurrences(List<Occurrence> occurrences) async {
    if (occurrences.isEmpty) return;
    final now = _db.nowUtc();
    await _db.batch((b) {
      b.insertAll(_db.recurringOccurrences, [
        for (final o in occurrences) occurrenceCompanion(o, now),
      ], mode: InsertMode.insertOrIgnore);
    });
  }

  /// "Skip this time": the occurrence no longer counts in Fixed bills.
  Future<void> skipOccurrence(String occurrenceId) =>
      (_db.update(
        _db.recurringOccurrences,
      )..where((o) => o.id.equals(occurrenceId))).write(
        RecurringOccurrencesCompanion(
          status: const Value(OccurrenceStatus.skipped),
          updatedAt: Value(_db.nowUtc()),
        ),
      );

  /// Stops a recurring payment (soft delete). Payments already made stay
  /// in history; its **upcoming** occurrences are removed, so they no
  /// longer count in Fixed bills [DERIVED].
  Future<void> softDelete(String id) => _db.transaction(() async {
    final now = _db.nowUtc();
    await (_db.update(
      _db.recurringPayments,
    )..where((r) => r.id.equals(id))).write(
      RecurringPaymentsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
    await (_db.delete(_db.recurringOccurrences)..where(
          (o) =>
              o.recurringId.equals(id) &
              o.status.equalsValue(OccurrenceStatus.upcoming),
        ))
        .go();
  });
}
