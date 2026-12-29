import 'package:budget_tracker/core/theme/app_colors.dart';
import 'package:budget_tracker/core/theme/app_theme.dart';
import 'package:budget_tracker/core/widgets/thin_progress_bar.dart';
import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/converters/transaction_type.dart';
import 'package:budget_tracker/features/budget/domain/models/budget_status.dart';
import 'package:budget_tracker/features/budget/presentation/widgets/category_budget_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final category = Category(
    id: 'cat-hobby',
    name: 'Hobi',
    icon: 'restaurant',
    color: 0xFF43A047,
    type: TransactionType.expense,
    isDefault: false,
    isActive: true,
    sortOrder: 0,
    createdAt: DateTime.utc(2026, 1, 1),
  );

  Future<void> pumpRow(
    WidgetTester tester, {
    required int limit,
    required int spent,
    VoidCallback? onTap,
  }) =>
      tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: CategoryBudgetRow(
              onTap: onTap,
              status: CategoryBudgetStatus.calculate(
                category: category,
                limit: limit,
                spent: spent,
              ),
            ),
          ),
        ),
      );

  Color barColor(WidgetTester tester) =>
      tester.widget<ThinProgressBar>(find.byType(ThinProgressBar)).color;

  testWidgets('shows the name, icon, and what is left', (tester) async {
    await pumpRow(tester, limit: 1000000, spent: 400000);

    expect(find.text('Hobi'), findsOneWidget);
    expect(find.byIcon(Icons.restaurant_outlined), findsOneWidget);
    expect(find.text('Sisa Rp 600.000'), findsOneWidget);
    expect(barColor(tester), AppColors.budgetSafe);
  });

  testWidgets('says in words that the limit is close', (tester) async {
    await pumpRow(tester, limit: 1000000, spent: 850000);

    expect(find.text('Hampir habis, sisa Rp 150.000'), findsOneWidget);
    expect(barColor(tester), AppColors.budgetWarning);
  });

  testWidgets('tells an exactly used limit from an exceeded one', (tester) async {
    await pumpRow(tester, limit: 1000000, spent: 1000000);
    expect(find.text('Habis'), findsOneWidget);

    await pumpRow(tester, limit: 1000000, spent: 1200000);
    expect(find.text('Lewat Rp 200.000'), findsOneWidget);
    expect(barColor(tester), AppColors.budgetDanger);
  });

  testWidgets('has no bar without a limit', (tester) async {
    await pumpRow(tester, limit: 0, spent: 250000);

    expect(find.text('Rp 250.000, tanpa batas'), findsOneWidget);
    expect(find.byType(ThinProgressBar), findsNothing);
  });

  testWidgets('calls onTap', (tester) async {
    var taps = 0;
    await pumpRow(tester, limit: 1000000, spent: 0, onTap: () => taps++);

    await tester.tap(find.byType(CategoryBudgetRow));
    expect(taps, 1);
  });
}
