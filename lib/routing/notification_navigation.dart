import 'dart:convert';

import 'package:go_router/go_router.dart';

import 'app_routes.dart';

/// Resolves a notification [payload] to an app location, or `null` if unknown.
///
/// Reminder payloads are route paths. Budget alert payloads are JSON objects
/// containing the affected `yearMonth`.
String? locationForNotificationPayload(String? payload) {
  if (payload == null || payload.isEmpty) return null;

  if (AppRoute.values.any((route) => route.path == payload)) return payload;

  try {
    final data = jsonDecode(payload);
    if (data is Map && data['yearMonth'] is String) {
      return Uri(
        path: AppRoute.budgetSetup.path,
        queryParameters: {'yearMonth': data['yearMonth'] as String},
      ).toString();
    }
  } on FormatException {
    // Not a payload created by this app version.
  }
  return null;
}

/// Opens the screen a tapped notification refers to, on top of the current one.
void openNotificationPayload(GoRouter router, String? payload) {
  final location = locationForNotificationPayload(payload);
  if (location == null) return;

  final delegate = router.routerDelegate;
  final current = delegate.currentConfiguration;
  if (current.isEmpty) {
    // On a cold start the initial location is not resolved yet. Pushing now
    // would leave no screen underneath to go back to, so wait for it.
    void openWhenReady() {
      if (delegate.currentConfiguration.isEmpty) return;
      delegate.removeListener(openWhenReady);
      openNotificationPayload(router, payload);
    }

    delegate.addListener(openWhenReady);
    return;
  }

  // Avoid stacking the same screen when several notifications are tapped.
  if (current.last.matchedLocation == Uri.parse(location).path) return;
  router.push(location);
}
