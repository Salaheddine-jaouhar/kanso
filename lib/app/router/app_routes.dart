/// Every route path in Kanso (NAVIGATION_MAP.md §1), in one place, so no
/// screen ever types a path by hand.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String setupBalances = '/setup/balances';
  static const String setupBudget = '/setup/budget';
  static const String setupBills = '/setup/bills';

  // The four tabs.
  static const String home = '/home';
  static const String activity = '/activity';
  static const String budget = '/budget';
  static const String more = '/more';

  // Full-screen routes (bar hidden, back arrow).
  static const String add = '/add';
  static const String scan = '/scan';
  static const String scanReading = '/scan/reading';
  static const String scanReview = '/scan/review';
  static const String scanFailed = '/scan/failed';
  static String transaction(String id) => '/transaction/$id';
  static String transactionEdit(String id) => '/transaction/$id/edit';
  static const String budgetLimits = '/budget/limits';
  static const String accounts = '/accounts';
  static String account(String id) => '/accounts/$id';
  static const String walletNew = '/wallets/new';
  static String wallet(String id) => '/wallets/$id';
  static String walletEdit(String id) => '/wallets/$id/edit';
  static const String categories = '/categories';
  static const String categoryNew = '/categories/new';
  static String category(String id) => '/categories/$id';
  static const String recurring = '/recurring';
  static const String recurringNew = '/recurring/new';
  static String recurringItem(String id) => '/recurring/$id';
  static const String goals = '/goals';
  static const String goalNew = '/goals/new';
  static String goal(String id) => '/goals/$id';
  static String goalEdit(String id) => '/goals/$id/edit';
  static const String debts = '/debts';
  static const String debtNew = '/debts/new';
  static String debt(String id) => '/debts/$id';
  static String debtEdit(String id) => '/debts/$id/edit';
  static const String reports = '/reports';

  /// [offset]: which period (0 = current, −1 = the one before…), so the
  /// report opens on the month Reports was showing.
  static String categoryReport(String id, [int offset = 0]) =>
      offset == 0 ? '/reports/category/$id' : '/reports/category/$id?m=$offset';
  static const String settings = '/settings';
  static const String settingsBackup = '/settings/backup';
  static const String settingsPrivacy = '/settings/privacy';
  static const String settingsAbout = '/settings/about';
  static const String settingsReminders = '/settings/reminders';
  static const String settingsExport = '/settings/export';

  /// Export my data with [month] chosen (from Reports).
  static String exportMonth(DateTime month) =>
      '$settingsExport?month=${month.year}-${month.month.toString().padLeft(2, '0')}';

  // Debug-only developer tools.
  static const String devGallery = '/dev/gallery';
  static const String devData = '/dev/data';
  static const String devOcr = '/dev/ocr';
}
