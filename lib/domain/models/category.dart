import '../../core/money/money.dart';

enum CategoryType {
  expense,
  income;

  static CategoryType fromName(String name) =>
      CategoryType.values.firstWhere((t) => t.name == name);
}

/// An expense or income category (DATA_MODEL §2.2). One level of
/// subcategories: a subcategory has a [parentId].
class Category {
  const Category({
    required this.id,
    required this.type,
    required this.name,
    required this.icon,
    required this.colorKey,
    this.parentId,
    this.monthlyLimit,
    this.sortOrder = 0,
    this.systemKey,
    this.deletedAt,
  });

  /// [systemKey] of the automatic "Uncategorized" category.
  static const String uncategorizedKey = 'uncategorized';

  final String id;
  final CategoryType type;
  final String name;
  final String icon;

  /// Palette key ("forest", "plum"…). Subcategories use the parent's.
  final String colorKey;
  final String? parentId;

  /// Main expense categories only; null = "No limit".
  final Money? monthlyLimit;
  final int sortOrder;
  final String? systemKey;
  final DateTime? deletedAt;

  bool get isMain => parentId == null;
  bool get isUncategorized => systemKey == uncategorizedKey;
  bool get isDeleted => deletedAt != null;

  Category copyWith({
    String? name,
    String? icon,
    String? colorKey,
    String? parentId,
    Money? monthlyLimit,
    int? sortOrder,
    DateTime? deletedAt,
  }) => Category(
    id: id,
    type: type,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    colorKey: colorKey ?? this.colorKey,
    parentId: parentId ?? this.parentId,
    monthlyLimit: monthlyLimit ?? this.monthlyLimit,
    sortOrder: sortOrder ?? this.sortOrder,
    systemKey: systemKey,
    deletedAt: deletedAt ?? this.deletedAt,
  );
}
