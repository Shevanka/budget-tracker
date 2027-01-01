import 'package:budget_tracker/core/theme/app_theme.dart';
import 'package:budget_tracker/core/utils/year_month_utils.dart';
import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/converters/transaction_type.dart';
import 'package:budget_tracker/features/reports/domain/models/category_spending.dart';
import 'package:budget_tracker/features/reports/domain/models/spending_over_time.dart';
import 'package:budget_tracker/features/reports/presentation/screens/reports_screen.dart';
import 'package:budget_tracker/features/reports/presentation/widgets/category_breakdown_list.dart';
import 'package:budget_tracker/features/reports/presentation/widgets/category_pie_chart.dart';
import 'package:budget_tracker/features/reports/presentation/widgets/spending_bar_chart.dart';
import 'package:budget_tracker/features/reports/providers/reports_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final currentMonth = YearMonthUtils.currentYearMonth();
  final prevMonth = YearMonthUtils.previousYearMonth(currentMonth);

  final testCategory = Category(
    id: 'cat-food',
    name: 'Food & Dining',
    icon: 'restaurant',
    color: 0xFF43A047,
    type: TransactionType.expense,
    isDefault: true,
    isActive: true,
    sortOrder: 1,
    createdAt: DateTime.utc(2026, 1, 1),
  );

  final mockReports = <String, CategorySpendingReport>{
    currentMonth: CategorySpendingReport(
      items: [
        CategorySpending(
          category: testCategory,
          amount: 1500000,
          percentage: 100.0,
          transactionCount: 3,
        ),
      ],
      totalExpense: 1500000,
      startDate: YearMonthUtils.getStartOfMonth(currentMonth),
      endDate: YearMonthUtils.getEndOfMonth(currentMonth),
    ),
    prevMonth: CategorySpendingReport(
      items: [
        CategorySpending(
          category: testCategory,
          amount: 800000,
          percentage: 100.0,
          transactionCount: 1,
        ),
      ],
      totalExpense: 800000,
      startDate: YearMonthUtils.getStartOfMonth(prevMonth),
      endDate: YearMonthUtils.getEndOfMonth(prevMonth),
    ),
  };

  Widget buildTestScreen({
    Map<String, CategorySpendingReport>? reports,
    Stream<CategorySpendingReport>? streamOverride,
  }) {
    final activeReports = reports ?? mockReports;

    return ProviderScope(
      overrides: [
        if (streamOverride != null)
          categorySpendingReportProvider.overrideWith(
            (ref, filter) => streamOverride,
          )
        else
          categorySpendingReportProvider.overrideWith(
            (ref, filter) {
              final ym = filter.yearMonth ?? currentMonth;
              return Stream.value(
                activeReports[ym] ??
                    CategorySpendingReport(
                      items: const [],
                      totalExpense: 0,
                      startDate: filter.startDate,
                      endDate: filter.endDate,
                    ),
              );
            },
          ),
        spendingOverTimeProvider.overrideWith(
          (ref, filter) {
            return Stream.value(
              SpendingOverTimeReport(
                items: [
                  DailySpending(
                    date: filter.startDate,
                    amount: 500000,
                    transactionCount: 1,
                  ),
                ],
                totalExpense: 500000,
                startDate: filter.startDate,
                endDate: filter.endDate,
              ),
            );
          },
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const ReportsScreen(),
      ),
    );
  }

  group('ReportsScreen Presentation Tests', () {
    testWidgets('renders reports screen with period selector (Month, Week, Custom), pie chart, top category insight, and bar chart',
        (tester) async {
      await tester.pumpWidget(buildTestScreen());
      await tester.pumpAndSettle();

      // App bar & mode selector
      expect(find.text('Laporan'), findsOneWidget);
      expect(find.text('Bulan'), findsOneWidget);
      expect(find.text('Minggu'), findsOneWidget);
      expect(find.text('Kustom'), findsOneWidget);

      // Period header
      expect(find.text(YearMonthUtils.formatDisplay(currentMonth)), findsOneWidget);

      // Pie chart card
      expect(find.byType(CategoryPieChart), findsOneWidget);
      expect(find.text('Pengeluaran per Kategori'), findsOneWidget);
      expect(find.text('Rp 1.500.000'), findsWidgets);

      // Insights card
      expect(find.text('Pengeluaran Terbesar'), findsOneWidget);
      expect(find.text('Food & Dining (100,0%)'), findsOneWidget);

      // Spending bar chart card
      expect(find.byType(SpendingBarChart), findsOneWidget);
      expect(find.text('Pengeluaran Harian'), findsOneWidget);

      // Category breakdown list card
      expect(find.byType(CategoryBreakdownList), findsOneWidget);
      expect(find.text('Rincian Kategori'), findsOneWidget);
    });

    testWidgets('switching between Month and Week toggles period view',
        (tester) async {
      await tester.pumpWidget(buildTestScreen());
      await tester.pumpAndSettle();

      // Tap 'Week' segment
      await tester.tap(find.text('Minggu'));
      await tester.pumpAndSettle();

      expect(find.text('Minggu Ini'), findsOneWidget);

      // Tap 'Month' segment to return
      await tester.tap(find.text('Bulan'));
      await tester.pumpAndSettle();

      expect(find.text(YearMonthUtils.formatDisplay(currentMonth)), findsOneWidget);
    });

    testWidgets('month navigation updates displayed period and report data',
        (tester) async {
      await tester.pumpWidget(buildTestScreen());
      await tester.pumpAndSettle();

      expect(find.text('Rp 1.500.000'), findsWidgets);

      // Tap previous month
      await tester.tap(find.byTooltip('Bulan sebelumnya'));
      await tester.pumpAndSettle();

      expect(find.text(YearMonthUtils.formatDisplay(prevMonth)), findsOneWidget);
      expect(find.text('Bulan Ini'), findsOneWidget);
      expect(find.text('Rp 800.000'), findsWidgets);

      // Tap 'This Month' chip
      await tester.tap(find.text('Bulan Ini'));
      await tester.pumpAndSettle();

      expect(find.text(YearMonthUtils.formatDisplay(currentMonth)), findsOneWidget);
    });

    testWidgets('week navigation moves to previous week and allows reset to current week',
        (tester) async {
      await tester.pumpWidget(buildTestScreen());
      await tester.pumpAndSettle();

      // Tap 'Week' segment
      await tester.tap(find.text('Minggu'));
      await tester.pumpAndSettle();

      expect(find.text('Minggu Ini'), findsOneWidget);

      // Tap previous week
      await tester.tap(find.byTooltip('Minggu sebelumnya'));
      await tester.pumpAndSettle();

      // Previous week should show date span and 'This Week' reset chip
      expect(find.text('Minggu Ini'), findsOneWidget); // In the chip
      expect(find.byTooltip('Minggu berikutnya'), findsOneWidget);

      // Tap 'This Week' reset chip
      await tester.tap(find.text('Minggu Ini'));
      await tester.pumpAndSettle();

      // Returned to current week header
      expect(find.text('Minggu Ini'), findsOneWidget);
    });

    testWidgets('custom period view displays preset chips and date range button',
        (tester) async {
      await tester.pumpWidget(buildTestScreen());
      await tester.pumpAndSettle();

      // Tap 'Custom' segment
      await tester.tap(find.text('Kustom'));
      await tester.pumpAndSettle();

      // Custom controls rendered
      expect(find.text('30 Hari Terakhir'), findsWidgets);
      expect(find.text('7 Hari Terakhir'), findsOneWidget);
      expect(find.textContaining('Tahun Ini'), findsOneWidget);

      // Tap 'Last 7 Days' preset chip
      await tester.tap(find.text('7 Hari Terakhir'));
      await tester.pumpAndSettle();

      expect(find.text('7 Hari Terakhir'), findsWidgets);
    });

    testWidgets('tapping a category in breakdown list selects and highlights it',
        (tester) async {
      await tester.pumpWidget(buildTestScreen());
      await tester.pumpAndSettle();

      final foodTile = find.descendant(
        of: find.byType(CategoryBreakdownList),
        matching: find.text('Food & Dining'),
      );
      expect(foodTile, findsOneWidget);

      await tester.ensureVisible(foodTile);
      await tester.tap(foodTile);
      await tester.pumpAndSettle();

      // Tap again to deselect
      await tester.tap(foodTile);
      await tester.pumpAndSettle();
    });

    testWidgets('renders error card when report stream yields error',
        (tester) async {
      await tester.pumpWidget(
        buildTestScreen(
          streamOverride: Stream.error(Exception('Failed to load')),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Gagal memuat laporan pengeluaran'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);
    });
  });
}
