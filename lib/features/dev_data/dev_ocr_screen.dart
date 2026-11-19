// Developer tool (debug builds only): runs the real ML Kit OCR on a photo
// that is already on the phone (the gallery/camera copies in the app's
// cache) and shows the raw rows and what the receipt parser made of them.
// Used to tune the parser on real receipts (IMPLEMENTATION_PLAN M8).
// Not a designed screen; nothing is saved.

import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../app/theme/kanso_spacing.dart';
import '../../app/theme/kanso_theme.dart';
import '../../app/theme/kanso_typography.dart';
import '../../core/icons/kanso_icon_data.dart';
import '../../core/money/money_format.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/kanso_header.dart';
import '../../core/widgets/kanso_scaffold.dart';
import '../../core/widgets/list_row.dart';
import '../../core/widgets/round_icon_button.dart';
import '../../domain/receipts/ocr_line.dart';
import '../../domain/receipts/receipt_parser.dart';
import '../scan/scan_services.dart';

class DevOcrScreen extends ConsumerStatefulWidget {
  const DevOcrScreen({super.key});

  @override
  ConsumerState<DevOcrScreen> createState() => _DevOcrScreenState();
}

class _DevOcrScreenState extends ConsumerState<DevOcrScreen> {
  List<File> _photos = const [];
  String? _busy;
  String _report = '';

  @override
  void initState() {
    super.initState();
    _list();
  }

  Future<void> _list() async {
    final dir = await getTemporaryDirectory();
    final files = [
      await for (final e in dir.list(recursive: true))
        if (e is File &&
            RegExp(r'\.(jpe?g|png)$', caseSensitive: false).hasMatch(e.path))
          e,
    ]..sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
    if (mounted) setState(() => _photos = files);
  }

  Future<void> _read(File f) async {
    setState(() {
      _busy = f.path;
      _report = '';
    });
    final watch = Stopwatch()..start();
    final buf = StringBuffer();
    try {
      final lines = await ref.read(textReaderProvider).read(f.path);
      final angles = [
        for (final l in lines)
          if (l.angle != null) (l.angle! * 180 / math.pi).round(),
      ]..sort();
      final rows = buildRows(lines);
      final parsed = ReceiptParser.parse(rows);
      buf
        ..writeln('${lines.length} lines in ${watch.elapsedMilliseconds} ms')
        ..writeln(
          'angles: ${angles.isEmpty ? '-' : angles[angles.length ~/ 2]}° '
          '(min ${angles.firstOrNull} max ${angles.lastOrNull})',
        )
        ..writeln('merchant: ${parsed.merchant}')
        ..writeln('date: ${parsed.date}')
        ..writeln(
          'total: ${parsed.total == null ? '-' : MoneyFormat.full(parsed.total!)}',
        )
        ..writeln('items:');
      for (final i in parsed.items) {
        buf.writeln('  ${i.name} = ${MoneyFormat.full(i.amount)}');
      }
      buf.writeln('rows:');
      for (final r in rows) {
        buf.writeln('  ${r.text}');
      }
    } on Object catch (e) {
      buf.writeln('OCR error: $e');
    }
    // Also kept as a file, so it can be read with `adb shell run-as`.
    final out = File('${(await getTemporaryDirectory()).path}/ocr_report.txt');
    await out.writeAsString(buf.toString());
    if (mounted) {
      setState(() {
        _busy = null;
        _report = buf.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kanso.colors;
    return KansoScaffold(
      header: KansoHeader(
        title: 'OCR test',
        leading: RoundIconButton(
          icon: KansoIcons.back,
          semanticLabel: 'Back',
          onTap: () => context.pop(),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassCard(
            padding: const EdgeInsets.symmetric(
              horizontal: KansoSpacing.cardPadding,
            ),
            child: Column(
              children: [
                for (final (i, f) in _photos.indexed)
                  ListRow(
                    showDivider: i > 0,
                    title: f.uri.pathSegments.last,
                    subtitle: _busy == f.path
                        ? 'reading…'
                        : '${f.lengthSync() ~/ 1024} KB',
                    chevron: true,
                    onTap: _busy == null ? () => _read(f) : null,
                  ),
              ],
            ),
          ),
          const SizedBox(height: KansoSpacing.blockGap),
          SelectableText(
            _report,
            style: KansoTypography.hint.copyWith(color: c.textPrimary),
          ),
        ],
      ),
    );
  }
}
