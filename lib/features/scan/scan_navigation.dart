import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_routes.dart';

/// Every scan screen's page carries this name, so the whole flow can be
/// left in one step (Close X, Confirm & Save) — back to whoever opened it.
const String scanPageName = 'scan';

/// Leaves the scan flow (INTERACTIONS §4 "Close X": back to opener).
void exitScanFlow(BuildContext context) => Navigator.of(
  context,
  rootNavigator: true,
).popUntil((route) => route.settings.name != scanPageName);

/// "Manual" / "Enter manually instead": Add Expense takes the flow's place
/// (INTERACTIONS §4: → S11, replacing the scan route).
void enterManually(BuildContext context) {
  final router = GoRouter.of(context);
  exitScanFlow(context);
  router.push('${AppRoutes.add}?type=expense');
}
