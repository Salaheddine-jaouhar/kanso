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

  test('UTF-8 with a byte-order mark, ";" columns, CRLF lines', () {
    final bytes = TransactionsCsv(demo.data, en).bytes(range: november);
    expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
    final text = utf8.decode(bytes.skip(3).toList());
    expect(
      text.split('\r\n').first,
      'Date;Type;Description;Category;From;To;Amount (₺);Note',
    );
  });

  test('money out is negative, in is positive, comma decimals, no dots', () {
    final text = TransactionsCsv(demo.data, en).text(range: november);
    expect(
      text,
      contains('01.11.2026;Income;Salary;Salary;;Main bank;28000,00;'),
    );
    expect(text, contains(';Lent;Lent to Ahmet;;Savings;;-1500,00;'));
    expect(text, contains('13.11.2026;Expense;Migros;Food / Groceries;'));
    expect(text, contains(';-642,80;'));
  });

  test('period filter and oldest first', () {
    final lines = TransactionsCsv(
      demo.data,
      en,
    ).text(range: november).trim().split('\r\n').skip(1).toList();
    expect(lines, isNotEmpty);
    expect(lines.every((l) => l.contains('.11.2026;')), isTrue);
    expect(lines.first, startsWith('01.11.2026'));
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
    expect(all, contains(';$wallet;'));
    expect(noWallets, isNot(contains(';$wallet;')));
    expect(noWallets.length, lessThan(all.length));
  });

  test('Turkish headers and types', () {
    final text = TransactionsCsv(demo.data, tr).text(range: november);
    expect(
      text,
      contains('Tarih;Tür;Açıklama;Kategori;Nereden;Nereye;Tutar (₺);Not'),
    );
    expect(text, contains(';Gelir;'));
    expect(text, contains(';Gider;'));
  });

  test('cells with ";" or quotes are quoted', () {
    // Every row of the whole demo has 8 cells once quoted cells (which
    // may contain ";") are taken as one.
    final text = TransactionsCsv(demo.data, en).text();
    for (final line in text.split('\r\n').skip(1)) {
      if (line.isEmpty) continue;
      final unquoted = line.replaceAll(RegExp(r'"([^"]|"")*"'), 'x');
      expect(';'.allMatches(unquoted).length + 1, 8, reason: line);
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
