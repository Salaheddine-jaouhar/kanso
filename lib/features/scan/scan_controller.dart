import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/app_preferences.dart';
import '../../app/demo_language.dart';
import '../../data/demo/demo_names.dart';
import '../../app/app_mode.dart';
import '../../core/clock.dart';
import '../../core/logging.dart';
import '../../core/money/money.dart';
import '../../data/db/database_provider.dart';
import '../../data/db/default_data.dart';
import '../../data/repositories/rules_repository.dart';
import '../../data/repositories/transactions_repository.dart';
import '../../domain/models/category.dart';
import '../../domain/models/receipt.dart';
import '../../domain/models/transaction.dart';
import '../../domain/receipts/category_suggester.dart';
import '../../domain/receipts/ocr_line.dart';
import '../../domain/receipts/receipt_draft.dart';
import '../../domain/receipts/receipt_parser.dart';
import '../dashboard/dashboard_providers.dart';
import 'scan_services.dart';

/// Where the reading ends (INTERACTIONS §4 "OCR result").
enum ScanOutcome { review, failed }

/// What "Confirm & Save" saved: the amount, and whether it was the items
/// total although the receipt said otherwise (DEC-F toast).
typedef SavedReceipt = ({Money amount, bool usedItemsTotal});

/// The scan flow, S20 → S26. Nothing here touches the database until
/// [confirm] (INTERACTIONS §0, ARCHITECTURE §3 "form state").
class ScanState {
  const ScanState({
    this.photoPath,
    this.demo = false,
    this.step = 0,
    this.draft,
  });

  /// The photo in temporary storage (camera or gallery).
  final String? photoPath;

  /// The shutter used the demo receipt (DATA_MODEL §4.6).
  final bool demo;

  /// Reading steps finished (S21): 1 = "Photo captured" … 4 = all done.
  final int step;

  /// The receipt on Review; null before the reading ends.
  final ReceiptDraft? draft;

  ScanState copyWith({
    String? photoPath,
    bool? demo,
    int? step,
    ReceiptDraft? draft,
  }) => ScanState(
    photoPath: photoPath ?? this.photoPath,
    demo: demo ?? this.demo,
    step: step ?? this.step,
    draft: draft ?? this.draft,
  );
}

class ScanController extends Notifier<ScanState> {
  /// Bumped by [cancel]: a reading that started earlier is then ignored.
  int _generation = 0;

  @override
  ScanState build() => const ScanState();

  String _newId() => const Uuid().v4();

  /// A new scan from the camera screen.
  void start() {
    _generation++;
    _dropTemp();
    state = const ScanState();
  }

  /// The photo to read (S20 shutter or Gallery), or the demo receipt.
  void usePhoto(String path) {
    if (state.photoPath != path) _dropTemp();
    state = ScanState(photoPath: path);
  }

  void useDemoReceipt() {
    _dropTemp();
    state = const ScanState(demo: true);
  }

  /// S21 Cancel: stop listening to the reading in progress.
  void cancel() {
    _generation++;
    _dropTemp();
    state = const ScanState();
  }

  /// The camera / gallery photo of this scan is no longer needed (M10:
  /// temporary photos used to pile up in the cache).
  void _dropTemp() =>
      unawaited(ref.read(receiptPhotosProvider).discardTemp(state.photoPath));

