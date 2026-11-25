import '../../core/icons/kanso_icon.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../domain/budget/budget_data.dart';
import '../../domain/models/recurring.dart';
import '../../core/icons/icon_library.dart';

/// The icon of a recurring payment: a debt installment shows the debt's
/// icon (bank), otherwise its main category's icon.
KansoIconData recurringIconOf(Recurring r, BudgetData data) {
  final debtIcon = data.debts.where((d) => d.id == r.debtId).firstOrNull?.icon;
  final category = data.categoriesById[data.mainCategoryOf(r.categoryId)];
  return iconNamed(debtIcon ?? category?.icon ?? '') ?? KansoIcons.receipt;
}
