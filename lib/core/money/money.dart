/// An amount of money in **kuruş** (1 lira = 100 kuruş).
///
/// Kanso never uses `double` for money (FINANCIAL_LOGIC §2): every sum and
/// difference is exact integer maths. Division only happens when something
/// is shown (per day, percentages) and follows FINANCIAL_LOGIC §12.
///
/// Pure Dart — no Flutter import, so the budget engine can use it in plain
/// unit tests.
final class Money implements Comparable<Money> {
  const Money(this.kurus);

  /// Whole lira: `Money.lira(28000)` is ₺28.000,00.
  const Money.lira(int lira) : kurus = lira * 100;

  static const Money zero = Money(0);

  /// The amount in kuruş. `₺642,80` → `64280`.
  final int kurus;

  Money operator +(Money other) => Money(kurus + other.kurus);
  Money operator -(Money other) => Money(kurus - other.kurus);
  Money operator -() => Money(-kurus);

  /// Multiply by a whole number (e.g. 4 weekly payments).
  Money times(int factor) => Money(kurus * factor);

  bool operator <(Money other) => kurus < other.kurus;
  bool operator <=(Money other) => kurus <= other.kurus;
  bool operator >(Money other) => kurus > other.kurus;
  bool operator >=(Money other) => kurus >= other.kurus;

  bool get isZero => kurus == 0;
  bool get isNegative => kurus < 0;
  bool get isPositive => kurus > 0;

  Money abs() => Money(kurus.abs());

  /// The smaller / larger of two amounts.
  static Money min(Money a, Money b) => a <= b ? a : b;
  static Money max(Money a, Money b) => a >= b ? a : b;

  /// Adds up a list of amounts (zero for an empty list).
  static Money sum(Iterable<Money> amounts) =>
      amounts.fold(zero, (total, m) => total + m);

  /// Whole lira, rounded **down** (towards minus infinity).
  /// Used for "about ₺485 a day" (FINANCIAL_LOGIC §5.2).
  int get wholeLiraFloor => kurus >= 0 ? kurus ~/ 100 : -((-kurus + 99) ~/ 100);

  /// Whole lira, rounded to the nearest (halves away from zero).
  /// Used for summaries such as "₺788" for ₺787,80 (DESIGN_SYSTEM §4).
  int get wholeLiraRounded =>
      kurus >= 0 ? (kurus + 50) ~/ 100 : -((-kurus + 50) ~/ 100);

  /// This amount as a fraction of [whole] (0 when [whole] is zero). For
  /// bar lengths only — never for money maths.
  double shareOf(Money whole) => whole.isZero ? 0 : kurus / whole.kurus;

  @override
  int compareTo(Money other) => kurus.compareTo(other.kurus);

  @override
  bool operator ==(Object other) => other is Money && other.kurus == kurus;

  @override
  int get hashCode => kurus.hashCode;

  @override
  String toString() => 'Money($kurus)';
}
