import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/router/app_routes.dart';
import '../../../app/theme/kanso_palette.dart';
import '../../../app/theme/kanso_spacing.dart';
import '../../../app/theme/kanso_theme.dart';
import '../../../core/icons/kanso_icon_data.dart';
import '../../../core/money/money_format.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/kanso_notes.dart';
import '../../../core/widgets/list_row.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../domain/budget/budget_engine.dart';
import '../../../core/icons/icon_library.dart';

/// One category with a limit: icon, name (+ Near limit), "₺2.900 /
/// ₺4.500" and a bar [DESIGN: Main, Budget]. Used on the dashboard and
/// the Budget tab.
class LimitRow extends StatelessWidget {
  const LimitRow({
    super.key,
    required this.row,
    required this.first,
    this.hidden = false,
  });

  final CategoryLimitRow row;
  final bool first;
  final bool hidden;

  static const double icon = 40;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colour = KansoPalette.byKey(row.category.colorKey);
    final state = row.state;
    return ListRow(
      showDivider: !first,
      title: row.category.name,
      titleBadge: state == LimitState.nearLimit
          ? KansoBadge(text: l10n.badgeNearLimit)
          : null,
      leading: CategoryIcon(
        icon: iconNamed(row.category.icon) ?? KansoIcons.otherDots,
        color: colour,
        size: icon,
      ),
      titleTrailing: RowValue(
        hidden
            ? MoneyFormat.hidden
            : '${MoneyFormat.whole(row.spent)} / '
                  '${MoneyFormat.whole(row.limit)}',
        tone: switch (state) {
          LimitState.nearLimit => RowValueTone.accent,
          LimitState.overLimit => RowValueTone.danger,
          LimitState.normal => RowValueTone.normal,
        },
      ),
      subtitleWidget: Padding(
        padding: const EdgeInsets.only(top: KansoSpacing.s),
        child: KansoProgressBar(
          value: row.barValue,
          color: colour.on(context.kanso.brightness),
        ),
      ),
      onTap: () => context.push(AppRoutes.categoryReport(row.category.id)),
    );
  }
}

/// "Not assigned · Not given to any category yet · ₺4.100", or
/// "Over-assigned" in the accent colour when limits exceed the everyday
/// money (O-5).
class NotAssignedRow extends StatelessWidget {
  const NotAssignedRow({
    super.key,
    required this.breakdown,
    required this.first,
  });

  final BudgetBreakdown breakdown;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final over = breakdown.isOverAssigned;
    return ListRow(
      showDivider: !first,
      leading: const CategoryIcon(
        icon: KansoIcons.plus,
        style: CategoryIconStyle.dashed,
        size: LimitRow.icon,
      ),
      title: over ? l10n.overAssigned : l10n.budgetNotAssigned,
      subtitle: over ? l10n.overAssignedSub : l10n.budgetNotAssignedSub,
      trailing: RowValue(
        MoneyFormat.whole(
          over ? -breakdown.notAssigned : breakdown.notAssigned,
        ),
        tone: over ? RowValueTone.accent : RowValueTone.normal,
      ),
    );
  }
}
