import 'package:budget_tracker/core/theme/app_theme.dart';
import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/converters/transaction_type.dart';
import 'package:budget_tracker/features/reports/domain/models/category_spending.dart';
import 'package:budget_tracker/features/reports/presentation/widgets/category_composition.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final testCategory1 = Category(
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

  final testCategory2 = Category(
    id: 'cat-transport',
    name: 'Transportation',
    icon: 'directions_bus',
    color: 0xFF1E88E5,
    type: TransactionType.expense,
    isDefault: true,
    isActive: true,
    sortOrder: 2,
    createdAt: DateTime.utc(2026, 1, 1),
  );

  Future<void> pumpComposition(
    WidgetTester tester, {
    int food = 750000,
    int transport = 250000,
  }) {
    final total = food + transport;
    CategorySpending item(Category category, int amount, int count) =>
        CategorySpending(
          category: category,
          amount: amount,
          percentage: amount / total * 100,
          transactionCount: count,
        );
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: CategoryComposition(
            report: CategorySpendingReport(
              items: [
                item(testCategory1, food, 3),
                item(testCategory2, transport, 1),
              ],
              totalExpense: total,
              startDate: DateTime.utc(2026, 10, 1),
              endDate: DateTime.utc(2026, 10, 31),
            ),
          ),
        ),
      ),
    );
  }

  List<double> opacities(WidgetTester tester) => tester
      .widgetList<AnimatedOpacity>(find.byType(AnimatedOpacity))
      .map((o) => o.opacity)
      .toList();

  testWidgets('shows amount and share per category', (tester) async {
    await pumpComposition(tester);

    expect(find.text('Food & Dining'), findsOneWidget);
    expect(find.text('Rp 750.000'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('Transportation'), findsOneWidget);
    expect(find.text('Rp 250.000'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
    expect(opacities(tester), [1, 1]);
  });

  testWidgets('tapping a category highlights it, tapping again resets', (tester) async {
    await pumpComposition(tester);

    await tester.tap(find.text('Food & Dining'));
    await tester.pumpAndSettle();
    expect(opacities(tester), [1, 0.25]);
    expect(find.text('3 transaksi'), findsOneWidget);

    await tester.tap(find.text('Food & Dining'));
    await tester.pumpAndSettle();
    expect(opacities(tester), [1, 1]);
    expect(find.text('3 transaksi'), findsNothing);
  });

  testWidgets('a tiny share is not shown as zero', (tester) async {
    await pumpComposition(tester, food: 999000, transport: 1000);

    expect(find.text('<1%'), findsOneWidget);
    expect(find.text('0%'), findsNothing);
  });

  testWidgets('screen readers get one sentence per category', (tester) async {
    await pumpComposition(tester);

    expect(
      find.bySemanticsLabel('Food & Dining, Rp 750.000, 75 persen, 3 transaksi'),
      findsOneWidget,
    );
  });
}
