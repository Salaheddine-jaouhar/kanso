import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../icons/icon_library.dart';
import '../icons/kanso_icon.dart';
import '../icons/kanso_icon_data.dart';
import 'kanso_bottom_sheet.dart';
import 'kanso_fields.dart';
import 'pressable.dart';

/// "Choose an icon" (feedback 25 Nov 2026, item 8): the whole icon library
/// with a search box (icon name, English tags, Turkish words). Returns the
/// chosen icon's stored key (`lucide:…`), or null when closed.
Future<String?> showIconSearchSheet({
  required BuildContext context,
  String? selected,
}) => showKansoSheet<String>(
  context: context,
  builder: (_) => _IconSearchSheet(selected: selected),
);

class _IconSearchSheet extends StatefulWidget {
  const _IconSearchSheet({this.selected});

  final String? selected;

  @override
  State<_IconSearchSheet> createState() => _IconSearchSheetState();
}

class _IconSearchSheetState extends State<_IconSearchSheet> {
  /// Same round tiles as the wallet's icon row (IconChoiceRow).
  static const double _tile = 50;
  static const double _icon = 22;

  /// The grid takes about half the screen, less while the keyboard is up.
  static const double _gridShare = .5;
  static const double _gridMin = _tile * 2;

  List<LibraryIcon> _found = IconLibrary.search('');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.kanso.colors;
    final media = MediaQuery.of(context);
    final gridHeight =
        (media.size.height * _gridShare - media.viewInsets.bottom).clamp(
          _gridMin,
          double.infinity,
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(title: l10n.iconSearchTitle),
        KansoTextField(
          placeholder: l10n.iconSearchPlaceholder,
          leading: KansoIcons.search,
          textInputAction: TextInputAction.search,
          onChanged: (q) => setState(() => _found = IconLibrary.search(q)),
        ),
        const SizedBox(height: KansoSpacing.ml),
        SizedBox(
          height: gridHeight,
          child: _found.isEmpty
              ? Center(
                  child: Text(
                    l10n.iconSearchEmpty,
                    style: KansoTypography.bodyRegular.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                )
              : GridView.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: _tile + KansoSpacing.ml,
                    mainAxisSpacing: KansoSpacing.ml,
                    crossAxisSpacing: KansoSpacing.ml,
                  ),
                  itemCount: _found.length,
                  itemBuilder: (context, i) {
                    final icon = _found[i];
                    final chosen = icon.key == widget.selected;
                    return Pressable(
                      selected: chosen,
                      semanticLabel: icon.name,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        Navigator.of(context).pop(icon.key);
                      },
                      child: Center(
                        child: Container(
                          width: _tile,
                          height: _tile,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: chosen ? c.primary : c.iconNeutralBg,
                          ),
                          alignment: Alignment.center,
                          child: KansoIcon(
                            icon.data,
                            color: chosen ? c.onPrimary : c.iconNeutralFg,
                            size: _icon,
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
