// The demo receipt (DATA_MODEL §4.6, DEC-8): in demo mode the shutter
// "reads" this instead of a photo, so Review shows the designed result.
// PURE DART, read from the same bundled demo file.

import 'dart:convert';

import '../../core/money/money.dart';
import '../../domain/models/transaction.dart';
import '../../domain/receipts/receipt_draft.dart';

class DemoReceipt {
  const DemoReceipt({
    required this.merchant,
    required this.date,
    required this.total,
    required this.accountId,
    required this.items,
  });

  final String merchant;
  final DateTime date;
  final Money total;
  final String accountId;

  /// (name, price, category id or null, confidence) as designed.
  final List<(String, Money, String?, ItemConfidence)> items;

  /// Reads `reference.demoReceipt` from the demo file's text.
  static DemoReceipt parse(String jsonText) {
    final ref =
        (jsonDecode(jsonText) as Map<String, dynamic>)['reference']
            as Map<String, dynamic>;
    final r = ref['demoReceipt'] as Map<String, dynamic>;
    return DemoReceipt(
      merchant: r['merchant'] as String,
      date: DateTime.parse(r['date'] as String),
      total: Money(r['total'] as int),
      accountId: r['paidFrom'] as String,
      items: [
        for (final i in r['items'] as List)
          (
            i['name'] as String,
            Money(i['price'] as int),
            i['category'] as String?,
            ItemConfidence.fromDbName(i['confidence'] as String),
          ),
      ],
    );
  }

  /// The Review draft. [newId] gives each line its own id.
  /// [rename] turns an item name into the app's language (M10-DEMO-TR).
  ReceiptDraft toDraft(
    String Function() newId, {
    String Function(String name)? rename,
  }) => ReceiptDraft(
    merchant: merchant,
    date: date,
    printedTotal: total,
    accountId: accountId,
    items: [
      for (final (name, price, category, confidence) in items)
        DraftItem(
          id: newId(),
          name: rename == null ? name : rename(name),
          amount: price,
          categoryId: category,
          confidence: confidence,
        ),
    ],
  );
}
