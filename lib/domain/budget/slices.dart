/// The parts "used" is made of: Fixed bills, Saved, spent categories and
/// the built-in spent slices (FINANCIAL_LOGIC §10). Used by the donut,
/// Reports "Where it went" and Activity labels.
sealed class Slice {
  const Slice();
}

/// Recurring payments (`fixedBills`).
class FixedBillsSlice extends Slice {
  const FixedBillsSlice();

  @override
  bool operator ==(Object other) => other is FixedBillsSlice;

  @override
  int get hashCode => 1;

  @override
  String toString() => 'FixedBills';
}

/// Money moved from Main/Cash to Savings or a goal, incl. month-end.
class SavedSlice extends Slice {
  const SavedSlice();

  @override
  bool operator ==(Object other) => other is SavedSlice;

  @override
  int get hashCode => 2;

  @override
  String toString() => 'Saved';
}

/// Spending in one **main** category (subcategories included).
class CategorySlice extends Slice {
  const CategorySlice(this.categoryId);

  final String categoryId;

  @override
  bool operator ==(Object other) =>
      other is CategorySlice && other.categoryId == categoryId;

  @override
  int get hashCode => categoryId.hashCode;

  @override
  String toString() => 'Category($categoryId)';
}

/// The built-in parts of `spent` that are not categories [DEC-7].
enum SystemSpend {
  /// Manual debt pay-backs from Main/Cash.
  debtPayments,

  /// Main/Cash → Other, and lending from Main/Cash [DEC-B].
  sentOut,

  /// Main/Cash → a wallet [DEC-W].
  wallets,
}

class SystemSlice extends Slice {
  const SystemSlice(this.kind);

  final SystemSpend kind;

  @override
  bool operator ==(Object other) => other is SystemSlice && other.kind == kind;

  @override
  int get hashCode => kind.hashCode + 10;

  @override
  String toString() => 'System(${kind.name})';
}
