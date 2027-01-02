import 'dart:convert';

import 'package:go_router/go_router.dart';

import 'app_routes.dart';

/// Returns the route a notification [payload] points to, or `null` if the
/// payload is not one of ours.
///
/// Reminders carry a route path; budget alerts carry JSON with their month.
String? routeForNotification(String? payload) {
  if (payload == null || payload.isEmpty) return null;

  for (final route in AppRoute.values) {
    if (route.path == payload) return route.path;
  }

  try {
    final data = jsonDecode(payload);
    if (data is Map<String, dynamic> && data['yearMonth'] is String) {
      return Uri(
        path: AppRoute.budgetSetup.path,
        queryParameters: {'yearMonth': data['yearMonth']},
      ).toString();
    }
  } on FormatException {
    // Not one of our payloads.
  }
  return null;
}

/// Opens the screen that belongs to a tapped notification.
void openNotification(GoRouter router, String? payload) {
  final route = routeForNotification(payload);
  if (route != null) router.push(route);
}
