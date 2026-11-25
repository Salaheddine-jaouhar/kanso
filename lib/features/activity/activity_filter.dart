import '../../core/dates/period_math.dart';
import '../../core/money/money.dart';
import '../../core/money/money_format.dart';
import '../../core/text_search.dart';
import '../../domain/budget/budget_data.dart';
import '../../domain/models/account.dart';
import '../../domain/models/budget_period.dart';
import '../../domain/models/transaction.dart';

/// The type chips: All · Income · Expense · Transfer.
enum TypeFilter { all, income, expense, transfer }

/// The PERIOD chips of the filter sheet (S30).
enum PeriodFilter { thisMonth, lastMonth, threeMonths, custom }

/// Everything that narrows the Activity list (S27, S30). The type chips
/// on the page and in the sheet are the same value (one filter state).
class ActivityFilter {
  const ActivityFilter({
    this.type = TypeFilter.all,
    this.monthOffset = 0,
    this.threeMonths = false,
    this.customRange,
    this.categories = const {},
    this.accounts = const {},
    this.includeWallets = true,
    this.search = '',
  });

  /// Key used in [categories] for recurring payments ("Fixed bills").
  static const String fixedBillsKey = '_fixed_bills';

  final TypeFilter type;

  /// 0 = the current period, −1 = the one before… (month switcher).
  final int monthOffset;
  final bool threeMonths;

  /// Custom period (S30 "Custom"): first and last day, inclusive.
  final PeriodRange? customRange;

  /// Main category ids (and [fixedBillsKey]); empty = all.
  final Set<String> categories;

  /// Account / wallet / goal ids; empty = all.
  final Set<String> accounts;
  final bool includeWallets;
  final String search;

  @override
  bool operator ==(Object other) =>
      other is ActivityFilter &&
      other.type == type &&
      other.monthOffset == monthOffset &&
      other.threeMonths == threeMonths &&
      other.customRange == customRange &&
      _sameSet(other.categories, categories) &&
      _sameSet(other.accounts, accounts) &&
      other.includeWallets == includeWallets &&
      other.search == search;

  @override
  int get hashCode => Object.hash(
    type,
    monthOffset,
    threeMonths,
    customRange,
    Object.hashAllUnordered(categories),
    Object.hashAllUnordered(accounts),
    includeWallets,
    search,
  );

  static bool _sameSet(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);

  PeriodFilter get period => customRange != null
      ? PeriodFilter.custom
      : threeMonths
      ? PeriodFilter.threeMonths
      : monthOffset == -1
      ? PeriodFilter.lastMonth
      : PeriodFilter.thisMonth;

  /// Filters set in the sheet beyond type and a single month: shows the
  /// dot on the filter button [DERIVED].
  bool get hasSheetFilters =>
      threeMonths ||
      customRange != null ||
      categories.isNotEmpty ||
      accounts.isNotEmpty ||
      !includeWallets;

  ActivityFilter copyWith({
    TypeFilter? type,
    int? monthOffset,
    bool? threeMonths,
    PeriodRange? customRange,
    bool clearCustom = false,
    Set<String>? categories,
    Set<String>? accounts,
    bool? includeWallets,
    String? search,
  }) => ActivityFilter(
    type: type ?? this.type,
    monthOffset: monthOffset ?? this.monthOffset,
    threeMonths: threeMonths ?? this.threeMonths,
    customRange: clearCustom ? null : customRange ?? this.customRange,
    categories: categories ?? this.categories,
    accounts: accounts ?? this.accounts,
    includeWallets: includeWallets ?? this.includeWallets,
    search: search ?? this.search,
  );

  /// The days the list covers. [periods] oldest first; [current] index.
  PeriodRange range(List<BudgetPeriod> periods, int current) {
    if (customRange != null) {
      return PeriodRange(customRange!.start, addDays(customRange!.end, 1));
    }
    final i = (current + monthOffset).clamp(0, periods.length - 1);
    final end = periods[i].range.end;
    final first = threeMonths ? (i - 2).clamp(0, periods.length - 1) : i;
    return PeriodRange(periods[first].range.start, end);
  }

  /// The transactions to show, newest first.
  List<Txn> apply(
    BudgetData data,
    PeriodRange range, {
    required String Function(String categoryId) categoryName,
  }) {
    final out = [
      for (final t in data.transactions)
        if (range.contains(t.date) && _matches(t, data, categoryName)) t,
    ]..sort((a, b) => b.date.compareTo(a.date));
    return out;
  }

  bool _matches(
    Txn t,
    BudgetData data,
    String Function(String categoryId) categoryName,
  ) {
    // Type chips.
    final kindType = switch (t.kind) {
      TxnKind.income => TypeFilter.income,
      // Money back is not Income (25 Nov 2026): shown under "All".
      TxnKind.expense || TxnKind.lend || TxnKind.debtPay => TypeFilter.expense,
      TxnKind.transfer || TxnKind.monthEnd => TypeFilter.transfer,
      // Starting balances only appear under "All".
      _ => TypeFilter.all,
    };
    if (type != TypeFilter.all && type != kindType) return false;

    bool isWallet(String? id) => data.typeOf(id) == AccountType.wallet;
    if (!includeWallets &&
        (isWallet(t.fromAccountId) || isWallet(t.toAccountId))) {
      return false;
    }
    if (accounts.isNotEmpty &&
        !accounts.contains(t.fromAccountId) &&
        !accounts.contains(t.toAccountId)) {
      return false;
    }

    final mains = <String>{
      if (t.items.isEmpty && t.categoryId != null)
        data.mainCategoryOf(t.categoryId!),
      for (final i in t.items) data.mainCategoryOf(i.categoryId),
      if (t.occurrenceId != null) fixedBillsKey,
    };
    if (categories.isNotEmpty && mains.intersection(categories).isEmpty) {
      return false;
    }

    if (search.trim().isEmpty) return true;
    return matchesSearch(search, [
      t.title,
      t.note,
      if (t.categoryId != null) categoryName(t.categoryId!),
      if (t.categoryId != null)
        categoryName(data.mainCategoryOf(t.categoryId!)),
      for (final i in t.items) ...[i.name, categoryName(i.categoryId)],
      data.accountsById[t.fromAccountId]?.name,
      data.accountsById[t.toAccountId]?.name,
      // "642,80", "642", "1.250" — the amount as people type it.
      MoneyFormat.full(t.amount).substring(1),
      MoneyFormat.whole(t.amount).substring(1),
      '${t.amount.kurus ~/ 100}',
    ]);
  }
}

/// A day's net: income in, expenses out; transfers don't count
/// [DESIGN: Activity — "Tue 10 Nov −₺780,00" next to a ₺2.800 transfer].
Money dayTotal(Iterable<Txn> day) {
  var total = Money.zero;
  for (final t in day) {
    switch (t.kind) {
      case TxnKind.income || TxnKind.debtReceive:
        total += t.amount;
      case TxnKind.expense || TxnKind.lend || TxnKind.debtPay:
        total -= t.amount;
      default:
        break;
    }
  }
  return total;
}
