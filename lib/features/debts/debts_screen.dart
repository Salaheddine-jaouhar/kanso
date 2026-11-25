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
import '../../core/icons/kanso_icon_data.dart';
import '../../core/locale_case.dart';
import '../../core/money/money.dart';
import '../../core/money/money_format.dart';
import '../../core/widgets/category_icon.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/hero_card.dart';
import '../../core/widgets/kanso_buttons.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_notes.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/pressable.dart';
import '../../core/widgets/progress_bar.dart';
import '../../core/widgets/round_icon_button.dart';
import '../../core/widgets/segmented_pills.dart';
import '../../core/text_search.dart';
import '../../domain/budget/budget_data.dart';
import '../../domain/budget/debt_math.dart';
import '../../domain/models/debt.dart';
import '../../domain/models/transaction.dart';
import '../dashboard/dashboard_providers.dart';
import 'debt_view.dart';
import '../../core/icons/icon_library.dart';

/// S59–S62 Debts: I owe / Owed to me, with empty states
/// [DESIGN: Debts, DebtsOwed, EmptyDebts].
class DebtsScreen extends ConsumerStatefulWidget {
  const DebtsScreen({super.key, this.tab});

  /// "owe" / "owed".
  final String? tab;

  @override
  ConsumerState<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends ConsumerState<DebtsScreen> {
  late DebtKind _kind = widget.tab == 'owed' ? DebtKind.owed : DebtKind.owe;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final view = ref.watch(dashboardProvider);
    final header = KansoHeader(
      title: l10n.moreDebts,
      leading: RoundIconButton(
        icon: KansoIcons.back,
        semanticLabel: l10n.a11yBack,
        onTap: () => context.pop(),
      ),
    );
    if (view == null) {
      return KansoScaffold(header: header, body: const SizedBox.shrink());
    }
    final locale = Localizations.localeOf(context).toString();
    final day = DateFormat('d MMM', locale);
    final owe = _kind == DebtKind.owe;
    final debts =
        [
          for (final d in view.data.debts)
            if (d.deletedAt == null && d.kind == _kind)
              DebtView.of(d, view.engine),
        ]..sort((a, b) {
          // Open debts first, then paid off; oldest first.
          if (a.paidOff != b.paidOff) return a.paidOff ? 1 : -1;
          return a.debt.createdAt.compareTo(b.debt.createdAt);
        });
    final open = [
      for (final d in debts)
        if (!d.paidOff) d,
    ];
    final total = Money.sum([for (final d in open) d.remaining]);

    // Owed to me (feedback 25 Nov 2026): loans grouped by person; a person
    // with several open loans gets a total line above them.
    final people = owe ? const <PersonOwed>[] : owedByPerson(view.data);
    final cards = <({DebtView debt, String? header})>[];
    if (owe) {
      for (final d in debts) {
        cards.add((debt: d, header: null));
      }
    } else {
      for (final p in people) {
        final theirs = [
          for (final d in open)
            if (foldForSearch(d.debt.person) == foldForSearch(p.person)) d,
        ];
        for (final (i, d) in theirs.indexed) {
          cards.add((
            debt: d,
            header: i == 0 && p.loans > 1
                ? l10n.personToGetBack(p.person, MoneyFormat.whole(p.remaining))
                : null,
          ));
        }
      }
      for (final d in debts) {
        if (d.paidOff) cards.add((debt: d, header: null));
      }
    }

    // Hero line on the right: next installment / nearest expected payback.
    String? heroRight;
    if (owe) {
      final next = [
        for (final d in open)
          if (d.nextInstallment != null) d.nextInstallment!,
      ]..sort((a, b) => a.dueDate.compareTo(b.dueDate));
      if (next.isNotEmpty) {
        heroRight = l10n.nextPayment(
          MoneyFormat.whole(next.first.plannedAmount),
          day.format(next.first.dueDate),
        );
      }
    } else {
      final due = [
        for (final d in open)
          if (d.debt.dueDate != null) d,
      ]..sort((a, b) => a.debt.dueDate!.compareTo(b.debt.dueDate!));
      if (due.isNotEmpty) {
        heroRight = l10n.expectedBack(
          MoneyFormat.whole(due.first.remaining),
          day.format(due.first.debt.dueDate!),
        );
      }
    }

    final addRoute = '${AppRoutes.debtNew}?kind=${_kind.name}';
    final addLabel = owe ? l10n.addDebt : l10n.addMoneyLent;

    return KansoScaffold(
      header: header,
      bottom: debts.isEmpty
          ? null
          : PrimaryButton(
              label: addLabel,
              icon: KansoIcons.plus,
              size: KansoButtonSize.compact,
              onPressed: () => context.push(addRoute),
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedPills<DebtKind>(
            style: SegmentedStyle.glass,
            items: [
              SegmentItem(value: DebtKind.owe, label: l10n.debtsIOwe),
              SegmentItem(value: DebtKind.owed, label: l10n.debtsOwedToMe),
            ],
            selected: _kind,
            onChanged: (k) => setState(() => _kind = k),
          ),
          const SizedBox(height: KansoSpacing.blockGap),
          if (debts.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: KansoSpacing.pageVertical),
              child: EmptyState(
                icon: KansoIcons.check,
                title: owe ? l10n.emptyOweTitle : l10n.emptyOwedTitle,
                message: owe ? l10n.emptyOweText : l10n.emptyOwedText,
                actions: [
                  PrimaryButton(
                    label: addLabel,
                    size: KansoButtonSize.sheet,
                    onPressed: () => context.push(addRoute),
                  ),
                ],
              ),
            )
          else ...[
            HeroCard(
              radius: KansoRadii.cardLarge,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (owe ? l10n.youOwe : l10n.owedToYou).toUpperCaseFor(
                      context,
                    ),
                    style: KansoTypography.overline.copyWith(
                      color: KansoHeroColors.muted,
                    ),
                  ),
                  const SizedBox(height: KansoSpacing.s),
                  Text(
                    MoneyFormat.whole(total),
                    style: KansoTypography.amountL.copyWith(
                      color: KansoHeroColors.text,
                    ),
                  ),
                  const SizedBox(height: KansoSpacing.ml),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          owe
                              ? l10n.debtsCount(open.length)
                              : l10n.peopleCount(people.length),
                          style: KansoTypography.label.copyWith(
                            color: KansoHeroColors.muted,
                          ),
                        ),
                      ),
                      if (heroRight != null)
                        Flexible(
                          flex: 3,
                          child: Text(
                            heroRight,
                            textAlign: TextAlign.end,
                            style: KansoTypography.label.copyWith(
                              color: KansoHeroColors.text,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            for (final card in cards) ...[
              const SizedBox(height: KansoSpacing.blockGap),
              if (card.header != null)
                Padding(
                  padding: const EdgeInsets.only(
                    left: KansoSpacing.ml,
                    bottom: KansoSpacing.sm,
                  ),
                  child: Text(
                    card.header!,
                    style: KansoTypography.label.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ),
              _DebtCard(
                view: card.debt,
                data: view.engine.data,
                textMuted: c.textSecondary,
              ),
            ],
            if (!owe) ...[
              const SizedBox(height: KansoSpacing.blockGap),
              KansoNote(text: l10n.owedNote),
            ],
          ],
        ],
      ),
    );
  }
}

