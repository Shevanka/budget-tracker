import 'package:budget_tracker/core/theme/app_colors.dart';
import 'package:budget_tracker/core/theme/app_theme.dart';
import 'package:budget_tracker/features/dashboard/domain/models/financial_summary.dart';
import 'package:budget_tracker/features/dashboard/presentation/widgets/month_summary_rows.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpRows(
    WidgetTester tester, {
    required int income,
    required int expense,
  }) =>
      tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: MonthSummaryRows(
              summary: MonthlyFinancialSummary(
                yearMonth: '2026-10',
                totalIncome: income,
                totalExpense: expense,
                netBalance: income - expense,
                transactionCount: 1,
              ),
            ),
          ),
        ),
      );

  testWidgets('shows income, expense, and a positive difference', (tester) async {
    await pumpRows(tester, income: 10000000, expense: 3500000);

    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('+Rp 10.000.000'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);
    expect(find.text('-Rp 3.500.000'), findsOneWidget);
    expect(find.text('Selisih'), findsOneWidget);
    expect(find.text('+Rp 6.500.000'), findsOneWidget);

    final income = tester.widget<Text>(find.text('+Rp 10.000.000'));
    expect(income.style?.color, AppColors.income);
  });

  testWidgets('shows a negative difference when spending exceeds income', (tester) async {
    await pumpRows(tester, income: 2000000, expense: 3500000);

    expect(find.text('-Rp 1.500.000'), findsOneWidget);
  });

  testWidgets('shows zero without a sign', (tester) async {
    await pumpRows(tester, income: 0, expense: 0);

    expect(find.text('Rp 0'), findsNWidgets(3));
  });
}
