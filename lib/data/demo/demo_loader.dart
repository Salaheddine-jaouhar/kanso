import 'dart:convert';

import 'package:flutter/services.dart';

import '../db/app_database.dart';
import '../startup/app_start_service.dart';
import 'demo_dataset.dart';
import 'demo_receipt.dart';
import 'demo_seeder.dart';

/// Where the demo file is bundled (pubspec.yaml → assets).
const String demoAssetPath = 'assets/demo/demo_dataset.json';

/// "Try the demo" (DATA_MODEL §4.3): fill the **demo** database with the
/// bundled dataset, then run the normal start sequence at the demo clock
/// (which changes nothing: the demo is frozen inside November).
///
/// [db] must be the demo database (`kanso_demo.sqlite`).
Future<StartResult> loadDemo(AppDatabase db, DateTime demoNow) async {
  // Read the bytes and decode here: `loadString` would hand a file this
  // size to a background isolate, which is slower to start and does not
  // run inside widget tests.
  final bytes = await rootBundle.load(demoAssetPath);
  final json = utf8.decode(bytes.buffer.asUint8List());
  await DemoSeeder(db).seed(DemoDataset.parse(json));
  return AppStartService(db).run(demoNow);
}

/// The demo receipt the shutter uses in demo mode (DATA_MODEL §4.6).
Future<DemoReceipt> loadDemoReceipt() async {
  final bytes = await rootBundle.load(demoAssetPath);
  return DemoReceipt.parse(utf8.decode(bytes.buffer.asUint8List()));
}
