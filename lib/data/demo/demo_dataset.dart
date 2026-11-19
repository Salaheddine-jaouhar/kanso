// Reads assets/demo/demo_dataset.json into Kanso's domain models
// (DATA_MODEL §4). PURE DART: no Flutter, no database — so the very same
// reading is used by the demo seeder (which writes it to the demo
// database) and by the budget-engine tests.
//
// The JSON is generated and checked by docs/demo/generate_demo.py. Never
// edit it by hand.

import 'dart:convert';

import '../../core/dates/period_math.dart';
import '../../core/money/money.dart';
import '../../domain/budget/recurring_schedule.dart';
import '../../domain/models/account.dart';
import '../../domain/models/budget_period.dart';
import '../../domain/models/category.dart';
import '../../domain/models/debt.dart';
import '../../domain/models/receipt.dart';
import '../../domain/models/recurring.dart';
import '../../domain/models/transaction.dart';

/// Everything in the demo file, as domain models.
class DemoDataset {
  const DemoDataset({
    required this.clock,
    required this.userName,
    required this.monthStartDay,
    required this.currency,
    required this.accounts,
    required this.accountCreated,
    required this.categories,
    required this.periods,
    required this.recurring,
    required this.occurrences,
    required this.transactions,
    required this.receipts,
    required this.debts,
    required this.appLockDisplay,
    required this.remindersDisplay,
    required this.hideAmounts,
  });

  /// The frozen demo moment: 16 Nov 2026, 20:15 (DATA_MODEL §4.2).
  final DateTime clock;
  final String userName;
  final int monthStartDay;
  final String currency;

  /// Accounts, goals and the wallet (all are accounts).
  final List<Account> accounts;

  /// The "created" day of goals and wallets (for createdAt).
  final Map<String, DateTime> accountCreated;

  /// Main categories, subcategories and Uncategorized.
  final List<Category> categories;

  /// Mar–Nov 2026, oldest first.
  final List<BudgetPeriod> periods;
  final List<Recurring> recurring;

  /// Every period's occurrences: paid where a payment exists.
  final List<Occurrence> occurrences;
  final List<Txn> transactions;

  /// The receipt behind the saved Migros transaction.
  final List<Receipt> receipts;
  final List<Debt> debts;

  // Display-only switches (DEC-10).
  final bool appLockDisplay;
  final bool remindersDisplay;
  final bool hideAmounts;

  BudgetPeriod get currentPeriod => periods.last;

  static DemoDataset parse(String jsonText) =>
      _Reader(jsonDecode(jsonText) as Map<String, dynamic>).read();
}

class _Reader {
  _Reader(this.json) : ref = json['reference'] as Map<String, dynamic>;

  final Map<String, dynamic> json;
  final Map<String, dynamic> ref;

  DemoDataset read() {
    final meta = json['meta'] as Map<String, dynamic>;
    final monthStartDay = meta['monthStartDay'] as int;
    final settings = ref['settings'] as Map<String, dynamic>;

    final recurring = _recurring();
    final periods = _periods(monthStartDay);
    final (transactions, paidBy, receipts) = _transactions(
      recurring,
      monthStartDay,
    );
    return DemoDataset(
      clock: DateTime.parse(meta['clock'] as String),
      userName: meta['userName'] as String,
      monthStartDay: monthStartDay,
      currency: meta['currency'] as String,
      accounts: _accounts(),
      accountCreated: {
        for (final g in [...ref['goals'] as List, ...ref['wallets'] as List])
          g['id'] as String: DateTime.parse(g['created'] as String),
      },
      categories: _categories(),
      periods: periods,
      recurring: recurring,
      occurrences: _occurrences(periods, recurring, paidBy),
      transactions: transactions,
      receipts: receipts,
      debts: _debts(),
      appLockDisplay: (settings['appLock'] as bool?) ?? false,
      remindersDisplay: (settings['reminders'] as bool?) ?? false,
      hideAmounts: (settings['hideAmounts'] as bool?) ?? false,
    );
  }

