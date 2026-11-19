import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/clock.dart';
import '../../core/dates/period_math.dart';
import '../../core/money/money.dart';
import '../../core/widgets/type_switch.dart';
import '../../data/db/database_provider.dart';
import '../../data/repositories/transactions_repository.dart';
import '../../domain/budget/budget_engine.dart';
import '../../domain/models/account.dart';
import '../../domain/models/category.dart';
import '../../domain/models/transaction.dart';
import '../dashboard/dashboard_providers.dart';

/// Everything typed on the Add screen (S11–S16, S33). Kept in memory until
/// the primary button is pressed (INTERACTIONS §0).
class AddForm {
  const AddForm({
    required this.type,
    required this.date,
    this.amount,
    this.categoryId,
    this.accountId = Account.mainId,
    this.fromId = Account.mainId,
    this.toId = Account.savingsId,
    this.budgetSwitch,
    this.note = '',
    this.editId,
    this.dirty = false,
  });

  final TransactionType type;
  final Money? amount;

  /// Main category or subcategory. Null = the type's first category.
  final String? categoryId;

  /// Expense: paid from. Income: received in.
  final String accountId;
  final String fromId;
  final String toId;

  /// "Add to this month's budget". Null = the default for this choice
  /// (FINANCIAL_LOGIC §7.2, §7.3).
  final bool? budgetSwitch;

  /// The calendar day chosen (the time of saving is kept).
  final DateTime date;
  final String note;

  /// Set in edit mode (S33).
  final String? editId;

  /// Something was changed (back asks "Discard changes?").
  final bool dirty;

  bool get isEdit => editId != null;

  AddForm copyWith({
    TransactionType? type,
    Money? amount,
    bool clearAmount = false,
    String? categoryId,
    bool clearCategory = false,
    String? accountId,
    String? fromId,
    String? toId,
    bool? budgetSwitch,
    bool clearSwitch = false,
    DateTime? date,
    String? note,
  }) => AddForm(
    type: type ?? this.type,
    amount: clearAmount ? null : amount ?? this.amount,
    categoryId: clearCategory ? null : categoryId ?? this.categoryId,
    accountId: accountId ?? this.accountId,
    fromId: fromId ?? this.fromId,
    toId: toId ?? this.toId,
    budgetSwitch: clearSwitch ? null : budgetSwitch ?? this.budgetSwitch,
    date: date ?? this.date,
    note: note ?? this.note,
    editId: editId,
    dirty: true,
  );
}

/// How the Add screen was opened: the route's query values
/// (NAVIGATION_MAP §1: type, from, to, edit).
typedef AddArgs = ({String? type, String? from, String? to, String? editId});

/// The form's state and actions. One form per way of opening the screen.
class AddFormController extends Notifier<AddForm> {
  AddFormController(this.args);

  final AddArgs args;

  @override
  AddForm build() => _initial(
    type: args.type,
    from: args.from,
    to: args.to,
    editId: args.editId,
  );

  AddForm _initial({String? type, String? from, String? to, String? editId}) {
    final today = dateOnly(ref.read(clockProvider).now());
    final data = ref.read(dashboardProvider)?.data;
    final original = editId == null ? null : data?.transactionsById[editId];
    if (original != null) {
      return AddForm(
        type: switch (original.kind) {
          TxnKind.income => TransactionType.income,
          TxnKind.transfer => TransactionType.transfer,
          _ => TransactionType.expense,
        },
        amount: original.amount,
        categoryId: original.categoryId,
        accountId:
            (original.kind == TxnKind.income
                ? original.toAccountId
                : original.fromAccountId) ??
            Account.mainId,
        fromId: original.fromAccountId ?? Account.mainId,
        toId: original.toAccountId ?? Account.savingsId,
        budgetSwitch: original.countInBudget,
        date: dateOnly(original.date),
        note: original.note ?? '',
        editId: original.id,
      );
    }
    final t = TransactionType.values.where((v) => v.name == type).firstOrNull;
    var fromId = from ?? Account.mainId;
    // Only "from" given (Move money out of a wallet / goal / account):
    // back into Main bank by default; from Main itself → Savings.
    var toId =
        to ??
        (from != null && from != Account.mainId
            ? Account.mainId
            : Account.savingsId);
    // Only "to Main" given (money back into Main, §7.4): start from Savings.
    if (to != null && from == null && to == Account.mainId) {
      fromId = Account.savingsId;
    }
    if (fromId == toId) toId = Account.mainId;
    return AddForm(
      type:
          t ??
          (from != null || to != null
              ? TransactionType.transfer
              : TransactionType.expense),
      date: today,
      fromId: fromId,
      toId: toId,
    );
  }

