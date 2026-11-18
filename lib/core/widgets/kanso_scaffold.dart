import 'package:material_ui/material_ui.dart';

import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';

/// The page every Kanso screen sits on (DESIGN_SYSTEM.md §8 KansoScaffold):
/// ivory (or dark forest) background with two soft sage glows, safe-area
/// padding, an optional fixed [header] and an optional [bottom] area.
///
/// The [body] scrolls by default; the header and bottom stay fixed
/// (DESIGN_SYSTEM.md §5).
class KansoScaffold extends StatelessWidget {
  const KansoScaffold({
    super.key,
    required this.body,
    this.header,
    this.bottom,
    this.scrollable = true,
    this.padBody = true,
  });

  final Widget body;
  final Widget? header;

  /// Fixed area at the bottom: a primary button or the bottom bar.
  final Widget? bottom;

  /// False when the body manages its own scrolling (lists).
  final bool scrollable;

  /// False when the body needs to reach the screen edges.
  final bool padBody;

  static const EdgeInsets _sidePadding = EdgeInsets.symmetric(
    horizontal: KansoSpacing.pageHorizontal,
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.kanso.colors;
    Widget content = padBody
        ? Padding(padding: _sidePadding, child: body)
        : body;
    if (scrollable) {
      content = SingleChildScrollView(
        padding: const EdgeInsets.only(
          top: KansoSpacing.blockGap,
          bottom: KansoSpacing.pageVertical,
        ),
        child: content,
      );
    }

    return Scaffold(
      backgroundColor: colors.bgBase,
      body: Stack(
        children: [
          // Page glows (DESIGN_SYSTEM.md §2.1 bgGlowA / bgGlowB).
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-1, .1),
                    radius: .75,
                    colors: [
                      colors.bgGlowA,
                      colors.bgGlowA.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(1, -.86),
                    radius: .9,
                    colors: [
                      colors.bgGlowB,
                      colors.bgGlowB.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (header != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      KansoSpacing.pageHorizontal,
                      KansoSpacing.pageVertical,
                      KansoSpacing.pageHorizontal,
                      0,
                    ),
                    child: header,
                  ),
                Expanded(child: content),
                if (bottom != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      KansoSpacing.pageHorizontal,
                      KansoSpacing.ml,
                      KansoSpacing.pageHorizontal,
                      KansoSpacing.pageVertical,
                    ),
                    child: bottom,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
