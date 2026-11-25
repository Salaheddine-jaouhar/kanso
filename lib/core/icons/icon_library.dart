import 'dart:convert';

import 'package:flutter/services.dart';

import '../text_search.dart';
import 'kanso_icon.dart';
import 'kanso_icon_data.dart';

/// The large icon library of the wallet icon search (feedback 25 Nov 2026,
/// item 8): the Lucide set (https://lucide.dev, ISC licence), 2 119 line
/// icons on the same 24 grid as Kanso's own, drawn with Kanso's 1.8
/// stroke. It ships inside the app (assets/icons/lucide.json, built by
/// tool/generate_icon_library.py); nothing is downloaded.
///
/// Library icons are stored in the database as `lucide:<name>` (e.g.
/// `lucide:bike`), so they never clash with Kanso's own icon names.
abstract final class IconLibrary {
  static const String asset = 'assets/icons/lucide.json';
  static const String licenseAsset = 'assets/icons/LUCIDE_LICENSE';
  static const String prefix = 'lucide:';

  static List<LibraryIcon> _all = const [];
  static List<LibraryIcon> _browse = const [];
  static Map<String, LibraryIcon> _byKey = const {};

  /// Every library icon, A to Z (empty until [load] has run).
  static List<LibraryIcon> get all => _all;

  /// Reads the library once. main.dart awaits it before the first screen,
  /// so stored library icons draw at once everywhere.
  static Future<void> load(AssetBundle bundle) async {
    if (_all.isNotEmpty) return;
    final json =
        jsonDecode(await bundle.loadString(asset)) as Map<String, dynamic>;
    _all = [
      for (final row in json['icons'] as List<dynamic>)
        LibraryIcon._(row as List<dynamic>),
    ];
    _byKey = {for (final i in _all) i.key: i};
    // Before typing: everyday icons (the ones with Turkish words: wallet,
    // car, house…) first, then the rest A to Z. A to Z alone opened on
    // text-alignment icons (seen on the phone, 25 Nov 2026).
    _browse = [..._all.where((i) => i.common), ..._all.where((i) => !i.common)];
  }

  /// The library icon stored as [key] (`lucide:<name>`), if any.
  static LibraryIcon? byKey(String key) => _byKey[key];

  /// Icons whose name, English tags or Turkish words contain [query]
  /// (Turkish-aware). Exact name matches come first.
  static List<LibraryIcon> search(String query) {
    final q = foldForSearch(query);
    if (q.isEmpty) return _browse;
    final first = <LibraryIcon>[];
    final rest = <LibraryIcon>[];
    for (final i in _all) {
      if (i._words.split(' ').contains(q)) {
        first.add(i);
      } else if (i._words.contains(q)) {
        rest.add(i);
      }
    }
    return [...first, ...rest];
  }
}

/// One library icon.
class LibraryIcon {
  LibraryIcon._(List<dynamic> row)
    : name = row[0] as String,
      data = KansoIconData('${IconLibrary.prefix}${row[0]}', row[1] as String),
      common = (row[3] as String).isNotEmpty,
      _words = foldForSearch(
        '${(row[0] as String).replaceAll('-', ' ')} ${row[2]} ${row[3]}',
      );

  /// Lucide's name ("piggy-bank").
  final String name;

  /// An everyday icon (has Turkish search words): shown first.
  final bool common;

  /// The shape, drawn like any Kanso icon. `data.name` is the stored key.
  final KansoIconData data;

  /// Name words, English tags and Turkish words, folded for search.
  final String _words;

  String get key => data.name;
}

/// The icon stored under [name]: one of Kanso's own icons, or a library
/// icon (`lucide:…`). Null when the name is unknown.
KansoIconData? iconNamed(String? name) {
  if (name == null) return null;
  return KansoIcons.byName[name] ?? IconLibrary.byKey(name)?.data;
}
