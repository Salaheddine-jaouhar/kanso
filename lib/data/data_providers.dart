import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/budget/budget_data.dart';
import '../domain/models/account.dart';
import '../domain/models/budget_period.dart';
import '../domain/models/category.dart';
import 'db/database_provider.dart';
import 'repositories/accounts_repository.dart';
import 'repositories/budget_data_repository.dart';
import 'repositories/categories_repository.dart';
import 'repositories/periods_repository.dart';
import 'repositories/settings_repository.dart';

/// Live data from the active database. Screens (from Milestone 5) combine
/// these with the budget engine; they never query the database themselves.

/// Everything the budget engine reads, updated after every save.
final budgetDataProvider = StreamProvider<BudgetData>(
  (ref) => BudgetDataRepository(ref.watch(databaseProvider)).watch(),
);

/// All budget periods, oldest first.
final periodsProvider = StreamProvider<List<BudgetPeriod>>(
  (ref) => PeriodsRepository(ref.watch(databaseProvider)).watchAll(),
);

/// The key–value settings of the active database.
final settingsProvider = StreamProvider<Map<String, String>>(
  (ref) => SettingsRepository(ref.watch(databaseProvider)).watchAll(),
);

/// Accounts, goals and wallets of the active database (deleted included).
final accountsProvider = StreamProvider<List<Account>>(
  (ref) => AccountsRepository(ref.watch(databaseProvider)).watchAll(),
);

/// Categories of the active database (deleted included).
final categoriesProvider = StreamProvider<List<Category>>(
  (ref) => CategoriesRepository(ref.watch(databaseProvider)).watchAll(),
);