  /// Type switch: amount kept, category back to the default, accounts
  /// back to their defaults (INTERACTIONS §3).
  void setType(TransactionType type) {
    if (state.isEdit) return; // locked when editing (S33)
    state = state.copyWith(
      type: type,
      clearCategory: true,
      clearSwitch: true,
      accountId: Account.mainId,
      fromId: Account.mainId,
      toId: Account.savingsId,
    );
  }

  void setAmount(Money? amount) => state = amount == null
      ? state.copyWith(clearAmount: true)
      : state.copyWith(amount: amount);

  void setCategory(String id) =>
      state = state.copyWith(categoryId: id, clearSwitch: true);

  void setAccount(String id) =>
      state = state.copyWith(accountId: id, clearSwitch: true);

  /// Choosing the account already on the other side swaps them
  /// (INTERACTIONS §3).
  void setFrom(String id) => state = id == state.toId
      ? state.copyWith(fromId: id, toId: state.fromId, clearSwitch: true)
      : state.copyWith(fromId: id, clearSwitch: true);

  void setTo(String id) => state = id == state.fromId
      ? state.copyWith(toId: id, fromId: state.toId, clearSwitch: true)
      : state.copyWith(toId: id, clearSwitch: true);

  void swap() => state = state.copyWith(
    fromId: state.toId,
    toId: state.fromId,
    clearSwitch: true,
  );

  void setBudgetSwitch(bool on) => state = state.copyWith(budgetSwitch: on);

  void setDate(DateTime day) => state = state.copyWith(date: dateOnly(day));

  void setNote(String note) => state = state.copyWith(note: note);

  /// Saves (add or edit) — one transaction, one database write.
  /// [preview] is this form's [addPreviewProvider] value (read by the
  /// screen: the preview depends on the form, so the form cannot read it).
  Future<void> save(AddPreview? preview) async {
    if (preview == null || !preview.canSave) return;
    final repo = TransactionsRepository(ref.read(databaseProvider));
    if (state.isEdit) {
      await repo.update(preview.txn);
    } else {
      await repo.add(preview.txn);
    }
  }
}

final addFormProvider = NotifierProvider.autoDispose
    .family<AddFormController, AddForm, AddArgs>(AddFormController.new);

/// What kind of info note a transfer gets (FINANCIAL_LOGIC §7.3).
enum TransferNote {
  /// Main/Cash → Savings or a goal.
  saved,

  /// Main/Cash → wallet.
  wallet,

  /// Main/Cash → Other ("Sent out").
  sentOut,

  /// Into Main/Cash from outside the budget: the budget switch.
  intoBudget,

  /// From Other to anything but Main/Cash.
  fromOther,

  /// No budget effect.
  between,
}

/// The live result of the form: the transaction it would save and the
/// figures before and after (for the info notes), computed by the engine.
class AddPreview {
  const AddPreview({
    required this.txn,
    required this.categories,
    required this.category,
    required this.before,
    required this.after,
    required this.balancesAfter,
    required this.canSave,
    required this.switchShown,
    required this.switchOn,
    required this.transferNote,
    this.walletLeft,
  });

  final Txn txn;

  /// Main categories of the form's type, in the user's order.
  final List<Category> categories;

  /// The chosen (or default) category; null for transfers.
  final Category? category;
  final PeriodFigures before;
  final PeriodFigures after;
  final Map<String, Money> balancesAfter;
  final bool canSave;

  /// The "Add to this month's budget" switch is shown, and its value.
  final bool switchShown;
  final bool switchOn;
  final TransferNote? transferNote;

  /// Moving money out of a wallet: what is left in it (T25 limit).
  final Money? walletLeft;
}

