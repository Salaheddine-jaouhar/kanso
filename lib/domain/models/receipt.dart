import '../../core/money/money.dart';

/// The scanned receipt behind a transaction (DATA_MODEL §2.6). The lines
/// themselves are the transaction's items.
class Receipt {
  const Receipt({
    required this.id,
    required this.transactionId,
    required this.merchant,
    required this.receiptDate,
    required this.itemsTotal,
    this.printedTotal,
    this.imagePath,
    this.savedItemsTotal = false,
  });

  final String id;
  final String transactionId;
  final String merchant;
  final DateTime receiptDate;

  /// The total printed on the receipt, if it could be read.
  final Money? printedTotal;

  /// Σ of the items.
  final Money itemsTotal;

  /// Copy of the photo (Milestone 8).
  final String? imagePath;

  /// Saved although the items did not match the printed total (DEC-F).
  final bool savedItemsTotal;
}
