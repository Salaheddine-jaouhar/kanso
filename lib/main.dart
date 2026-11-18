import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/kanso_app.dart';

/// Where the app starts.
///
/// `ProviderScope` is Riverpod's container: it holds every provider (clock,
/// database, settings, …) so any screen can read them.
void main() {
  runApp(const ProviderScope(child: KansoApp()));
}