class _DebtCard extends StatelessWidget {
  const _DebtCard({
    required this.view,
    required this.data,
    required this.textMuted,
  });

  final DebtView view;
  final BudgetData data;
  final Color textMuted;

  static const double _icon = 46;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final locale = Localizations.localeOf(context).toString();
    final day = DateFormat('d MMM', locale);
    final d = view.debt;
    final f = view.figures;

    final String sub;
    if (view.owe) {
      sub = view.paymentsLeft != null
          ? l10n.paymentsLeftMonthly(
              view.paymentsLeft!,
              MoneyFormat.whole(view.recurring!.amount),
            )
          : [
              if (d.note != null && d.note!.isNotEmpty) d.note!,
              d.dueDate == null
                  ? l10n.noDueDate
                  : l10n.dueDateLabel(day.format(d.dueDate!)),
            ].join(' · ');
    } else {
      final lent = [
        for (final t in data.transactions)
          if (t.debtId == d.id && t.kind == TxnKind.lend) t,
      ]..sort((a, b) => a.date.compareTo(b.date));
      sub = [
        if (lent.isNotEmpty) l10n.lentOn(day.format(lent.first.date)),
        d.dueDate == null
            ? l10n.noDueDate
            : l10n.backBy(day.format(d.dueDate!)),
      ].join(' · ');
    }

    return Pressable(
      isButton: false,
      semanticLabel: d.person,
      onTap: () => context.push(AppRoutes.debt(d.id)),
      child: GlassCard(
        padding: const EdgeInsets.all(KansoSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CategoryIcon(
                  icon: iconNamed(d.icon) ?? KansoIcons.person,
                  style: CategoryIconStyle.neutral,
                  size: _icon,
                ),
                const SizedBox(width: KansoSpacing.l),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: KansoSpacing.sm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            d.person,
                            style: KansoTypography.accountName.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                          if (view.recurring != null)
                            KansoBadge(
                              text: l10n.badgeRecurring,
                              kind: BadgeKind.neutralAccent,
                            ),
                        ],
                      ),
                      Text(
                        sub,
                        style: KansoTypography.sub.copyWith(color: textMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: KansoSpacing.sm),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      view.paidOff
                          ? l10n.debtPaidOff
                          : MoneyFormat.whole(view.remaining),
                      style: KansoTypography.amountCard.copyWith(
                        color: view.paidOff ? c.positive : c.textPrimary,
                      ),
                    ),
                    if (!view.paidOff)
                      Text(
                        view.owe ? l10n.debtLeft : l10n.toGetBack,
                        style: KansoTypography.sub.copyWith(color: textMuted),
                      ),
                  ],
                ),
              ],
            ),
            // A bar only once something was paid (Debts board: Brother has
            // none) [DERIVED].
            if (f.settled.isPositive && f.total.isPositive) ...[
              const SizedBox(height: KansoSpacing.l),
              KansoProgressBar(
                value: f.settledShare,
                gradient: true,
                height: KansoSizes.barHeightLarge,
              ),
              const SizedBox(height: KansoSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      view.owe
                          ? l10n.percentPaid(
                              MoneyFormat.wholePercent(f.settled, f.total),
                            )
                          : l10n.percentReceived(
                              MoneyFormat.wholePercent(f.settled, f.total),
                            ),
                      style: KansoTypography.label.copyWith(color: textMuted),
                    ),
                  ),
                  Text(
                    l10n.amountTotal(MoneyFormat.whole(f.total)),
                    style: KansoTypography.label.copyWith(color: textMuted),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
