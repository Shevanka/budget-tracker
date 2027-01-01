import 'package:budget_tracker/app.dart';
import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/database_provider.dart';
import 'package:budget_tracker/features/budget/domain/models/budget_status.dart';
import 'package:budget_tracker/features/budget/providers/budget_provider.dart';
import 'package:budget_tracker/features/categories/presentation/screens/category_manager_screen.dart';
import 'package:budget_tracker/features/categories/providers/categories_provider.dart';
import 'package:budget_tracker/features/dashboard/domain/models/financial_summary.dart';
import 'package:budget_tracker/features/dashboard/providers/dashboard_provider.dart';
import 'package:budget_tracker/features/notification_watcher/providers/draft_transaction_provider.dart';
import 'package:budget_tracker/features/reports/domain/models/category_spending.dart';
import 'package:budget_tracker/features/reports/domain/models/spending_over_time.dart';
import 'package:budget_tracker/features/reports/presentation/screens/reports_screen.dart';
import 'package:budget_tracker/features/reports/providers/reports_provider.dart';
import 'package:budget_tracker/features/smart_recording/presentation/screens/smart_recording_review_screen.dart';
import 'package:budget_tracker/features/transactions/presentation/screens/add_edit_transaction_screen.dart';
import 'package:budget_tracker/features/transactions/presentation/screens/transactions_screen.dart';
import 'package:budget_tracker/features/transactions/providers/transactions_provider.dart';
import 'package:budget_tracker/routing/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.inMemory();
  });

  tearDown(() async {
    await db.close();
  });

  Widget createTestApp() {
    return ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        pendingDraftTransactionsProvider.overrideWith(
          (ref) => Stream.value([]),
        ),
        groupedTransactionsProvider.overrideWithValue(
          const AsyncValue.data([]),
        ),
        activeCategoriesProvider.overrideWith(
          (ref) => Stream.value([]),
        ),
        activeCategoriesByTypeProvider.overrideWith(
          (ref, type) => Stream.value([]),
        ),
        categoriesByFilterProvider.overrideWith(
          (ref, filter) => Stream.value([]),
        ),
        transactionByIdProvider.overrideWith(
          (ref, id) => Future.value(null),
        ),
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
        categorySpendingReportProvider.overrideWith(
          (ref, filter) => Stream.value(
            CategorySpendingReport(
              items: const [],
              totalExpense: 0,
              startDate: filter.startDate,
              endDate: filter.endDate,
            ),
          ),
        ),
        spendingOverTimeProvider.overrideWith(
          (ref, filter) => Stream.value(
            SpendingOverTimeReport(
              items: const [],
              totalExpense: 0,
              startDate: filter.startDate,
              endDate: filter.endDate,
            ),
          ),
        ),
      ],
      child: const BudgetTrackerApp(),
    );
  }

  group('Bottom Navigation Tab Switching', () {
    testWidgets('switches to Transactions tab on tap', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      expect(find.text('Saldo Bersih'), findsOneWidget);

      await tester.tap(find.text('Transaksi'));
      await tester.pumpAndSettle();

      expect(find.byType(TransactionsScreen), findsOneWidget);
      expect(find.text('Belum ada transaksi'), findsOneWidget);
    });

    testWidgets('switches to Reports tab on tap', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Laporan'));
      await tester.pumpAndSettle();

      expect(find.byType(ReportsScreen), findsOneWidget);
      expect(find.text('Pengeluaran per Kategori'), findsOneWidget);
    });

    testWidgets('switches to Settings tab on tap', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pengaturan'));
      await tester.pumpAndSettle();

      expect(find.text('Kategori'), findsOneWidget);
      expect(find.text('Atur Anggaran'), findsOneWidget);
      expect(find.text('Tinjau Transaksi Terdeteksi'), findsOneWidget);
    });
  });

  group('Pushed Routes Navigation', () {
    testWidgets('navigates to Add Transaction screen', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      // Tap "Add Transaction" on Dashboard
      final addButton = find.text('Tambah Transaksi').first;
      await tester.ensureVisible(addButton);
      await tester.tap(addButton);
      await tester.pumpAndSettle();

      expect(find.byType(AddEditTransactionScreen), findsOneWidget);
      expect(find.text('Tambah Transaksi'), findsWidgets);
    });

    testWidgets('navigates to Budget Setup screen', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      final setupButton = find.text('Atur Anggaran').last;
      await tester.ensureVisible(setupButton);
      await tester.tap(setupButton);
      await tester.pumpAndSettle();

      expect(find.text('Anggaran Bulanan'), findsOneWidget);
    });

    testWidgets('navigates to Category Manager from Settings', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pengaturan'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kategori'));
      await tester.pumpAndSettle();

      expect(find.byType(CategoryManagerScreen), findsOneWidget);
      expect(find.text('Kelola Kategori'), findsOneWidget);
    });

    testWidgets('navigates to Smart Recording Review from Settings', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pengaturan'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tinjau Transaksi Terdeteksi'));
      await tester.pumpAndSettle();

      expect(find.byType(SmartRecordingReviewScreen), findsOneWidget);
      expect(find.text('Tinjau Transaksi'), findsOneWidget);
    });

    testWidgets('navigates to Edit Transaction with parameter', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      final BuildContext context =
          tester.element(find.text('Saldo Bersih'));
      context.push(AppRoute.editTransaction.path.replaceAll(':id', 'tx-123'));
      await tester.pumpAndSettle();

      expect(find.byType(AddEditTransactionScreen), findsOneWidget);
      expect(find.text('Ubah Transaksi'), findsOneWidget);
    });

    testWidgets('navigates to Receipt Picker screen', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      final BuildContext context =
          tester.element(find.text('Saldo Bersih'));
      context.push(AppRoute.receiptPicker.path);
      await tester.pumpAndSettle();

      expect(find.text('Pindai Struk'), findsOneWidget);
      expect(find.text('Pemindai Struk'), findsOneWidget);
    });

    testWidgets('navigates to Receipt Review screen', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      final BuildContext context =
          tester.element(find.text('Saldo Bersih'));
      context.push(AppRoute.receiptReview.path);
      await tester.pumpAndSettle();

      expect(find.text('Tinjau Data Struk'), findsOneWidget);
    });
  });
}
