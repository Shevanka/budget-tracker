import 'dart:async';

import 'package:budget_tracker/core/utils/app_locale.dart';

/// Runs before every test file, so dates read the same as in the app.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  await useIndonesianLocale();
  await testMain();
}
