import 'package:budget_tracker/core/theme/app_colors.dart';
import 'package:budget_tracker/core/theme/app_theme.dart';
import 'package:budget_tracker/core/widgets/thin_progress_bar.dart';
import 'package:budget_tracker/features/budget/domain/models/budget_status.dart';
import 'package:budget_tracker/features/budget/presentation/widgets/budget_overview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpOverview(WidgetTester tester, {required int spent}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: BudgetOverview(
              now: DateTime(2026, 11, 21),
              status: MonthlyBudgetStatus.calculate(
                yearMonth: '2026-11',
                totalLimit: 3000000,
                totalSpent: spent,
                categoryStatuses: const [],
                unbudgetedSpent: 0,
              ),
            ),
          ),
        ),
      );

  Color barColor(WidgetTester tester) =>
      tester.widget<ThinProgressBar>(find.byType(ThinProgressBar)).color;

  testWidgets('shows what is left and what is safe to spend per day', (tester) async {
    await pumpOverview(tester, spent: 1500000);

    expect(find.text('Sisa budget'), findsOneWidget);
    expect(find.text('Rp 1.500.000'), findsOneWidget);
    // 10 days left, today included.
    expect(find.text('Rp 150.000 per hari sampai 30 November'), findsOneWidget);
    expect(barColor(tester), AppColors.budgetSafe);
  });

  testWidgets('warns from 80 percent', (tester) async {
    await pumpOverview(tester, spent: 2400000);

    expect(find.text('Sisa budget'), findsOneWidget);
    expect(barColor(tester), AppColors.budgetWarning);
  });

  testWidgets('shows by how much the budget is exceeded', (tester) async {
    await pumpOverview(tester, spent: 3750000);

    expect(find.text('Lewat budget'), findsOneWidget);
    expect(find.text('Rp 750.000'), findsOneWidget);
    expect(find.text('Budget bulan ini sudah habis'), findsOneWidget);
    expect(barColor(tester), AppColors.budgetDanger);
    expect(
      tester.widget<ThinProgressBar>(find.byType(ThinProgressBar)).ratio,
      greaterThan(1),
    );
    expect(tester.takeException(), isNull);
  });
}
