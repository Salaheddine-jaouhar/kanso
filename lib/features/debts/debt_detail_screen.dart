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
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_notes.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/list_row.dart';
import '../../core/widgets/progress_bar.dart';
import '../../core/widgets/round_icon_button.dart';
import '../../domain/models/transaction.dart';
import '../dashboard/dashboard_providers.dart';
import '../dashboard/widgets/dashboard_cards.dart';
import 'debt_view.dart';
import 'pay_debt_sheet.dart';
import '../../core/icons/icon_library.dart';

/// S63 Debt detail [DESIGN: DebtDetail].
class DebtDetailScreen extends ConsumerWidget {
  const DebtDetailScreen({super.key, required this.id});

  final String id;

  static const double _icon = 56;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final view = ref.watch(dashboardProvider);
    final debt = view?.data.debts.where((d) => d.id == id).firstOrNull;
    final header = KansoHeader(
      title: debt?.person ?? '',
      leading: RoundIconButton(
        icon: KansoIcons.back,
        semanticLabel: l10n.a11yBack,
        onTap: () => context.pop(),
      ),
    );
    if (view == null || debt == null) {
      return KansoScaffold(header: header, body: const SizedBox.shrink());
    }
    final d = DebtView.of(debt, view.engine);
    final f = d.figures;
    final locale = Localizations.localeOf(context).toString();
    final payments = [
      for (final t in view.data.transactions)
        if (t.debtId == id) t,
    ]..sort((a, b) => b.date.compareTo(a.date));

    String rowTitle(Txn t) => switch (t.kind) {
      TxnKind.expense => l10n.installmentPaid,
      TxnKind.debtPay => l10n.paidBack,
      TxnKind.debtReceive => l10n.moneyReceived,
      TxnKind.lend => l10n.moneyLent,
      _ => t.title ?? '',
    };

    return KansoScaffold(
      header: header,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassCard(
            radius: KansoRadii.hero,
            padding: const EdgeInsets.fromLTRB(
              KansoSpacing.cardPadding,
              KansoSpacing.pageVertical,
              KansoSpacing.cardPadding,
              KansoSpacing.xxl,
            ),
            child: Column(
              children: [
                CategoryIcon(
                  icon: iconNamed(debt.icon) ?? KansoIcons.person,
                  style: CategoryIconStyle.neutral,
                  size: _icon,
                ),
                const SizedBox(height: KansoSpacing.ml),
                Text(
                  d.owe ? l10n.stillToPay : l10n.toGetBackTitle,
                  style: KansoTypography.sub.copyWith(color: c.textSecondary),
                ),
                Text(
                  d.paidOff ? l10n.debtPaidOff : MoneyFormat.whole(d.remaining),
                  style: KansoTypography.amountL.copyWith(
                    color: d.paidOff ? c.positive : c.textPrimary,
                  ),
                ),
                if (f.total.isPositive) ...[
                  const SizedBox(height: KansoSpacing.l),
                  KansoProgressBar(
                    value: f.settledShare,
                    gradient: true,
                    height: KansoSizes.barHeightDetail,
                  ),
                  const SizedBox(height: KansoSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          d.owe
                              ? l10n.paidOfTotal(MoneyFormat.whole(f.settled))
                              : l10n.receivedOfTotal(
                                  MoneyFormat.whole(f.settled),
                                ),
                          style: KansoTypography.label.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        l10n.donutOf(MoneyFormat.whole(f.total)),
                        style: KansoTypography.label.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
                if (d.paymentsLeft != null && d.lastPaymentMonth != null) ...[
                  const SizedBox(height: KansoSpacing.ml),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: KansoSpacing.l,
                      vertical: KansoSpacing.s,
                    ),
                    decoration: BoxDecoration(
                      color: c.track,
                      borderRadius: BorderRadius.circular(KansoRadii.chip),
                    ),
                    child: Text(
                      l10n.paymentsLeftLast(
                        d.paymentsLeft!,
                        DateFormat.yMMM(locale).format(d.lastPaymentMonth!),
                      ),
                      style: KansoTypography.sub.copyWith(color: c.textPrimary),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (d.recurring != null) ...[
            const SizedBox(height: KansoSpacing.blockGap),
            KansoNote(text: l10n.linkedRecurringNote(d.recurring!.name)),
          ],
          const SizedBox(height: KansoSpacing.blockGap),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: l10n.buttonRecordPayment,
                  icon: KansoIcons.plus,
                  size: KansoButtonSize.sheet,
                  interLabel: true,
                  onPressed: d.paidOff
                      ? null
                      : () => showPayDebtSheet(context, d),
                ),
              ),
              const SizedBox(width: KansoSpacing.ml),
              Expanded(
                child: SecondaryButton(
                  label: l10n.actionEditDebt,
                  icon: KansoIcons.pencil,
                  onPressed: () => context.push(AppRoutes.debtEdit(id)),
                ),
              ),
            ],
          ),
          if (payments.isNotEmpty) ...[
            const SizedBox(height: KansoSpacing.blockGap),
            DashboardCard(
              title: l10n.cardPayments,
              children: [
                for (final (i, t) in payments.indexed)
                  ListRow(
                    showDivider: i > 0,
                    leading: CategoryIcon(
                      icon: t.kind == TxnKind.lend
                          ? KansoIcons.expenseArrow
                          : KansoIcons.check,
                      style: CategoryIconStyle.neutral,
                      size: 40,
                    ),
                    title: rowTitle(t),
                    subtitle: DateFormat('d MMM', locale).format(t.date),
                    trailing: RowValue(MoneyFormat.full(t.amount)),
                    onTap: () => context.push(AppRoutes.transaction(t.id)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