  /// Runs the reading steps (INTERACTIONS §4): 1 done at capture, 2 after
  /// the text is recognised, 3 while items are parsed, 4 while categories
  /// are suggested. Each step lasts at least [minStep]. Returns null when
  /// cancelled.
  Future<ScanOutcome?> process({
    required Duration minStep,
    required Duration demoStep,
  }) async {
    final gen = ++_generation;
    bool alive() => gen == _generation;
    state = state.copyWith(step: 1);

    if (state.demo) {
      final demo = await ref.read(demoReceiptLoaderProvider)();
      for (var s = 2; s <= 4; s++) {
        await Future<void>.delayed(demoStep);
        if (!alive()) return null;
        state = state.copyWith(step: s);
      }
      await Future<void>.delayed(minStep);
      if (!alive()) return null;
      final language = appLanguageOf(ref.read(localeProvider));
      state = state.copyWith(
        draft: demo.toDraft(
          _newId,
          rename: (name) => DemoNames.name(name, language),
        ),
      );
      return ScanOutcome.review;
    }

    final path = state.photoPath;
    if (path == null) return ScanOutcome.failed;
    List<OcrLine> lines;
    try {
      lines = await _atLeast(ref.read(textReaderProvider).read(path), minStep);
    } on Object catch (e, st) {
      log.error('OCR failed', e, st);
      lines = const [];
    }
    if (!alive()) return null;
    final parsed = ReceiptParser.parse(buildRows(lines));
    // Counts only: receipt contents stay out of the log.
    log.info(
      'OCR: ${lines.length} lines, ${parsed.items.length} items, '
      'total ${parsed.total == null ? 'not read' : 'read'}',
    );
    state = state.copyWith(step: 2);
    if (parsed.isUnreadable) {
      await Future<void>.delayed(minStep);
      return alive() ? ScanOutcome.failed : null;
    }

    await Future<void>.delayed(minStep);
    if (!alive()) return null;
    state = state.copyWith(step: 3);

    final rules = await _atLeast(
      RulesRepository(ref.read(databaseProvider)).getAll(),
      minStep,
    );
    if (!alive()) return null;
    final view = ref.read(dashboardProvider);
    final categoryIds = {
      for (final c in view?.data.categories ?? const <Category>[])
        if (c.type == CategoryType.expense &&
            !c.isDeleted &&
            !c.isUncategorized)
          c.id,
    };
    final draft = ReceiptDraft.fromParsed(
      parsed,
      CategorySuggester(rules: rules, categoryIds: categoryIds),
      now: ref.read(clockProvider).now(),
      newId: _newId,
      imagePath: path,
    );
    state = state.copyWith(step: 4, draft: draft);
    await Future<void>.delayed(minStep);
    return alive() ? ScanOutcome.review : null;
  }

  static Future<T> _atLeast<T>(Future<T> work, Duration minimum) async {
    final results = await Future.wait<Object?>([
      work,
      Future<void>.delayed(minimum),
    ]);
    return results.first as T;
  }

  // ── Review edits (S23–S26) ─────────────────────────────────────────

  void _edit(ReceiptDraft Function(ReceiptDraft d) change) {
    final d = state.draft;
    if (d == null) return;
    state = state.copyWith(draft: change(d).copyWith(edited: true));
  }

  void setMerchant(String name) => _edit((d) => d.copyWith(merchant: name));

  void setAccount(String id) => _edit((d) => d.copyWith(accountId: id));

  /// S26 Save item: replaces the line with the same id, or adds it. A
  /// line the user has checked counts as "Sure" [DERIVED].
  void saveItem({
    String? id,
    required String name,
    required Money amount,
    String? categoryId,
    bool remember = false,
  }) => _edit((d) {
    final items = [...d.items];
    final i = id == null ? -1 : items.indexWhere((x) => x.id == id);
    if (i < 0) {
      items.add(
        DraftItem(
          id: _newId(),
          name: name,
          amount: amount,
          categoryId: categoryId,
          confidence: categoryId == null
              ? ItemConfidence.needsYou
              : ItemConfidence.sure,
          remember: remember,
        ),
      );
    } else {
      final old = items[i];
      items[i] = DraftItem(
        id: old.id,
        name: name,
        amount: amount,
        categoryId: categoryId,
        confidence: categoryId == null
            ? ItemConfidence.needsYou
            : (categoryId == old.categoryId && name == old.name
                  ? old.confidence
                  : ItemConfidence.sure),
        remember: remember || old.remember,
      );
    }
    return d.copyWith(items: items);
  });

  void deleteItem(String id) =>
      _edit((d) => d.copyWith(items: [...d.items.where((i) => i.id != id)]));

  /// S25 Apply.
  void setCategory(
    String itemId,
    String categoryId, {
    required bool remember,
  }) => _edit(
    (d) => d.copyWith(
      items: [
        for (final i in d.items)
          i.id == itemId
              ? i.copyWith(
                  categoryId: categoryId,
                  confidence: ItemConfidence.sure,
                  remember: remember,
                )
              : i,
      ],
    ),
  );

  /// S24 "Use items total": the receipt total becomes the items total.
  void useItemsTotal() => _edit((d) => d.copyWith(printedTotal: d.itemsTotal));

