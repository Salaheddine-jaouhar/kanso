import 'dart:convert';

import '../../../app/l10n/app_localizations.dart';
import '../../../core/dates/period_math.dart';
import '../../../domain/budget/budget_data.dart';
import '../../../domain/models/account.dart';
import '../../../domain/models/transaction.dart';

/// Builds the "Export → CSV (Excel)" file: one row per transaction, oldest
/// first (M9-EXPORT, 20 Nov 2026 — replaces the display-only Export of
/// DEC-10 for CSV; PDF stays display-only).
///
/// Made to open straight in Excel. Excel splits a CSV with the PC's own
/// regional settings, so the format follows the app's language
/// (Salaheddine, 25 Nov 2026 — checked in Excel set to English):
/// - Turkish: `;` between columns, decimal comma ("-642,80"), 13.11.2026
///   (Turkish Excel);
/// - English: `,` between columns, decimal point ("-642.80"), 2026-11-13
///   (English Excel; ISO dates are read as dates);
/// - always UTF-8 with a byte-order mark, so "ş", "ğ" and "₺" show
///   correctly; amounts are plain numbers without thousands separators, so
///   Excel can add them up; money out is negative.
///
/// No money is calculated here: amounts are copied from the kuruş values.
class TransactionsCsv {
  TransactionsCsv(this.data, this.l10n);

  final BudgetData data;
  final AppLocalizations l10n;

  /// Turkish Excel or English Excel conventions (see above).
  late final bool _turkish = l10n.localeName.startsWith('tr');
  late final String _separator = _turkish ? ';' : ',';
  late final String _decimal = _turkish ? ',' : '.';
  static const String _newLine = '\r\n';
  static const String _bom = '﻿';

  /// The file's bytes. [range] null = every transaction; with
  /// [includeWallets] false, transactions that touch a wallet are left
  /// out (the "Wallet transactions" switch of the Export sheet).
  List<int> bytes({PeriodRange? range, bool includeWallets = true}) =>
      utf8.encode(text(range: range, includeWallets: includeWallets));

  String text({PeriodRange? range, bool includeWallets = true}) {
    bool isWallet(String? id) => data.typeOf(id) == AccountType.wallet;
    final rows = [
      for (final t in data.transactions)
        if ((range == null || range.contains(t.date)) &&
            (includeWallets ||
                !(isWallet(t.fromAccountId) || isWallet(t.toAccountId))))
          t,
    ]..sort((a, b) => a.date.compareTo(b.date));

    final out = StringBuffer(_bom)
      ..write(
        _line([
          l10n.csvDate,
          l10n.csvType,
          l10n.csvDescription,
          l10n.csvCategory,
          l10n.csvFrom,
          l10n.csvTo,
          l10n.csvAmount,
          l10n.csvNote,
        ]),
      );
    for (final t in rows) {
      out.write(
        _line([
          _date(t.date),
          typeLabel(t.kind),
          t.title ?? categoryText(t) ?? typeLabel(t.kind),
          categoryText(t) ?? '',
          data.accountsById[t.fromAccountId]?.name ?? '',
          data.accountsById[t.toAccountId]?.name ?? '',
          _amount(t),
          t.note ?? '',
        ]),
      );
    }
    return out.toString();
  }

  String _line(List<String> cells) =>
      '${cells.map(_escape).join(_separator)}$_newLine';

  /// Quotes a cell that contains the separator, a quote or a line break
  /// (RFC 4180).
  String _escape(String cell) {
    // Separator, quote, carriage return (13) or line feed (10).
    final special = [
      _separator,
      '"',
      String.fromCharCode(13),
      String.fromCharCode(10),
    ];
    if (!special.any(cell.contains)) return cell;
    return '"${cell.replaceAll('"', '""')}"';
  }

  String _date(DateTime d) => _turkish
      ? '${_two(d.day)}.${_two(d.month)}.${d.year}'
      : '${d.year}-${_two(d.month)}-${_two(d.day)}';

  static String _two(int v) => v.toString().padLeft(2, '0');

  /// "-642,80" / "-642.80" for money out, "28000,00" for money in or moved.
  String _amount(Txn t) {
    final out = switch (t.kind) {
      TxnKind.expense || TxnKind.lend || TxnKind.debtPay => true,
      _ => false,
    };
    final signed = out ? -t.amount.kurus : t.amount.kurus;
    final k = signed.abs();
    return '${signed < 0 ? '-' : ''}${k ~/ 100}$_decimal${_two(k % 100)}';
  }

  String typeLabel(TxnKind kind) => switch (kind) {
    TxnKind.expense => l10n.typeExpense,
    TxnKind.income => l10n.typeIncome,
    TxnKind.transfer => l10n.typeTransfer,
    TxnKind.openingBalance => l10n.txnStartingBalance,
    TxnKind.monthEnd => l10n.txnMonthEndLeftover,
    TxnKind.lend => l10n.csvTypeLend,
    TxnKind.debtReceive => l10n.csvTypeDebtReceive,
    TxnKind.debtPay => l10n.csvTypeDebtPay,
    TxnKind.adjustment => l10n.csvTypeAdjustment,
  };

  /// "Food / Groceries"; a receipt lists each category once (CSV and PDF).
  String? categoryText(Txn t) {
    final ids = t.items.isEmpty
        ? [?t.categoryId]
        : {for (final i in t.items) i.categoryId}.toList();
    if (ids.isEmpty) return null;
    return ids.map(_categoryName).join(', ');
  }

  String _categoryName(String id) {
    final c = data.categoriesById[id];
    if (c == null || c.isUncategorized) return l10n.categoryUncategorized;
    final parent = c.parentId == null ? null : data.categoriesById[c.parentId];
    return parent == null ? c.name : '${parent.name} / ${c.name}';
  }
}