final addPreviewProvider = Provider.autoDispose.family<AddPreview?, AddArgs>((
  ref,
  args,
) {
  final view = ref.watch(dashboardProvider);
  if (view == null) return null;
  final form = ref.watch(addFormProvider(args));
  final data = view.data;
  final now = ref.watch(clockProvider).now();

  final type = switch (form.type) {
    TransactionType.income => CategoryType.income,
    _ => CategoryType.expense,
  };
  final categories = [
    for (final c in data.categories)
      if (c.type == type && c.isMain && !c.isDeleted && !c.isUncategorized) c,
  ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  final category = form.type == TransactionType.transfer
      ? null
      : data.categoriesById[form.categoryId] ?? categories.firstOrNull;

  bool isBudget(String id) => data.isBudgetAccount(id);
  AccountType? typeOf(String id) => data.typeOf(id);

  // The switch (FINANCIAL_LOGIC §7.2, §7.3).
  final income = form.type == TransactionType.income;
  final transfer = form.type == TransactionType.transfer;
  final switchShown = income
      ? isBudget(form.accountId)
      : transfer && isBudget(form.toId) && !isBudget(form.fromId);
  final defaultOn = income
      ? category?.id !=
            'salary' // OFF for Salary, ON for the rest (O-6)
      : true;
  final switchOn = switchShown && (form.budgetSwitch ?? defaultOn);

  // Same calendar day as chosen; today keeps the current time, so the
  // new row sorts as the newest.
  final day = form.date;
  final date = day == dateOnly(now)
      ? now
      : DateTime(day.year, day.month, day.day, 12);
  final amount = form.amount ?? Money.zero;
  final original = data.transactionsById[form.editId];
  final txn = Txn(
    id: form.editId ?? const Uuid().v4(),
    kind: switch (form.type) {
      TransactionType.expense => TxnKind.expense,
      TransactionType.income => TxnKind.income,
      TransactionType.transfer => TxnKind.transfer,
    },
    amount: amount,
    date: date,
    fromAccountId: income
        ? null
        : transfer
        ? form.fromId
        : form.accountId,
    toAccountId: income
        ? form.accountId
        : transfer
        ? form.toId
        : null,
    categoryId: category?.id == null
        ? null
        : (form.categoryId != null &&
                  data.mainCategoryOf(form.categoryId!) == category!.id
              ? form.categoryId
              : category!.id),
    title: original?.title,
    note: form.note.trim().isEmpty ? null : form.note.trim(),
    countInBudget: switchShown ? switchOn : null,
    occurrenceId: original?.occurrenceId,
    debtId: original?.debtId,
    items: original?.items ?? const [],
  );

  final others = [
    for (final t in data.transactions)
      if (t.id != form.editId) t,
  ];
  final beforeEngine = BudgetEngine(data.copyWith(transactions: others));
  final afterEngine = BudgetEngine(
    data.copyWith(transactions: [...others, txn]),
  );
  final before = beforeEngine.periodFigures(view.period, today: now);
  final after = afterEngine.periodFigures(view.period, today: now);

  TransferNote? note;
  Money? walletLeft;
  if (transfer) {
    final from = form.fromId;
    final to = form.toId;
    final toType = typeOf(to);
    note = isBudget(from)
        ? switch (toType) {
            AccountType.savings || AccountType.goal => TransferNote.saved,
            AccountType.wallet => TransferNote.wallet,
            AccountType.other => TransferNote.sentOut,
            _ => TransferNote.between,
          }
        : isBudget(to)
        ? TransferNote.intoBudget
        : typeOf(from) == AccountType.other
        ? TransferNote.fromOther
        : TransferNote.between;
    if (typeOf(from) == AccountType.wallet) {
      walletLeft = beforeEngine.wallet(from).remaining;
    }
  }

  final validAmount = amount.isPositive;
  final validTransfer =
      !transfer ||
      (form.fromId != form.toId &&
          !(typeOf(form.fromId) == AccountType.other &&
              typeOf(form.toId) == AccountType.other) &&
          (walletLeft == null || amount <= walletLeft));
  return AddPreview(
    txn: txn,
    categories: categories,
    category: category,
    before: before,
    after: after,
    balancesAfter: afterEngine.balances,
    canSave: validAmount && validTransfer && (transfer || category != null),
    switchShown: switchShown,
    switchOn: switchOn,
    transferNote: note,
    walletLeft: walletLeft,
  );
});
