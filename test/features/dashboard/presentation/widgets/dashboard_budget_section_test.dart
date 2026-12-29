import 'package:budget_tracker/core/theme/app_theme.dart';
import 'package:budget_tracker/core/utils/year_month_utils.dart';
import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/converters/transaction_type.dart';
import 'package:budget_tracker/features/budget/domain/models/budget_status.dart';
import 'package:budget_tracker/features/budget/presentation/widgets/budget_overview.dart';
import 'package:budget_tracker/features/budget/presentation/widgets/category_budget_row.dart';
import 'package:budget_tracker/features/budget/providers/budget_provider.dart';
import 'package:budget_tracker/features/dashboard/presentation/widgets/dashboard_budget_section.dart';
import 'package:budget_tracker/routing/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class MockBudgetController extends BudgetController {
  bool copyCalled = false;
  String? fromMonth;
  String? toMonth;
  bool copyResult = true;

  @override
  Future<void> build() async {}

  @override
  Future<bool> copyBudget({
    required String fromYearMonth,
    required String toYearMonth,
  }) async {
    copyCalled = true;
    fromMonth = fromYearMonth;
    toMonth = toYearMonth;
    return copyResult;
  }
}

void main() {
  final currentMonth = YearMonthUtils.currentYearMonth();
  final prevMonth = YearMonthUtils.previousYearMonth(currentMonth);

  final catFood = Category(
    id: 'cat-food',
    name: 'Food & Dining',
    icon: 'restaurant',
    color: 0xFF43A047,
    type: TransactionType.expense,
    isDefault: true,
    isActive: true,
    sortOrder: 0,
    createdAt: DateTime.utc(2026, 1, 1),
  );

  final catTransport = Category(
    id: 'cat-transport',
    name: 'Transportation',
    icon: 'directions_car',
    color: 0xFF1E88E5,
    type: TransactionType.expense,
    isDefault: true,
    isActive: true,
    sortOrder: 1,
    createdAt: DateTime.utc(2026, 1, 1),
  );

  final catShopping = Category(
    id: 'cat-shopping',
    name: 'Shopping',
    icon: 'shopping_bag',
    color: 0xFFFB8C00,
    type: TransactionType.expense,
    isDefault: true,
    isActive: true,
    sortOrder: 2,
    createdAt: DateTime.utc(2026, 1, 1),
  );

  final catEntertainment = Category(
    id: 'cat-ent',
    name: 'Entertainment',
    icon: 'movie',
    color: 0xFF8E24AA,
    type: TransactionType.expense,
    isDefault: false,
    isActive: true,
    sortOrder: 3,
    createdAt: DateTime.utc(2026, 1, 1),
  );

  Widget createWidget({
    required AsyncValue<MonthlyBudgetStatus> budgetStatusAsync,
    Budget? previousBudget,
    BudgetController? budgetController,
  }) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  DashboardBudgetOverview(selectedYearMonth: currentMonth),
                  DashboardCategoryBudgets(selectedYearMonth: currentMonth),
                ],
              ),
            ),
          ),
        ),
        GoRoute(
          path: AppRoute.budgetSetup.path,
          builder: (context, state) => Scaffold(
            body: Text(
              'Budget Setup Target ${state.uri.queryParameters['yearMonth']}',
            ),
          ),
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        if (budgetController != null)
          budgetControllerProvider.overrideWith(() => budgetController),
        monthlyBudgetStatusProvider(currentMonth).overrideWith(
          (ref) => budgetStatusAsync.when(
            data: (data) => Stream.value(data),
            error: (err, st) => Stream.error(err, st),
            loading: () => const Stream.empty(),
          ),
        ),
        previousAvailableBudgetProvider(currentMonth).overrideWith(
          (ref) => Future.value(previousBudget),
        ),
      ],
      child: MaterialApp.router(
        theme: AppTheme.lightTheme,
        routerConfig: router,
      ),
    );
  }

  group('Dashboard budget', () {
    testWidgets('renders active monthly budget, and category rows',
        (tester) async {
      final status = MonthlyBudgetStatus.calculate(
        yearMonth: currentMonth,
        totalLimit: 5000000,
        totalSpent: 2500000,
        categoryStatuses: [
          CategoryBudgetStatus.calculate(
            category: catFood,
            limit: 2000000,
            spent: 1200000,
          ),
          CategoryBudgetStatus.calculate(
            category: catTransport,
            limit: 1000000,
            spent: 800000,
          ),
        ],
        unbudgetedSpent: 500000,
      );

      await tester.pumpWidget(
        createWidget(budgetStatusAsync: AsyncValue.data(status)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(BudgetOverview), findsOneWidget);
      expect(find.text('Sisa budget'), findsOneWidget);
      expect(find.text('Rp 2.500.000'), findsOneWidget);
      expect(
        find.textContaining('Terpakai Rp 2.500.000 dari Rp 5.000.000'),
        findsOneWidget,
      );
      expect(
        find.text('Rp 500.000 keluar di kategori tanpa batas.'),
        findsOneWidget,
      );

      expect(find.text('Budget kategori'), findsOneWidget);
      expect(find.text('Atur'), findsOneWidget);
      expect(find.byType(CategoryBudgetRow), findsNWidgets(2));
      expect(find.text('Food & Dining'), findsOneWidget);
      expect(find.text('Transportation'), findsOneWidget);
    });

    testWidgets('shows at most 3 categories',
        (tester) async {
      final status = MonthlyBudgetStatus.calculate(
        yearMonth: currentMonth,
        totalLimit: 10000000,
        totalSpent: 4000000,
        categoryStatuses: [
          CategoryBudgetStatus.calculate(
            category: catFood,
            limit: 3000000,
            spent: 1500000,
          ),
          CategoryBudgetStatus.calculate(
            category: catTransport,
            limit: 2000000,
            spent: 1000000,
          ),
          CategoryBudgetStatus.calculate(
            category: catShopping,
            limit: 2000000,
            spent: 800000,
          ),
          CategoryBudgetStatus.calculate(
            category: catEntertainment,
            limit: 1000000,
            spent: 700000,
          ),
        ],
        unbudgetedSpent: 0,
      );

      await tester.pumpWidget(
        createWidget(budgetStatusAsync: AsyncValue.data(status)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CategoryBudgetRow), findsNWidgets(3));
    });

    testWidgets('offers to set up a budget when none is set for the month',
        (tester) async {
      final status = MonthlyBudgetStatus.calculate(
        yearMonth: currentMonth,
        totalLimit: 0,
        totalSpent: 0,
        categoryStatuses: const [],
        unbudgetedSpent: 0,
      );

      await tester.pumpWidget(
        createWidget(budgetStatusAsync: AsyncValue.data(status)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mulai dari budget bulan ini'), findsOneWidget);
      expect(find.text('Catat transaksi dulu'), findsOneWidget);
      expect(find.text('Budget kategori'), findsNothing);
      expect(find.text('Atur budget'), findsOneWidget);
      expect(find.byType(CategoryBudgetRow), findsNothing);

      // Tapping "Atur budget" navigates to Budget Setup
      await tester.tap(find.text('Atur budget'));
      await tester.pumpAndSettle();
      expect(find.text('Budget Setup Target $currentMonth'), findsOneWidget);
    });

    testWidgets('allows copying previous month budget when available',
        (tester) async {
      final status = MonthlyBudgetStatus.calculate(
        yearMonth: currentMonth,
        totalLimit: 0,
        totalSpent: 0,
        categoryStatuses: const [],
        unbudgetedSpent: 0,
      );

      final prevBudget = Budget(
        id: 'budget-prev',
        yearMonth: prevMonth,
        totalLimit: 4500000,
        createdAt: DateTime.utc(2026, 9, 1),
      );

      final mockController = MockBudgetController();

      await tester.pumpWidget(
        createWidget(
          budgetStatusAsync: AsyncValue.data(status),
          previousBudget: prevBudget,
          budgetController: mockController,
        ),
      );
      await tester.pumpAndSettle();

      final copyText = 'Salin budget ${YearMonthUtils.formatDisplay(prevMonth)}';
      expect(find.text(copyText), findsOneWidget);

      await tester.tap(find.text(copyText));
      await tester.pumpAndSettle();

      expect(mockController.copyCalled, isTrue);
      expect(mockController.fromMonth, prevMonth);
      expect(mockController.toMonth, currentMonth);
      expect(find.text('Budget ${YearMonthUtils.formatDisplay(prevMonth)} disalin'), findsOneWidget);
    });

    testWidgets('renders error when budget status fails to load',
        (tester) async {
      await tester.pumpWidget(
        createWidget(
          budgetStatusAsync: AsyncValue.error(
            Exception('Database query failed'),
            StackTrace.empty,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Budget gagal dimuat'), findsOneWidget);
      expect(find.text('Muat ulang'), findsOneWidget);
    });

    testWidgets('tapping Atur navigates to budget setup',
        (tester) async {
      final status = MonthlyBudgetStatus.calculate(
        yearMonth: currentMonth,
        totalLimit: 5000000,
        totalSpent: 2000000,
        categoryStatuses: const [],
        unbudgetedSpent: 0,
      );

      await tester.pumpWidget(
        createWidget(budgetStatusAsync: AsyncValue.data(status)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Atur'));
      await tester.pumpAndSettle();
      expect(find.text('Budget Setup Target $currentMonth'), findsOneWidget);
    });

    testWidgets('tapping a category row navigates to budget setup',
        (tester) async {
      final status = MonthlyBudgetStatus.calculate(
        yearMonth: currentMonth,
        totalLimit: 5000000,
        totalSpent: 1000000,
        categoryStatuses: [
          CategoryBudgetStatus.calculate(
            category: catFood,
            limit: 2000000,
            spent: 1000000,
          ),
        ],
        unbudgetedSpent: 0,
      );

      await tester.pumpWidget(
        createWidget(budgetStatusAsync: AsyncValue.data(status)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(CategoryBudgetRow).first);
      await tester.pumpAndSettle();
      expect(find.text('Budget Setup Target $currentMonth'), findsOneWidget);
    });
  });
}
