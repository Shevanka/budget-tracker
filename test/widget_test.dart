import 'package:budget_tracker/app.dart';
import 'package:budget_tracker/core/constants/default_categories.dart';
import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/converters/transaction_type.dart';
import 'package:budget_tracker/database/database_provider.dart';
import 'package:budget_tracker/features/alerts/providers/alerts_provider.dart';
import 'package:budget_tracker/features/alerts/services/notification_service.dart';
import 'package:budget_tracker/features/budget/domain/models/budget_status.dart';
import 'package:budget_tracker/features/budget/providers/budget_provider.dart';
import 'package:budget_tracker/features/dashboard/domain/models/financial_summary.dart';
import 'package:budget_tracker/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:budget_tracker/features/dashboard/providers/dashboard_provider.dart';
import 'package:budget_tracker/features/notification_watcher/providers/draft_transaction_provider.dart';
import 'package:budget_tracker/features/smart_recording/providers/smart_reminder_provider.dart';
import 'package:budget_tracker/features/smart_recording/services/smart_reminder_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockNotificationService extends Mock implements NotificationService {}

void main() {
  setUpAll(() => registerFallbackValue(DateTime(2026)));

  testWidgets('BudgetTrackerApp smoke test renders navigation and dashboard',
      (WidgetTester tester) async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          monthlyFinancialSummaryProvider.overrideWith(
            (ref, month) => Stream.value(
              MonthlyFinancialSummary(
                yearMonth: month,
                totalIncome: 0,
                totalExpense: 0,
                netBalance: 0,
              ),
            ),
          ),
          monthlyBudgetStatusProvider.overrideWith(
            (ref, month) => Stream.value(
              MonthlyBudgetStatus(
                yearMonth: month,
                totalLimit: 0,
                totalSpent: 0,
                totalRemaining: 0,
                percentage: 0,
                ratio: 0.0,
                statusLevel: BudgetStatusLevel.safe,
                categoryStatuses: const [],
                unbudgetedSpent: 0,
              ),
            ),
          ),
          previousAvailableBudgetProvider.overrideWith(
            (ref, month) => Future.value(null),
          ),
          recentTransactionsForMonthProvider.overrideWith(
            (ref, month) => Stream.value([]),
          ),
          pendingDraftTransactionsProvider.overrideWith(
            (ref) => Stream.value([]),
          ),
        ],
        child: const BudgetTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Dashboard is the initial screen
    expect(find.byType(DashboardScreen), findsOneWidget);

    // Verify the 4 tabs and the add button
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Transaksi'), findsOneWidget);
    expect(find.text('Laporan'), findsOneWidget);
    expect(find.text('Setelan'), findsOneWidget);
    expect(find.byTooltip('Catat transaksi'), findsOneWidget);
  });

  testWidgets('BudgetTrackerApp schedules reminders on start and after an expense',
      (WidgetTester tester) async {
    final db = AppDatabase.inMemory(seedDefaults: true);
    addTearDown(db.close);
    final notifications = MockNotificationService();
    final scheduled = <DateTime>[];
    when(() => notifications.isPermissionGranted()).thenAnswer((_) async => true);
    when(() => notifications.cancel(any())).thenAnswer((_) async {});
    when(
      () => notifications.scheduleReminder(
        id: any(named: 'id'),
        title: any(named: 'title'),
        body: any(named: 'body'),
        scheduledDate: any(named: 'scheduledDate'),
        payload: any(named: 'payload'),
      ),
    ).thenAnswer((invocation) async {
      scheduled.add(invocation.namedArguments[#scheduledDate] as DateTime);
    });

    final now = DateTime.now();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          notificationServiceProvider.overrideWithValue(notifications),
          smartReminderServiceProvider.overrideWithValue(
            SmartReminderService(
              db: db,
              notificationService: notifications,
              clock: () => DateTime(now.year, now.month, now.day, 12),
            ),
          ),
        ],
        child: const BudgetTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(scheduled.first, DateTime(now.year, now.month, now.day, 20));

    scheduled.clear();
    await db.transactionDao.insertTransaction(
      TransactionsCompanion.insert(
        id: 'tx-1',
        amount: 20000,
        type: TransactionType.expense,
        categoryId: DefaultCategories.foodId,
        source: 'Cash',
        date: DateTime(now.year, now.month, now.day, 12),
        createdAt: now,
      ),
    );
    await tester.pumpAndSettle();
    expect(scheduled.first, DateTime(now.year, now.month, now.day + 1, 20));

    // Let drift close its query streams before the test ends.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