  List<Account> _accounts() => [
    for (final a in ref['accounts'] as List)
      Account(
        id: a['id'] as String,
        type: AccountType.fromName(a['type'] as String),
        name: a['name'] as String,
        icon: a['icon'] as String,
        sortOrder: a['sort'] as int,
      ),
    for (final g in ref['goals'] as List)
      Account(
        id: g['id'] as String,
        type: AccountType.goal,
        name: g['name'] as String,
        icon: g['icon'] as String,
        sortOrder: g['sort'] as int,
        goalTarget: Money(g['target'] as int),
        goalTargetMonth: g['targetDate'] as String?,
      ),
    for (final (i, w) in (ref['wallets'] as List).indexed)
      Account(
        id: w['id'] as String,
        type: AccountType.wallet,
        name: w['name'] as String,
        icon: w['icon'] as String,
        sortOrder: i,
      ),
  ];

  /// Expense rows are `[id, name, icon, colour, limit, [[subId, subName]…]]`;
  /// income rows `[id, name, icon, colour]`. Subcategories take the
  /// parent's icon and colour (tints are computed, DESIGN_SYSTEM §2.5).
  List<Category> _categories() {
    final cats = ref['categories'] as Map<String, dynamic>;
    return [
      for (final (i, c) in (cats['expense'] as List).indexed) ...[
        Category(
          id: c[0] as String,
          type: CategoryType.expense,
          name: c[1] as String,
          icon: c[2] as String,
          colorKey: c[3] as String,
          monthlyLimit: c[4] == null ? null : Money(c[4] as int),
          sortOrder: i,
        ),
        for (final (j, s) in (c[5] as List).indexed)
          Category(
            id: s[0] as String,
            type: CategoryType.expense,
            name: s[1] as String,
            icon: c[2] as String,
            colorKey: c[3] as String,
            parentId: c[0] as String,
            sortOrder: j,
          ),
      ],
      for (final (i, c) in (cats['income'] as List).indexed)
        Category(
          id: c[0] as String,
          type: CategoryType.income,
          name: c[1] as String,
          icon: c[2] as String,
          colorKey: c[3] as String,
          sortOrder: i,
        ),
      // The automatic "Uncategorized" row (same id as in real mode).
      const Category(
        id: 'uncategorized',
        type: CategoryType.expense,
        name: 'Uncategorized',
        icon: 'question',
        colorKey: 'stone',
        systemKey: Category.uncategorizedKey,
        sortOrder: 999,
      ),
    ];
  }

  List<Recurring> _recurring() => [
    for (final r in ref['recurring'] as List)
      Recurring(
        id: r['id'] as String,
        name: r['name'] as String,
        amount: Money(r['amount'] as int),
        repeat: RepeatEvery.fromName(r['repeat'] as String),
        dayOfMonth: r['day'] as int?,
        categoryId: r['category'] as String,
        paidFromAccountId: r['paidFrom'] as String,
        remind: r['remind'] as bool,
        debtId: r['debtId'] as String?,
        startDate: DateTime.parse(r['start'] as String),
      ),
  ];

  /// Closed months already had their month-end (it is in the data). The
  /// new-month card is marked as shown everywhere: the demo clock never
  /// reaches a new period [DERIVED].
  List<BudgetPeriod> _periods(int monthStartDay) {
    final list = ref['periods'] as List;
    return [
      for (final (i, p) in list.indexed)
        () {
          final start = DateTime.parse(p['start'] as String);
          return BudgetPeriod(
            id: 'p_${_ymd(start)}',
            range: periodContaining(start, monthStartDay),
            baseBudget: Money(p['baseBudget'] as int),
            monthEndDone: i + 1 < list.length,
            newMonthCardShown: true,
          );
        }(),
    ];
  }