  // ── Edit an existing receipt (S33 → Review) ─────────────────────────

  /// Loads a saved receipt transaction into the draft.
  Future<void> loadForEdit(String transactionId) async {
    _generation++;
    final view = ref.read(dashboardProvider);
    final txn = view?.data.transactions
        .where((t) => t.id == transactionId)
        .firstOrNull;
    if (txn == null) return;
    final receipt = await TransactionsRepository(ref.read(databaseProvider))
        .receiptOf(transactionId);
    state = ScanState(
      step: 4,
      draft: ReceiptDraft(
        merchant: receipt?.merchant ?? txn.title ?? '',
        date: txn.date,
        printedTotal: receipt?.printedTotal,
        accountId: txn.fromAccountId ?? state.draft?.accountId ?? '',
        imagePath: receipt?.imagePath,
        editTransactionId: txn.id,
        receiptId: receipt?.id,
        items: [
          for (final i in txn.items)
            DraftItem(
              id: i.id,
              name: i.name,
              amount: i.amount,
              categoryId: i.categoryId == DefaultData.uncategorizedId
                  ? null
                  : i.categoryId,
              confidence: i.confidence,
            ),
        ],
      ),
    );
  }

  // ── Confirm & Save ──────────────────────────────────────────────────

  /// Saves one expense with its lines and receipt, and the "Remember
  /// this" rules, in one database transaction (INTERACTIONS §4, DEC-F).
  /// Lines still without a category are saved as Uncategorized [DERIVED].
  Future<SavedReceipt?> confirm() async {
    final d = state.draft;
    if (d == null || d.items.isEmpty) return null;
    final db = ref.read(databaseProvider);
    final isEdit = d.editTransactionId != null;
    final txnId = d.editTransactionId ?? _newId();
    final receiptId = d.receiptId ?? _newId();
    final total = d.itemsTotal;
    final usedItemsTotal = !d.totalsMatch;

    var photo = d.imagePath;
    if (!isEdit && photo != null && !state.demo) {
      final photos = ref.read(receiptPhotosProvider);
      photo = await photos.keep(photo, receiptId);
      await photos.discardTemp(d.imagePath);
    }

    final items = [
      for (final (n, i) in d.items.indexed)
        TxnItem(
          id: isEdit ? i.id : _newId(),
          name: i.name.trim(),
          amount: i.amount,
          categoryId: i.categoryId ?? DefaultData.uncategorizedId,
          confidence: i.confidence,
          sortOrder: n,
        ),
    ];
    final largest = items.reduce((a, b) => b.amount > a.amount ? b : a);
    final merchant = d.merchant.trim();
    // Editing keeps everything else of the saved expense (its note…).
    final original = isEdit
        ? ref
              .read(dashboardProvider)
              ?.data
              .transactions
              .where((t) => t.id == txnId)
              .firstOrNull
        : null;
    final txn = Txn(
      id: txnId,
      kind: TxnKind.expense,
      amount: total,
      date: d.date,
      fromAccountId: d.accountId,
      categoryId: largest.categoryId,
      title: merchant.isEmpty ? null : merchant,
      note: original?.note,
      items: items,
    );
    final receipt = Receipt(
      id: receiptId,
      transactionId: txnId,
      merchant: merchant,
      receiptDate: d.date,
      printedTotal: d.printedTotal,
      itemsTotal: total,
      imagePath: photo,
      savedItemsTotal: usedItemsTotal,
    );

    await db.transaction(() async {
      final txns = TransactionsRepository(db);
      if (isEdit) {
        await txns.update(txn, receipt: receipt);
      } else {
        await txns.add(txn, receipt: receipt);
      }
      final rules = RulesRepository(db);
      for (final i in d.items) {
        if (i.remember && i.categoryId != null) {
          await rules.remember(i.name, i.categoryId!);
        }
      }
    });
    return (amount: total, usedItemsTotal: usedItemsTotal);
  }
}

final scanControllerProvider = NotifierProvider<ScanController, ScanState>(
  ScanController.new,
);

/// True in demo mode: the camera shows "Use demo receipt" (O-26).
final scanUsesDemoReceiptProvider = Provider<bool>(
  (ref) => ref.watch(appModeProvider) == AppMode.demo,
);
