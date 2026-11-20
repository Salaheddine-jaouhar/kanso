import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/money/money_format.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/animated_rows.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_chip.dart';
import '../../core/widgets/kanso_fields.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/month_switcher.dart';
import '../../core/widgets/round_icon_button.dart';
import '../shared/transaction_row.dart';
import 'activity_filter.dart';
import 'activity_providers.dart';
import 'widgets/filter_sheet.dart';

/// S27 Activity, with S28 empty and S29 no results [DESIGN: Activity,
/// EmptyActivity].
class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  static const Duration _debounce = Duration(milliseconds: 250);
  static const double _filterDot = 9;

  late final TextEditingController _search = TextEditingController(
    text: ref.read(activityFilterProvider).search,
  );
  Timer? _searchTimer;

  @override
  void dispose() {
    _searchTimer?.cancel();
    _search.dispose();
    super.dispose();
  }

  /// Live search, 250 ms after the last key (INTERACTIONS §5).
  void _onSearch(String text) {
    _searchTimer?.cancel();
    _searchTimer = Timer(
      _debounce,
      () => ref
          .read(activityFilterProvider.notifier)
          .update((f) => f.copyWith(search: text)),
    );
  }

  void _resetAll() {
    _search.clear();
    ref.read(activityFilterProvider.notifier).set(const ActivityFilter());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final filter = ref.watch(activityFilterProvider);
    final view = ref.watch(activityViewProvider);
    final setter = ref.read(activityFilterProvider.notifier);
    final locale = Localizations.localeOf(context).toString();

    final title = Text(
      l10n.navActivity,
      style: KansoTypography.titleScreenRoot.copyWith(color: c.textPrimary),
    );

    // S28: nothing recorded yet — no search, chips or switcher.
    if (view != null && !view.hasAnyTransaction) {
      return KansoScaffold(
        body: Padding(
          padding: const EdgeInsets.only(bottom: KansoSizes.bottomBarClearance),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              title,
              const SizedBox(height: KansoSpacing.xxl),
              KansoTextField(
                placeholder: l10n.searchTransactions,
                leading: KansoIcons.search,
              ),
              const SizedBox(height: KansoSpacing.pageVertical * 2),
              EmptyState(
                icon: KansoIcons.activityNav,
                title: l10n.emptyActivityTitle,
                message: l10n.emptyActivityText,
                actions: [
                  PrimaryButton(
                    label: l10n.buttonAddExpenseShort,
                    size: KansoButtonSize.sheet,
                    onPressed: () => context.push(AppRoutes.add),
                  ),
                  SecondaryButton(
                    label: l10n.buttonScan,
                    icon: KansoIcons.scan,
                    onPressed: () => context.push(AppRoutes.scan),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    final range = view?.range;
    final switcherLabel = range == null
        ? ''
        : !filter.threeMonths && filter.customRange == null
        ? DateFormat.yMMMM(locale).format(range.start)
        : '${DateFormat('d MMM', locale).format(range.start)} – '
              '${DateFormat('d MMM', locale).format(range.lastDay)}';

    return KansoScaffold(
      body: Padding(
        padding: const EdgeInsets.only(bottom: KansoSizes.bottomBarClearance),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            title,
            const SizedBox(height: KansoSpacing.xxl),
            Row(
              children: [
                Expanded(
                  child: KansoTextField(
                    placeholder: l10n.searchTransactions,
                    leading: KansoIcons.search,
                    controller: _search,
                    onChanged: _onSearch,
                    textInputAction: TextInputAction.search,
                  ),
                ),
                const SizedBox(width: KansoSpacing.ml),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    RoundIconButton(
                      icon: KansoIcons.sliders,
                      semanticLabel: l10n.a11yFilters,
                      size: KansoSizes.fieldHeight,
                      onTap: () => showFilterSheet(context),
                    ),
                    if (filter.hasSheetFilters)
                      Positioned(
                        right: KansoSpacing.xs,
                        top: KansoSpacing.xs,
                        child: Container(
                          width: _filterDot,
                          height: _filterDot,
                          decoration: BoxDecoration(
                            color: c.accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: KansoSpacing.l),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final (type, label) in [
                    (TypeFilter.all, l10n.typeAll),
                    (TypeFilter.income, l10n.typeIncome),
                    (TypeFilter.expense, l10n.typeExpense),
                    (TypeFilter.transfer, l10n.typeTransfer),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: KansoSpacing.sm),
                      child: KansoChip(
                        label: label,
                        compact: true,
                        selected: filter.type == type,
                        onTap: () =>
                            setter.update((f) => f.copyWith(type: type)),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: KansoSpacing.l),
            MonthSwitcher(
              label: switcherLabel,
              previousLabel: l10n.a11yPreviousMonth,
              nextLabel: l10n.a11yNextMonth,
              onPrevious: view == null || view.atFirstPeriod
                  ? null
                  : () => setter.update(
                      (f) => f.copyWith(
                        monthOffset: f.monthOffset - 1,
                        threeMonths: false,
                      ),
                    ),
              onNext: view == null || view.atCurrentPeriod
                  ? null
                  : () => setter.update(
                      (f) => f.copyWith(
                        monthOffset: f.monthOffset + 1,
                        threeMonths: false,
                      ),
                    ),
              trailing: Text(
                l10n.transactionsCount(view?.count ?? 0),
                style: KansoTypography.sub.copyWith(color: c.textSecondary),
              ),
            ),
            const SizedBox(height: KansoSpacing.l),
            if (view != null && view.days.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: KansoSpacing.pageVertical),
                child: EmptyState(
                  icon: KansoIcons.search,
                  title: l10n.noResultsTitle,
                  message: l10n.noResultsText,
                  actions: [
                    SecondaryButton(
                      label: l10n.buttonResetFilters,
                      onPressed: _resetAll,
                    ),
                  ],
                ),
              ),
            if (view != null)
              // P12: days and rows slide in and fold away as they change.
              AnimatedRows(
                children: [
                  for (final day in view.days)
                    Column(
                      key: ValueKey(day.day),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            KansoSpacing.s,
                            KansoSpacing.sm,
                            KansoSpacing.s,
                            KansoSpacing.sm,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  DateFormat(
                                    'EEE d MMM',
                                    locale,
                                  ).format(day.day),
                                  style: KansoTypography.label.copyWith(
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                              if (!day.total.isZero)
                                Text(
                                  MoneyFormat.full(day.total),
                                  style: KansoTypography.sub.copyWith(
                                    color: c.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        GlassCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: KansoSpacing.xl,
                          ),
                          child: AnimatedRows(
                            children: [
                              for (final (i, t) in day.transactions.indexed)
                                TransactionRow(
                                  key: ValueKey(t.id),
                                  txn: t,
                                  data: view.data,
                                  showDivider: i > 0,
                                  onTap: () =>
                                      context.push(AppRoutes.transaction(t.id)),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: KansoSpacing.ml),
                      ],
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
