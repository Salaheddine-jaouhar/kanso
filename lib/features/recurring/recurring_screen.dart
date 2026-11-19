import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/kanso_colors.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/dates/period_math.dart';
import '../../core/icons/kanso_icon.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/locale_case.dart';
import '../../core/money/money_format.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/hero_card.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/list_row.dart';
import '../../core/widgets/progress_bar.dart';
import '../../core/widgets/round_icon_button.dart';
import '../../domain/models/recurring.dart';
import '../dashboard/dashboard_providers.dart';
import '../dashboard/widgets/dashboard_cards.dart';
import '../shared/recurring_icon.dart';
import 'mark_paid_sheet.dart';

/// S50 Recurring [DESIGN: Recurring, MarkPaid background].
class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  static const double _checkSize = 44;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final view = ref.watch(dashboardProvider);
    final header = KansoHeader(
      title: l10n.screenRecurring,
      leading: RoundIconButton(
        icon: KansoIcons.back,
        semanticLabel: l10n.a11yBack,
        onTap: () => context.pop(),
      ),
    );
    if (view == null) {
      return KansoScaffold(header: header, body: const SizedBox.shrink());
    }
    final data = view.data;
    final f = view.figures;
    final locale = Localizations.localeOf(context).toString();
    final day = DateFormat('d MMM', locale);
    final today = dateOnly(view.now);
    final byId = {for (final r in data.recurring) r.id: r};
    final inPeriod = [
      for (final o in data.occurrences)
        if (view.period.range.contains(o.dueDate) &&
            byId[o.recurringId] != null)
          o,
    ]..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final upcoming = [
      for (final o in inPeriod)
        if (o.status == OccurrenceStatus.upcoming) o,
    ];
    final done = [
      for (final o in inPeriod)
        if (o.status != OccurrenceStatus.upcoming) o,
    ];
    final month = DateFormat.MMMM(locale).format(view.period.range.start);
    final paidShare = f.fixedBills.isPositive
        ? f.fixedPaid.kurus / f.fixedBills.kurus
        : 0.0;

    String sub(Occurrence o) => l10n.recurringSub(
      repeatLabel(l10n, byId[o.recurringId]!.repeat),
      day.format(o.dueDate),
    );

    return KansoScaffold(
      header: header,
      bottom: PrimaryButton(
        label: l10n.addRecurring,
        icon: KansoIcons.plus,
        size: KansoButtonSize.compact,
        onPressed: () => context.push(AppRoutes.recurringNew),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroCard(
            radius: KansoRadii.cardLarge,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.fixedBillsOverline(month).toUpperCaseFor(context),
                  style: KansoTypography.overline.copyWith(
                    color: KansoHeroColors.muted,
                  ),
                ),
                const SizedBox(height: KansoSpacing.s),
                Text(
                  MoneyFormat.whole(f.fixedBills),
                  style: KansoTypography.amountL.copyWith(
                    color: KansoHeroColors.text,
                  ),
                ),
                const SizedBox(height: KansoSpacing.ml),
                KansoProgressBar(value: paidShare, gradient: true),
                const SizedBox(height: KansoSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        l10n.chipPaid(MoneyFormat.whole(f.fixedPaid)),
                        style: KansoTypography.label.copyWith(
                          color: KansoHeroColors.text,
                        ),
                      ),
                    ),
                    const SizedBox(width: KansoSpacing.sm),
                    Flexible(
                      child: Text(
                        l10n.upcomingAmount(
                          MoneyFormat.whole(f.fixedUpcoming),
                        ),
                        textAlign: TextAlign.end,
                        style: KansoTypography.label.copyWith(
                          color: KansoHeroColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (upcoming.isNotEmpty) ...[
            const SizedBox(height: KansoSpacing.blockGap),
            DashboardCard(
              title: l10n.cardUpcoming,
              count: l10n.billsCount(upcoming.length),
              children: [
                for (final (i, o) in upcoming.indexed)
                  () {
                    final r = byId[o.recurringId]!;
                    final days = daysBetween(today, o.dueDate);
                    return ListRow(
                      showDivider: i > 0,
                      leading: CategoryIcon(
                        icon: recurringIconOf(r, data),
                        style: CategoryIconStyle.neutral,
                      ),
                      title: r.name,
                      subtitle: sub(o),
                      trailing: RowValue(
                        MoneyFormat.full(o.plannedAmount),
                        sub: days < 0
                            ? l10n.overdueDays(-days)
                            : l10n.dueInDays(days),
                        subTone: days < 0
                            ? RowValueTone.danger
                            : RowValueTone.accent,
                      ),
                      onTap: () => showMarkPaidSheet(context, r, o),
                    );
                  }(),
              ],
            ),
          ],
          if (done.isNotEmpty) ...[
            const SizedBox(height: KansoSpacing.blockGap),
            DashboardCard(
              title: l10n.cardPaid,
              count: l10n.billsCount(done.length),
              children: [
                for (final (i, o) in done.indexed)
                  () {
                    final r = byId[o.recurringId]!;
                    final paid = o.status == OccurrenceStatus.paid;
                    final txn = data.transactionsById[o.paidTransactionId];
                    return ListRow(
                      showDivider: i > 0,
                      leading: Container(
                        width: _checkSize,
                        height: _checkSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: paid ? c.positiveBg : c.iconNeutralBg,
                        ),
                        alignment: Alignment.center,
                        child: KansoIcon(
                          paid ? KansoIcons.check : KansoIcons.close,
                          color: paid ? c.positive : c.textSecondary,
                          size: KansoSizes.iconSmall,
                        ),
                      ),
                      title: r.name,
                      subtitle: sub(o),
                      trailing: RowValue(
                        MoneyFormat.full(txn?.amount ?? o.plannedAmount),
                        tone: paid ? RowValueTone.normal : RowValueTone.muted,
                        sub: paid ? l10n.statusPaid : l10n.statusSkipped,
                        subTone: paid
                            ? RowValueTone.positive
                            : RowValueTone.muted,
                      ),
                      // Paid → its payment; skipped → mark it paid after all.
                      onTap: paid && txn != null
                          ? () => context.push(AppRoutes.transaction(txn.id))
                          : () => showMarkPaidSheet(context, r, o),
                    );
                  }(),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
