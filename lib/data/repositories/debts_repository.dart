import 'package:drift/drift.dart';

import '../../domain/models/debt.dart';
import '../db/app_database.dart';
import 'watch_tables.dart';

/// "I owe" and "Owed to me" (DATA_MODEL §2.9). Payments are transactions
/// (TransactionsRepository); what is left is computed by the engine.
class DebtsRepository {
  DebtsRepository(this._db);

  final AppDatabase _db;

  /// Every debt, including deleted ones (history).
  Future<List<Debt>> getAll() async {
    final rows = await (_db.select(
      _db.debts,
    )..orderBy([(d) => OrderingTerm.asc(d.createdAt)])).get();
    return [for (final r in rows) r.toModel()];
  }

  Stream<List<Debt>> watchAll() => watchTables(_db, [_db.debts], getAll);

  Future<void> add(Debt debt) =>
      _db.into(_db.debts).insert(debtCompanion(debt, _db.nowUtc()));

  Future<void> update(Debt debt) =>
      (_db.update(_db.debts)..where((d) => d.id.equals(debt.id))).write(
        DebtsCompanion(
          person: Value(debt.person),
          icon: Value(debt.icon),
          totalAmount: Value(debt.totalAmount),
          dueDate: Value(debt.dueDate),
          note: Value(debt.note),
          closedAt: Value(debt.closedAt),
          updatedAt: Value(_db.nowUtc()),
        ),
      );

  Future<void> softDelete(String id) async {
    final now = _db.nowUtc();
    await (_db.update(_db.debts)..where((d) => d.id.equals(id))).write(
      DebtsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}
