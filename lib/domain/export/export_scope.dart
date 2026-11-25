import '../../core/dates/period_math.dart';
import '../../core/money/money.dart';
import '../models/transaction.dart';

/// What "Export my data" includes (Part B item 7, 25 Nov 2026).
sealed class ExportScope {
  const ExportScope();

  /// The days included; null = every transaction.
  PeriodRange? get range;
}

/// Every transaction.
class ExportAll extends ExportScope {
  const ExportAll();

  @override
  PeriodRange? get range => null;
}

/// One calendar month (1st to last day), whatever the budget start day.
class ExportMonth extends ExportScope {
  ExportMonth(DateTime anyDay) : month = DateTime(anyDay.year, anyDay.month);

  final DateTime month;

  @override
  PeriodRange get range =>
      PeriodRange(month, DateTime(month.year, month.month + 1));
}

/// From [from] to [to], both days included (swapped if given backwards).
class ExportRange extends ExportScope {
  ExportRange(DateTime a, DateTime b)
    : from = dateOnly(a.isAfter(b) ? b : a),
      to = dateOnly(a.isAfter(b) ? a : b);

  final DateTime from;
  final DateTime to;

  @override
  PeriodRange get range => PeriodRange(from, addDays(to, 1));
}

/// The week (Monday to Sunday) that contains [anyDay].
class ExportWeek extends ExportScope {
  ExportWeek(DateTime anyDay)
    : monday = addDays(dateOnly(anyDay), -(anyDay.weekday - DateTime.monday));

  final DateTime monday;
  DateTime get sunday => addDays(monday, 6);

  @override
  PeriodRange get range => PeriodRange(monday, addDays(monday, 7));
}

/// The transactions of [scope], oldest first.
List<Txn> transactionsIn(Iterable<Txn> all, ExportScope scope) {
  final r = scope.range;
  return [
    for (final t in all)
      if (r == null || r.contains(t.date)) t,
  ]..sort((a, b) => a.date.compareTo(b.date));
}

/// Money in / money out of exported rows, as Activity counts a day
/// (income and money back in; expenses, lending and debt payments out;
/// transfers, starting balances and month-end moves neither).
({Money moneyIn, Money moneyOut}) exportTotals(Iterable<Txn> rows) {
  var moneyIn = Money.zero;
  var moneyOut = Money.zero;
  for (final t in rows) {
    switch (t.kind) {
      case TxnKind.income || TxnKind.debtReceive:
        moneyIn += t.amount;
      case TxnKind.expense || TxnKind.lend || TxnKind.debtPay:
        moneyOut += t.amount;
      default:
        break;
    }
  }
  return (moneyIn: moneyIn, moneyOut: moneyOut);
}
