import 'package:drift/drift.dart';

/// `createdAt` / `updatedAt` on every table, stored in **UTC**
/// (DATA_MODEL §1, CLAUDE.md §7). The repositories fill them from the
/// app's Clock, so tests and the demo get predictable values.
mixin Timestamps on Table {
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}
