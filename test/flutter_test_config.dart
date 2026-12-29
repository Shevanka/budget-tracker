import 'dart:async';

import 'package:budget_tracker/core/utils/app_locale.dart';

/// Runs every test with the same Indonesian date formatting as the app.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  await AppLocale.initialize();
  await testMain();
}
