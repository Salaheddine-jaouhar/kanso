import 'package:drift/drift.dart';

/// Key–value settings inside each database (DATA_MODEL §2.10): user name,
/// month start day, theme, language… Values are text; the settings
/// repository turns them into the right types.
@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
