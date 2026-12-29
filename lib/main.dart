import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/services/preferences_service.dart';
import 'core/utils/app_locale.dart';
import 'features/alerts/providers/alerts_provider.dart';
import 'features/alerts/services/notification_service.dart';
import 'routing/app_router.dart';
import 'routing/notification_navigation.dart';

void main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await AppLocale.initialize();
  final sharedPreferences = await SharedPreferences.getInstance();
  final preferencesService = SharedPrefsPreferencesService(sharedPreferences);

  final notificationService = LocalNotificationService();
  final container = ProviderContainer(
    overrides: [
      preferencesServiceProvider.overrideWithValue(preferencesService),
      notificationServiceProvider.overrideWithValue(notificationService),
    ],
  );

  // Handles taps while the app is running or in the background.
  await notificationService.initialize(
    onDidReceiveNotificationResponse: (response) => openNotificationPayload(
      container.read(appRouterProvider),
      response.payload,
    ),
  );
  final launchPayload = await notificationService.getLaunchPayload();

  FlutterNativeSplash.remove();

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const BudgetTrackerApp(),
    ),
  );

  // Handles the tap that started the app, once the router is mounted.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    openNotificationPayload(container.read(appRouterProvider), launchPayload);
  });
}
