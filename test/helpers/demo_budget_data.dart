// Test helper: loads assets/demo/demo_dataset.json into the domain models
// (pure Dart, no database), so the budget engine is tested on exactly the
// numbers of the design boards. The real seeder (Milestone 3) writes the
// same data to Drift; its tests check the same totals again.

import 'dart:convert';
import 'dart:io';

import 'package:kanso/core/dates/period_math.dart';
import 'package:kanso/core/money/money.dart';
import 'package:kanso/domain/budget/budget_data.dart';
import 'package:kanso/domain/budget/recurring_schedule.dart';
import 'package:kanso/domain/models/account.dart';
import 'package:kanso/domain/models/budget_period.dart';
import 'package:kanso/domain/models/category.dart';
import 'package:kanso/domain/models/debt.dart';
import 'package:kanso/domain/models/recurring.dart';
import 'package:kanso/domain/models/transaction.dart';

/// The demo clock: 16 Nov 2026, 20:15 (DATA_MODEL §4.2).
final DateTime demoToday = DateTime(2026, 11, 16, 20, 15);

class DemoFixture {
  DemoFixture._(this.data, this.periods);

  final BudgetData data;

  /// Mar–Nov 2026, oldest first.
  final List<BudgetPeriod> periods;

  BudgetPeriod get november => periods.last;

  BudgetPeriod periodOf(int month) =>
      periods.firstWhere((p) => p.range.start.month == month);

  Debt debt(String id) => data.debts.firstWhere((d) => d.id == id);

  /// The occurrence of [recurringId] due in November.
  Occurrence novemberOccurrence(String recurringId) =>
      data.occurrences.firstWhere(
        (o) =>
            o.recurringId == recurringId && november.range.contains(o.dueDate),
      );

  static DemoFixture? _cached;

  static DemoFixture load() => _cached ??= _load();

  static DemoFixture _load() {
    final json = jsonDecode(
      File('assets/demo/demo_dataset.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final ref = json['reference'] as Map<String, dynamic>;

    // Accounts, goals and wallets are all accounts.
    final accounts = <Account>[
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
      for (final w in ref['wallets'] as List)
        Account(
          id: w['id'] as String,
          type: AccountType.wallet,
          name: w['name'] as String,
          icon: w['icon'] as String,
        ),
    ];

    final cats = ref['categories'] as Map<String, dynamic>;
    var order = 0;
    final categories = <Category>[
      for (final c in cats['expense'] as List) ...[
        Category(
          id: c[0] as String,
          type: CategoryType.expense,
          name: c[1] as String,
          icon: c[2] as String,
          colorKey: c[3] as String,
          monthlyLimit: c[4] == null ? null : Money(c[4] as int),
          sortOrder: order++,
        ),
        for (final s in c[5] as List)
          Category(
            id: s[0] as String,
            type: CategoryType.expense,
            name: s[1] as String,
            icon: c[2] as String,
            colorKey: c[3] as String,
            parentId: c[0] as String,
          ),
      ],
      for (final c in cats['income'] as List)
        Category(
          id: c[0] as String,
          type: CategoryType.income,
          name: c[1] as String,
          icon: c[2] as String,
          colorKey: c[3] as String,
          sortOrder: order++,
        ),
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

    final recurring = <Recurring>[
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

    final starts = [
      for (final p in ref['periods'] as List)
        (DateTime.parse(p['start'] as String), Money(p['baseBudget'] as int)),
    ];
    final periods = <BudgetPeriod>[
      for (var i = 0; i < starts.length; i++)
        BudgetPeriod(
          id: 'p_${_ymd(starts[i].$1)}',
          range: periodContaining(starts[i].$1, 1), // demo month start: 1
          baseBudget: starts[i].$2,
          // Closed months already had their month-end (in the data).
          monthEndDone: i + 1 < starts.length,
        ),
    ];

    // Transactions. A paid recurring expense points at its occurrence.
    final paidBy = <String, String>{}; // "r5|2026-11" → transaction id
    final transactions = <Txn>[];
    for (final t in json['transactions'] as List) {
      final recurringId = t['recurringId'] as String?;
      final month = t['occurrence'] as String?;
      String? occurrenceId;
      if (recurringId != null && month != null) {
        paidBy['$recurringId|$month'] = t['id'] as String;
        occurrenceId = _occurrenceId(recurringId, month, recurring);
      }
      final category = t['category'] as String?;
      final receipt = t['receipt'] as Map<String, dynamic>?;
      transactions.add(
        Txn(
          id: t['id'] as String,
          kind: TxnKind.fromDbName(t['kind'] as String),
          amount: Money(t['amount'] as int),
          date: DateTime.parse(t['date'] as String),
          fromAccountId: t['frm'] as String?,
          toAccountId: t['to'] as String?,
          categoryId: category,
          title: t['merchant'] as String?,
          note: t['note'] as String?,
          countInBudget: t['countInBudget'] as bool?,
          occurrenceId: occurrenceId,
          debtId: t['debtId'] as String?,
          isSystem: (t['system'] as bool?) ?? false,
          items: [
            if (receipt != null)
              for (final (i, item) in (receipt['items'] as List).indexed)
                TxnItem(
                  id: '${t['id']}_$i',
                  name: item[0] as String,
                  amount: Money(item[1] as int),
                  categoryId: category!,
                  sortOrder: i,
                ),
          ],
        ),
      );
    }

    // Occurrences for every period; paid where a payment exists.
    final occurrences = <Occurrence>[
      for (final p in periods)
        for (final r in recurring)
          for (final due in dueDatesInPeriod(r, p.range))
            () {
              final paidTx = paidBy['${r.id}|${_ym(due)}'];
              return Occurrence(
                id: '${r.id}_${_ymd(due)}',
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

    final debts = <Debt>[
      for (final d in ref['debts'] as List)
        Debt(
          id: d['id'] as String,
          kind: DebtKind.fromName(d['kind'] as String),
          person: d['person'] as String,
          icon: d['icon'] as String,
          totalAmount: Money(d['total'] as int),
          dueDate: d['dueDate'] == null
              ? null
              : DateTime.parse(d['dueDate'] as String),
          installments: (d['installments'] as bool?) ?? false,
          recurringId: d['recurringId'] as String?,
          note: d['note'] as String?,
          createdAt: DateTime.parse(d['created'] as String),
        ),
    ];

    return DemoFixture._(
      BudgetData(
        accounts: accounts,
        categories: categories,
        transactions: transactions,
        occurrences: occurrences,
        recurring: recurring,
        debts: debts,
      ),
      periods,
    );
  }

  /// Occurrence id for a recurring payment in month "YYYY-MM".
  static String _occurrenceId(
    String recurringId,
    String month,
    List<Recurring> recurring,
  ) {
    final r = recurring.firstWhere((r) => r.id == recurringId);
    final first = DateTime.parse('$month-01');
    final range = periodContaining(first, 1);
    return '${r.id}_${_ymd(dueDatesInPeriod(r, range).single)}';
  }

  static String _two(int v) => v.toString().padLeft(2, '0');
  static String _ym(DateTime d) => '${d.year}-${_two(d.month)}';
  static String _ymd(DateTime d) => '${_ym(d)}-${_two(d.day)}';
}
