import 'package:flutter/services.dart';

import '../db/app_database.dart';
import '../startup/app_start_service.dart';
import 'demo_dataset.dart';
import 'demo_seeder.dart';

/// Where the demo file is bundled (pubspec.yaml → assets).
const String demoAssetPath = 'assets/demo/demo_dataset.json';

/// "Try the demo" (DATA_MODEL §4.3): fill the **demo** database with the
/// bundled dataset, then run the normal start sequence at the demo clock
/// (which changes nothing: the demo is frozen inside November).
///
/// [db] must be the demo database (`kanso_demo.sqlite`).
Future<StartResult> loadDemo(AppDatabase db, DateTime demoNow) async {
  final json = await rootBundle.loadString(demoAssetPath);
  await DemoSeeder(db).seed(DemoDataset.parse(json));
  return AppStartService(db).run(demoNow);
}
