import '../../core/money/money.dart';
import '../models/account.dart';
import '../models/transaction.dart';
import 'category_suggester.dart';
import 'receipt_parser.dart';

/// One line on Review receipt, before anything is saved (S23–S26).
class DraftItem {
  const DraftItem({
    required this.id,
    required this.name,
    required this.amount,
    required this.confidence,
    this.categoryId,
    this.remember = false,
  });

  final String id;
  final String name;
  final Money amount;

  /// Null while the line "Needs you".
  final String? categoryId;
  final ItemConfidence confidence;

  /// "Remember this" was on when the category was chosen: a rule is saved
  /// when the receipt is confirmed (INTERACTIONS §4).
  final bool remember;

  DraftItem copyWith({
    String? name,
    Money? amount,
    String? categoryId,
    ItemConfidence? confidence,
    bool? remember,
  }) => DraftItem(
    id: id,
    name: name ?? this.name,
    amount: amount ?? this.amount,
    categoryId: categoryId ?? this.categoryId,
    confidence: confidence ?? this.confidence,
    remember: remember ?? this.remember,
  );
}

/// The receipt being reviewed. Lives only in memory until "Confirm & Save"
/// (Review board: "Nothing is saved until you confirm.").
class ReceiptDraft {
  const ReceiptDraft({
    required this.merchant,
    required this.date,
    required this.items,
    this.printedTotal,
    this.accountId = Account.mainId,
    this.imagePath,
    this.editTransactionId,
    this.receiptId,
    this.edited = false,
  });

  /// Builds the draft from what the parser read, with a suggested category
  /// per line. A missing or future date becomes [now] [DERIVED].
  factory ReceiptDraft.fromParsed(
    ParsedReceipt parsed,
    CategorySuggester suggester, {
    required DateTime now,
    required String Function() newId,
    String? imagePath,
  }) {
    final read = parsed.date;
    return ReceiptDraft(
      merchant: parsed.merchant ?? '',
      date: read == null || read.isAfter(now) ? now : read,
      printedTotal: parsed.total,
      imagePath: imagePath,
      items: [
        for (final p in parsed.items)
          () {
            final s = suggester.suggest(p.name, ocrConfidence: p.confidence);
            return DraftItem(
              id: newId(),
              name: p.name,
              amount: p.amount,
              categoryId: s.categoryId,
              confidence: s.confidence,
            );
          }(),
      ],
    );
  }

  final String merchant;

  /// Receipt date and time; the transaction is saved on it.
  final DateTime date;

  /// The total printed on the receipt; null when it could not be read.
  final Money? printedTotal;
  final List<DraftItem> items;
  final String accountId;
  final String? imagePath;

  /// Set when an existing receipt transaction is edited (S33).
  final String? editTransactionId;
  final String? receiptId;

  /// Something was changed by hand ("Discard?" on Rescan / back).
  final bool edited;

  Money get itemsTotal => Money.sum(items.map((i) => i.amount));

  /// Printed total − items total: positive = "Missing", negative =
  /// "Extra" (S24). Zero or null when there is nothing to show.
  Money? get difference =>
      printedTotal == null ? null : printedTotal! - itemsTotal;

  bool get totalsMatch => difference == null || difference!.isZero;

  int get needsYouCount => items.where((i) => i.categoryId == null).length;

  ReceiptDraft copyWith({
    String? merchant,
    DateTime? date,
    Money? printedTotal,
    List<DraftItem>? items,
    String? accountId,
    bool? edited,
  }) => ReceiptDraft(
    merchant: merchant ?? this.merchant,
    date: date ?? this.date,
    printedTotal: printedTotal ?? this.printedTotal,
    items: items ?? this.items,
    accountId: accountId ?? this.accountId,
    imagePath: imagePath,
    editTransactionId: editTransactionId,
    receiptId: receiptId,
    edited: edited ?? this.edited,
  );
}
