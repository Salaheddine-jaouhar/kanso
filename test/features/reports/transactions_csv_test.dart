import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:kanso/app/l10n/app_localizations.dart';
import 'package:kanso/core/dates/period_math.dart';
import 'package:kanso/domain/models/account.dart';
import 'package:kanso/features/reports/export/export_actions.dart';
import 'package:kanso/features/reports/export/transactions_csv.dart';
import 'package:test/test.dart';

import '../../helpers/demo_budget_data.dart';

void main() {
  final demo = DemoFixture.load();
  final en = lookupAppLocalizations(const Locale('en'));
  final tr = lookupAppLocalizations(const Locale('tr'));
  final november = demo.november.range;

  // The format follows the app language: Excel splits a CSV with the
  // PC's regional settings (Salaheddine, 25 Nov 2026; checked in Excel).

  test('UTF-8 with a byte-order mark and CRLF lines, in both languages', () {
    for (final l10n in [en, tr]) {
      final bytes = TransactionsCsv(demo.data, l10n).bytes(range: november);
      expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
      expect(utf8.decode(bytes.skip(3).toList()), contains('\r\n'));
    }
  });

  test('English (English Excel): "," columns, decimal point, ISO dates', () {
    final text = TransactionsCsv(demo.data, en).text(range: november);
    expect(
      text.split('\r\n').first,
      contains('Date,Type,Description,Category,From,To,Amount (₺),Note'),
    );
    expect(
      text,
      contains('2026-11-01,Income,Salary,Salary,,Main bank,28000.00,'),
    );
    expect(text, contains(',Lent,Lent to Ahmet,,Savings,,-1500.00,'));
    expect(text, contains('2026-11-13,Expense,Migros,Food / Groceries,'));
    expect(text, contains(',-642.80,'));
  });

  test('Turkish (Turkish Excel): ";" columns, decimal comma, 13.11.2026', () {
    final text = TransactionsCsv(demo.data, tr).text(range: november);
    expect(
      text,
      contains('Tarih;Tür;Açıklama;Kategori;Nereden;Nereye;Tutar (₺);Not'),
    );
    expect(text, contains(';Gelir;'));
    expect(text, contains(';Gider;'));
    expect(text, contains('01.11.2026;Gelir;'));
    expect(text, contains(';28000,00;'));
    expect(text, contains(';-642,80;'));
  });

  test('period filter and oldest first', () {
    final lines = TransactionsCsv(
      demo.data,
      en,
    ).text(range: november).trim().split('\r\n').skip(1).toList();
    expect(lines, isNotEmpty);
    expect(lines.every((l) => l.startsWith('2026-11-')), isTrue);
    expect(lines.first, startsWith('2026-11-01'));
  });

  test('"Wallet transactions" off leaves out every wallet row', () {
    final all = TransactionsCsv(demo.data, en).text(range: november);
    final noWallets = TransactionsCsv(
      demo.data,
      en,
    ).text(range: november, includeWallets: false);
    final wallet = demo.data.accountsById.values
        .firstWhere((a) => a.type == AccountType.wallet)
        .name;
    expect(all, contains(',$wallet,'));
    expect(noWallets, isNot(contains(',$wallet,')));
    expect(noWallets.length, lessThan(all.length));
  });

  test('cells with the separator or quotes are quoted (8 cells a row)', () {
    for (final (l10n, sep) in [(en, ','), (tr, ';')]) {
      final text = TransactionsCsv(demo.data, l10n).text();
      for (final line in text.split('\r\n').skip(1)) {
        if (line.isEmpty) continue;
        final unquoted = line.replaceAll(RegExp(r'"([^"]|"")*"'), 'x');
        expect(sep.allMatches(unquoted).length + 1, 8, reason: line);
      }
    }
  });

  test('file names', () {
    final today = DateTime(2026, 11, 20);
    expect(
      ExportActions.fileName(november, demo: false, today: today),
      'kanso_2026-11.csv',
    );
    expect(
      ExportActions.fileName(
        PeriodRange(DateTime(2026, 6), DateTime(2026, 12)),
        demo: true,
        today: today,
      ),
      'kanso_demo_2026-06-01_2026-11-30.csv',
    );
    expect(
      ExportActions.fileName(null, demo: false, today: today),
      'kanso_all_2026-11-20.csv',
    );
  });
}
