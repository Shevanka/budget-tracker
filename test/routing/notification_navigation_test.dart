import 'package:budget_tracker/routing/app_routes.dart';
import 'package:budget_tracker/routing/notification_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('locationForNotificationPayload', () {
    test('accepts known route paths', () {
      expect(
        locationForNotificationPayload('/smart-recording/review'),
        AppRoute.smartRecordingReview.path,
      );
      expect(
        locationForNotificationPayload('/transactions/add'),
        AppRoute.addTransaction.path,
      );
    });

    test('maps budget alerts to the budget of that month', () {
      expect(
        locationForNotificationPayload(
          '{"type":"monthly","threshold":80,"yearMonth":"2026-10"}',
        ),
        '/budget/setup?yearMonth=2026-10',
      );
    });

    test('ignores missing or unknown payloads', () {
      for (final payload in [null, '', '/unknown', 'not json', '[]', '{}']) {
        expect(locationForNotificationPayload(payload), isNull);
      }
    });
  });

  testWidgets('openNotificationPayload pushes the target only once', (tester) async {
    final router = GoRouter(
      initialLocation: AppRoute.dashboard.path,
      routes: [
        GoRoute(
          path: AppRoute.dashboard.path,
          builder: (_, _) => const Text('home'),
        ),
        GoRoute(
          path: AppRoute.smartRecordingReview.path,
          builder: (_, _) => const Text('review'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    openNotificationPayload(router, AppRoute.smartRecordingReview.path);
    await tester.pumpAndSettle();
    expect(find.text('review'), findsOneWidget);

    openNotificationPayload(router, AppRoute.smartRecordingReview.path);
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('a tap that starts the app keeps the dashboard underneath', (tester) async {
    final router = GoRouter(
      initialLocation: AppRoute.dashboard.path,
      routes: [
        GoRoute(
          path: AppRoute.dashboard.path,
          builder: (_, _) => const Text('home'),
        ),
        GoRoute(
          path: AppRoute.smartRecordingReview.path,
          builder: (_, _) => const Text('review'),
        ),
      ],
    );
    addTearDown(router.dispose);

    // Before the router has resolved its initial location, as on a cold start.
    openNotificationPayload(router, AppRoute.smartRecordingReview.path);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(find.text('review'), findsOneWidget);

    expect(router.canPop(), isTrue);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });
}
