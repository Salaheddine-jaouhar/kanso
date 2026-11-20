import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_mode.dart';
import '../../../app/l10n/app_localizations.dart';
import '../../../core/clock.dart';
import '../../../core/dates/period_math.dart';
import '../../../core/logging.dart';
import '../../../core/widgets/kanso_toast.dart';
import '../../../data/data_providers.dart';
import 'file_saver.dart';
import 'transactions_csv.dart';

/// Writes the CSV export and tells the user where it went with a toast
/// (M9-EXPORT). Used by the Export sheet (S69) and Settings "Export my
/// data" (S70).
class ExportActions {
  ExportActions(this._ref);

  final Ref _ref;

  static const String _mime = 'text/csv';

  /// Exports the transactions in [range] (null = all of them). Returns
  /// true when a file was written.
  Future<bool> exportCsv(
    BuildContext context, {
    PeriodRange? range,
    bool includeWallets = true,
  }) async {
    final l10n = AppLocalizations.of(context);
    final data = await _ref.read(budgetDataProvider.future);
    final csv = TransactionsCsv(data, l10n);
    final any = data.transactions.any(
      (t) => range == null || range.contains(t.date),
    );
    if (!any) {
      if (context.mounted) {
        KansoToast.show(context, l10n.toastExportEmpty, aboveBar: false);
      }
      return false;
    }
    final demo = _ref.read(appModeProvider) == AppMode.demo;
    final name = fileName(
      range,
      demo: demo,
      today: _ref.read(clockProvider).now(),
    );
    try {
      final path = await _ref
          .read(fileSaverProvider)
          .saveToDownloads(
            name,
            csv.bytes(range: range, includeWallets: includeWallets),
            _mime,
          );
      if (context.mounted) {
        KansoToast.show(context, l10n.toastExportSaved(path), aboveBar: false);
      }
      return true;
    } on Object catch (e) {
      log.warning('CSV export failed: $e');
      if (context.mounted) {
        KansoToast.show(context, l10n.toastExportFailed, aboveBar: false);
      }
      return false;
    }
  }

  /// "kanso_2026-11.csv" (one calendar month), "kanso_2026-06-01_2026-11-30.csv"
  /// (any other range), "kanso_all_2026-11-20.csv" (everything); "kanso_demo_…" in
  /// the demo, so the two never get mixed up.
  static String fileName(
    PeriodRange? range, {
    required bool demo,
    required DateTime today,
  }) {
    String two(int v) => v.toString().padLeft(2, '0');
    String month(DateTime d) => '${d.year}-${two(d.month)}';
    String day(DateTime d) => '${month(d)}-${two(d.day)}';
    final prefix = demo ? 'kanso_demo' : 'kanso';
    if (range == null) return '${prefix}_all_${day(today)}.csv';
    final first = range.start;
    final last = range.lastDay;
    final oneMonth =
        first.day == 1 &&
        last.month == first.month &&
        last.year == first.year &&
        addDays(last, 1).day == 1;
    if (oneMonth) return '${prefix}_${month(first)}.csv';
    return '${prefix}_${day(first)}_${day(last)}.csv';
  }
}

final exportActionsProvider = Provider<ExportActions>(ExportActions.new);