  /// Transactions, the "recurringId|YYYY-MM" → transaction id map of paid
  /// occurrences, and the receipt rows.
  (List<Txn>, Map<String, String>, List<Receipt>) _transactions(
    List<Recurring> recurring,
    int monthStartDay,
  ) {
    final paidBy = <String, String>{};
    final transactions = <Txn>[];
    final receipts = <Receipt>[];
    for (final t in json['transactions'] as List) {
      final id = t['id'] as String;
      final recurringId = t['recurringId'] as String?;
      final month = t['occurrence'] as String?;
      String? occurrenceId;
      if (recurringId != null && month != null) {
        paidBy['$recurringId|$month'] = id;
        occurrenceId = _occurrenceIdFor(
          recurring.firstWhere((r) => r.id == recurringId),
          month,
          monthStartDay,
        );
      }
      final category = t['category'] as String?;
      final date = DateTime.parse(t['date'] as String);
      final receipt = t['receipt'] as Map<String, dynamic>?;
      final items = <TxnItem>[
        if (receipt != null)
          for (final (i, item) in (receipt['items'] as List).indexed)
            TxnItem(
              id: '${id}_$i',
              name: item[0] as String,
              amount: Money(item[1] as int),
              categoryId: category!,
              sortOrder: i,
            ),
      ];
      final amount = Money(t['amount'] as int);
      transactions.add(
        Txn(
          id: id,
          kind: TxnKind.fromDbName(t['kind'] as String),
          amount: amount,
          date: date,
          fromAccountId: t['frm'] as String?,
          toAccountId: t['to'] as String?,
          categoryId: category,
          title: t['merchant'] as String?,
          note: t['note'] as String?,
          countInBudget: t['countInBudget'] as bool?,
          occurrenceId: occurrenceId,
          debtId: t['debtId'] as String?,
          isSystem: (t['system'] as bool?) ?? false,
          items: items,
        ),
      );
      if (receipt != null) {
        // The saved Migros receipt matched its printed total [DERIVED].
        receipts.add(
          Receipt(
            id: 'rc_$id',
            transactionId: id,
            merchant: t['merchant'] as String,
            receiptDate: date,
            printedTotal: amount,
            itemsTotal: Money.sum(items.map((i) => i.amount)),
          ),
        );
      }
    }
    return (transactions, paidBy, receipts);
  }

  List<Occurrence> _occurrences(
    List<BudgetPeriod> periods,
    List<Recurring> recurring,
    Map<String, String> paidBy,
  ) => [
    for (final p in periods)
      for (final r in recurring)
        for (final due in dueDatesInPeriod(r, p.range))
          () {
            final paidTx = paidBy['${r.id}|${_ym(due)}'];
            return Occurrence(
              id: occurrenceId(r.id, due),
              recurringId: r.id,
              dueDate: due,
              plannedAmount: r.amount,
              status: paidTx == null
                  ? OccurrenceStatus.upcoming
                  : OccurrenceStatus.paid,
              paidTransactionId: paidTx,
            );
          }(),
  ];

  List<Debt> _debts() => [
    for (final d in ref['debts'] as List)
      Debt(
        id: d['id'] as String,
        kind: DebtKind.fromName(d['kind'] as String),
        person: d['person'] as String,
        icon: d['icon'] as String,
        totalAmount: d['total'] == null ? null : Money(d['total'] as int),
        dueDate: d['dueDate'] == null
            ? null
            : DateTime.parse(d['dueDate'] as String),
        installments: (d['installments'] as bool?) ?? false,
        recurringId: d['recurringId'] as String?,
        note: d['note'] as String?,
        createdAt: DateTime.parse(d['created'] as String),
      ),
  ];

  /// The occurrence a payment for month "YYYY-MM" paid.
  static String _occurrenceIdFor(Recurring r, String month, int startDay) {
    final range = periodContaining(DateTime.parse('$month-01'), startDay);
    return occurrenceId(r.id, dueDatesInPeriod(r, range).single);
  }
}

String _two(int v) => v.toString().padLeft(2, '0');
String _ym(DateTime d) => '${d.year}-${_two(d.month)}';
String _ymd(DateTime d) => '${_ym(d)}-${_two(d.day)}';
