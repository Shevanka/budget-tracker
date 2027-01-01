import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/database_provider.dart';
import 'package:budget_tracker/features/budget/presentation/screens/budget_setup_screen.dart';
import 'package:budget_tracker/features/smart_recording/presentation/screens/smart_recording_review_screen.dart';
import 'package:budget_tracker/features/transactions/presentation/screens/add_edit_transaction_screen.dart';
import 'package:budget_tracker/routing/app_router.dart';
import 'package:budget_tracker/routing/notification_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('routeForNotification', () {
    test('opens the page named in the payload', () {
      expect(
        routeForNotification('/smart-recording/review'),
        '/smart-recording/review',
      );
      expect(routeForNotification('/transactions/add'), '/transactions/add');
    });

    test('a budget alert opens the budget of its month', () {
      expect(
        routeForNotification(
          '{"type":"monthly","threshold":80,"yearMonth":"2026-10"}',
        ),
        '/budget/setup?yearMonth=2026-10',
      );
    });

    test('ignores payloads it does not know', () {
      expect(routeForNotification(null), isNull);
      expect(routeForNotification(''), isNull);
      expect(routeForNotification('/unknown'), isNull);
      expect(routeForNotification('not json'), isNull);
      expect(routeForNotification('[1,2]'), isNull);
    });
  });

  testWidgets('tapping a notification opens the matching screen',
      (tester) async {
    final db = AppDatabase.inMemory(seedDefaults: true);
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(db.close);
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    openNotification(router, '/smart-recording/review');
    await tester.pumpAndSettle();
    expect(find.byType(SmartRecordingReviewScreen), findsOneWidget);

    openNotification(router, '/transactions/add');
    await tester.pumpAndSettle();
    expect(find.byType(AddEditTransactionScreen), findsOneWidget);

    openNotification(router, '{"type":"category","yearMonth":"2026-10"}');
    await tester.pumpAndSettle();
    expect(find.byType(BudgetSetupScreen), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
