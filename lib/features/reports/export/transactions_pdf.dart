import 'dart:typed_data';
import 'dart:ui' show Color;

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/kanso_colors.dart';
import '../../../core/locale_case.dart';
import '../../../core/money/money_format.dart';
import '../../../domain/budget/budget_data.dart';
import '../../../domain/export/export_scope.dart';
import '../../../domain/models/transaction.dart';
import 'transactions_csv.dart';

/// The fonts the PDF is written with. Inter (bundled in the app, SIL OFL)
/// has every Turkish letter (ç ğ ı İ ö ş ü) and ₺, so nothing is missing
/// whatever the phone's own fonts are.
class PdfFonts {
  const PdfFonts({required this.text, required this.title});

  /// assets/fonts/Inter-Variable.ttf
  final ByteData text;

  /// assets/fonts/Fraunces-Variable.ttf (headings, like the app).
  final ByteData title;
}

/// "Export my data" as PDF (Part B item 7, 25 Nov 2026): a title, the
/// scope, money in / out and one table row per transaction, oldest first.
/// The same descriptions as the CSV (TransactionsCsv); amounts formatted
/// as in the app ("−₺642,80"). No money is calculated here except the two
/// totals, which come from the domain (exportTotals).
class TransactionsPdf {
  TransactionsPdf(this.data, this.l10n, this.fonts, {required this.locale});

  final BudgetData data;
  final AppLocalizations l10n;
  final PdfFonts fonts;
  final String locale;

  static const double _margin = 32;
  static const double _titleSize = 22;
  static const double _textSize = 9;
  static const double _smallSize = 8;
  static const double _gap = 12;

  /// Wide enough for "30 Kas 2026" on one line (seen wrapping on the
  /// phone at 58).
  static const double _dateColumn = 70;

  static PdfColor _pdf(Color c) => PdfColor.fromInt(c.toARGB32());
  static final PdfColor _ink = _pdf(KansoColors.light.textPrimary);
  static final PdfColor _muted = _pdf(KansoColors.light.textSecondary);
  static final PdfColor _line = _pdf(KansoColors.light.divider);
  static final PdfColor _forest = _pdf(KansoColors.light.primary);
  static final PdfColor _in = _pdf(KansoColors.light.positive);

  Future<Uint8List> bytes({
    required ExportScope scope,
    required String scopeLabel,
    required DateTime created,
  }) {
    final text = pw.Font.ttf(fonts.text);
    final title = pw.Font.ttf(fonts.title);
    final csv = TransactionsCsv(data, l10n);
    final rows = transactionsIn(data.transactions, scope);
    final totals = exportTotals(rows);
    final day = DateFormat('d MMM y', locale);

    final doc = pw.Document(
      title: l10n.pdfTitle,
      creator: 'Kanso',
      theme: pw.ThemeData.withFont(base: text, bold: text),
    );

    pw.Widget cell(String s, {bool right = false, PdfColor? color}) =>
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 3),
          child: pw.Text(
            s,
            textAlign: right ? pw.TextAlign.right : pw.TextAlign.left,
            style: pw.TextStyle(fontSize: _textSize, color: color ?? _ink),
          ),
        );

    pw.Widget head(String s, {bool right = false}) => pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 3),
      child: pw.Text(
        s.toUpperCaseIn(locale),
        textAlign: right ? pw.TextAlign.right : pw.TextAlign.left,
        style: pw.TextStyle(fontSize: _smallSize, color: _muted),
      ),
    );

    pw.Widget figure(String label, String value, {PdfColor? color}) =>
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              label,
              style: pw.TextStyle(fontSize: _smallSize, color: _muted),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              value,
              style: pw.TextStyle(
                font: title,
                fontSize: 14,
                color: color ?? _ink,
              ),
            ),
          ],
        );

    String account(Txn t) {
      final from = data.accountsById[t.fromAccountId]?.name;
      final to = data.accountsById[t.toAccountId]?.name;
      if (from != null && to != null) return '$from → $to';
      return from ?? to ?? '';
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(_margin),
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            l10n.pdfPage(context.pageNumber, context.pagesCount),
            style: pw.TextStyle(fontSize: _smallSize, color: _muted),
          ),
        ),
        build: (context) => [
          pw.Text(
            'Kanso',
            style: pw.TextStyle(font: title, fontSize: 12, color: _forest),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            l10n.pdfTitle,
            style: pw.TextStyle(font: title, fontSize: _titleSize, color: _ink),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            '$scopeLabel · ${l10n.pdfCreated(day.format(created))}',
            style: pw.TextStyle(fontSize: _textSize, color: _muted),
          ),
          pw.SizedBox(height: _gap * 1.5),
          pw.Row(
            children: [
              pw.Expanded(
                child: figure(
                  l10n.pdfMoneyIn,
                  MoneyFormat.full(totals.moneyIn),
                  color: _in,
                ),
              ),
              pw.Expanded(
                child: figure(
                  l10n.pdfMoneyOut,
                  MoneyFormat.full(totals.moneyOut),
                ),
              ),
              pw.Expanded(child: figure(l10n.pdfCount, '${rows.length}')),
            ],
          ),
          pw.SizedBox(height: _gap * 1.5),
          pw.Table(
            columnWidths: const {
              0: pw.FixedColumnWidth(_dateColumn),
              1: pw.FlexColumnWidth(3),
              2: pw.FlexColumnWidth(2.4),
              3: pw.FlexColumnWidth(2.4),
              4: pw.FixedColumnWidth(78),
            },
            border: pw.TableBorder(
              horizontalInside: pw.BorderSide(color: _line, width: .5),
              bottom: pw.BorderSide(color: _line, width: .5),
            ),
            children: [
              pw.TableRow(
                repeat: true,
                decoration: pw.BoxDecoration(
                  border: pw.Border(
                    bottom: pw.BorderSide(color: _muted, width: .5),
                  ),
                ),
                children: [
                  head(l10n.csvDate),
                  head(l10n.csvDescription),
                  head(l10n.csvCategory),
                  head(l10n.pdfAccount),
                  head(l10n.csvAmount, right: true),
                ],
              ),
              for (final t in rows)
                pw.TableRow(
                  children: [
                    cell(day.format(t.date)),
                    cell(
                      t.title ?? csv.categoryText(t) ?? csv.typeLabel(t.kind),
                    ),
                    cell(csv.categoryText(t) ?? csv.typeLabel(t.kind)),
                    cell(account(t)),
                    cell(
                      MoneyFormat.full(t.amount, sign: _sign(t.kind)),
                      right: true,
                      color: _sign(t.kind) == MoneySign.income ? _in : null,
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
    return doc.save();
  }

  /// "−" for money out, "+" for money in, none for moves.
  static MoneySign _sign(TxnKind kind) => switch (kind) {
    TxnKind.expense || TxnKind.lend || TxnKind.debtPay => MoneySign.expense,
    TxnKind.income || TxnKind.debtReceive => MoneySign.income,
    _ => MoneySign.none,
  };
}
