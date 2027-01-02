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

  await useIndonesianLocale();
  final sharedPreferences = await SharedPreferences.getInstance();
  final preferencesService = SharedPrefsPreferencesService(sharedPreferences);
  final notificationService = LocalNotificationService();

  final container = ProviderContainer(
    overrides: [
      preferencesServiceProvider.overrideWithValue(preferencesService),
      notificationServiceProvider.overrideWithValue(notificationService),
    ],
  );

  // Tapped while the app is running or in the background.
  await notificationService.initialize(
    onDidReceiveNotificationResponse: (response) =>
        openNotification(container.read(appRouterProvider), response.payload),
  );
  // Tapped while the app was closed.
  final launchPayload = await notificationService.launchPayload();

  FlutterNativeSplash.remove();

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const BudgetTrackerApp(),
    ),
  );

  if (launchPayload != null) {
    widgetsBinding.addPostFrameCallback(
      (_) => openNotification(container.read(appRouterProvider), launchPayload),
    );
  }
}
