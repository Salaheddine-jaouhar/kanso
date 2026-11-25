import 'package:flutter/widgets.dart';

import '../../../app/theme/kanso_spacing.dart';
import '../../../app/theme/kanso_theme.dart';
import '../../../app/theme/kanso_typography.dart';
import '../../../core/icons/kanso_icon.dart';
import '../../../core/locale_case.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/kanso_toggle.dart';
import '../../../core/widgets/list_row.dart';

/// "GENERAL" overline above a group [DESIGN: Settings, Privacy, Backup].
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      KansoSpacing.ml,
      KansoSpacing.xl,
      KansoSpacing.ml,
      KansoSpacing.sm,
    ),
    child: Semantics(
      header: true,
      child: Text(
        text.toUpperCaseFor(context),
        style: KansoTypography.overline.copyWith(
          color: context.kanso.colors.textSecondary,
        ),
      ),
    ),
  );
}

/// A glass card of rows, separated by thin lines.
class SettingsCard extends StatelessWidget {
  const SettingsCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => GlassCard(
    padding: const EdgeInsets.symmetric(horizontal: KansoSpacing.cardPadding),
    child: Column(children: children),
  );
}

/// Icon · label · muted value · chevron (Settings rows).
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.value,
    this.first = false,
    this.action = false,
  });

  final KansoIconData icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;

  /// No line above the first row of a card.
  final bool first;

  /// The row does something (Exit demo, Try the demo) instead of opening a
  /// page: no "›" on the right (feedback 25 Nov 2026).
  final bool action;

  @override
  Widget build(BuildContext context) => ListRow(
    leading: CategoryIcon(icon: icon, style: CategoryIconStyle.neutral),
    title: title,
    trailing: value == null ? null : RowValue(value!, tone: RowValueTone.muted),
    chevron: !action,
    showDivider: !first,
    onTap: onTap,
  );
}

/// Icon · label (+ sub) · toggle (Privacy, Backup). The whole row
/// switches it.
class SettingsToggleRow extends StatelessWidget {
  const SettingsToggleRow({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.first = false,
  });

  final KansoIconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool first;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: ListRow(
      leading: CategoryIcon(icon: icon, style: CategoryIconStyle.neutral),
      title: title,
      subtitle: subtitle,
      trailing: KansoToggle(value: value, onChanged: onChanged),
      showDivider: !first,
      onTap: () => onChanged(!value),
    ),
  );
}
