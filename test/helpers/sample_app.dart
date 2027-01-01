import 'package:budget_tracker/app.dart';
import 'package:budget_tracker/core/services/preferences_service.dart';
import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/database_provider.dart';
import 'package:budget_tracker/features/alerts/providers/alerts_provider.dart';
import 'package:budget_tracker/features/notification_watcher/providers/notification_watcher_provider.dart';
import 'package:budget_tracker/features/smart_recording/providers/smart_recording_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sample_data.dart';

export 'sample_data.dart' show insertSampleData;

/// The whole app, with only the parts that need a real phone replaced.
ProviderContainer sampleContainer(AppDatabase db) {
  return ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      preferencesServiceProvider.overrideWithValue(SamplePreferences()),
      notificationServiceProvider.overrideWithValue(SilentNotifications()),
      notificationListenerWrapperProvider
          .overrideWithValue(SampleNotificationDrawer()),
      imagePickerWrapperProvider.overrideWithValue(SampleReceiptPicker()),
      receiptOcrServiceProvider.overrideWithValue(SampleReceiptReader()),
    ],
  );
}

Widget sampleApp(ProviderContainer container) => UncontrolledProviderScope(
      container: container,
      child: const BudgetTrackerApp(),
    );

/// Gives the test window the size and font setting of a phone.
void usePhone(
  WidgetTester tester, {
  required double width,
  required double height,
  double textScale = 1,
}) {
  const pixelRatio = 2.75;
  const statusBar = FakeViewPadding(top: 32 * pixelRatio);
  tester.view
    ..physicalSize = Size(width, height) * pixelRatio
    ..devicePixelRatio = pixelRatio
    ..padding = statusBar
    ..viewPadding = statusBar;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}
