import 'package:budget_tracker/core/theme/app_theme.dart';
import 'package:budget_tracker/core/utils/year_month_utils.dart';
import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/converters/transaction_type.dart';
import 'package:budget_tracker/features/reports/domain/models/category_spending.dart';
import 'package:budget_tracker/features/reports/domain/models/spending_over_time.dart';
import 'package:budget_tracker/features/reports/presentation/screens/reports_screen.dart';
import 'package:budget_tracker/features/reports/presentation/widgets/category_composition.dart';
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
    testWidgets('renders period choice, total, composition, and bar chart',
        (tester) async {
      await tester.pumpWidget(buildTestScreen());
      await tester.pumpAndSettle();

      // App bar & mode selector
      expect(find.text('Laporan'), findsOneWidget);
      expect(find.text('Bulan'), findsOneWidget);
      expect(find.text('Minggu'), findsOneWidget);
      expect(find.text('Pilih tanggal'), findsOneWidget);

      // Period header
      expect(find.text(YearMonthUtils.formatDisplay(currentMonth)), findsOneWidget);

      expect(find.text('Total keluar'), findsOneWidget);
      expect(find.text('Rp 1.500.000'), findsNWidgets(2));
      expect(find.byType(CategoryComposition), findsOneWidget);
      expect(find.text('Food & Dining'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      expect(find.byType(SpendingBarChart), findsOneWidget);
    });

    testWidgets('switching between Month and Week toggles period view',
        (tester) async {
      await tester.pumpWidget(buildTestScreen());
      await tester.pumpAndSettle();

      // Tap 'Minggu' segment
      await tester.tap(find.text('Minggu'));
      await tester.pumpAndSettle();

      expect(find.text('Minggu ini'), findsOneWidget);

      // Tap 'Bulan' segment to return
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
      expect(find.text('Kembali ke bulan ini'), findsOneWidget);
      expect(find.text('Rp 800.000'), findsWidgets);

      // Tap 'Kembali ke bulan ini' chip
      await tester.tap(find.text('Kembali ke bulan ini'));
      await tester.pumpAndSettle();

      expect(find.text(YearMonthUtils.formatDisplay(currentMonth)), findsOneWidget);
    });

    testWidgets('week navigation moves to previous week and allows reset to current week',
        (tester) async {
      await tester.pumpWidget(buildTestScreen());
      await tester.pumpAndSettle();

      // Tap 'Minggu' segment
      await tester.tap(find.text('Minggu'));
      await tester.pumpAndSettle();

      expect(find.text('Minggu ini'), findsOneWidget);

      // Tap previous week
      await tester.tap(find.byTooltip('Minggu sebelumnya'));
      await tester.pumpAndSettle();

      // Minggu sebelumnya should show date span and a link back
      expect(find.text('Minggu ini'), findsNothing);
      expect(find.text('Kembali ke minggu ini'), findsOneWidget);
      expect(find.byTooltip('Minggu berikutnya'), findsOneWidget);

      // Tap the reset link
      await tester.tap(find.text('Kembali ke minggu ini'));
      await tester.pumpAndSettle();

      // Returned to current week header
      expect(find.text('Minggu ini'), findsOneWidget);
    });

    testWidgets('custom period view displays preset chips and date range button',
        (tester) async {
      await tester.pumpWidget(buildTestScreen());
      await tester.pumpAndSettle();

      // Tap 'Pilih tanggal' segment
      await tester.tap(find.text('Pilih tanggal'));
      await tester.pumpAndSettle();

      // Custom controls rendered
      expect(find.text('30 hari terakhir'), findsWidgets);
      expect(find.text('7 hari terakhir'), findsOneWidget);
      expect(find.text('Tahun ini'), findsOneWidget);

      // Tap '7 hari terakhir' preset chip
      await tester.tap(find.text('7 hari terakhir'));
      await tester.pumpAndSettle();

      expect(find.text('7 hari terakhir'), findsWidgets);
    });

    testWidgets('a period without spending says so', (tester) async {
      await tester.pumpWidget(buildTestScreen(reports: const {}));
      await tester.pumpAndSettle();

      expect(find.text('Belum ada pengeluaran'), findsOneWidget);
      expect(find.byType(CategoryComposition), findsNothing);
    });

    testWidgets('renders error when report stream yields error',
        (tester) async {
      await tester.pumpWidget(
        buildTestScreen(
          streamOverride: Stream.error(Exception('Failed to load')),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Laporan gagal dimuat'), findsOneWidget);
      expect(find.text('Muat ulang'), findsOneWidget);
    });
  });
}
