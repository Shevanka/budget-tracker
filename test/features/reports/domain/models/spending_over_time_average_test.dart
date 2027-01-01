import 'package:budget_tracker/features/reports/domain/models/spending_over_time.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DailySpending day(DateTime date, int amount) => DailySpending(
        date: date,
        amount: amount,
        transactionCount: amount > 0 ? 1 : 0,
      );

  test('the daily average ignores days that are still to come', () {
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final report = SpendingOverTimeReport(
      startDate: today.subtract(const Duration(days: 1)),
      endDate: today.add(const Duration(days: 2)),
      items: [
        day(today.subtract(const Duration(days: 1)), 30000),
        day(today, 50000),
        day(today.add(const Duration(days: 1)), 0),
        day(today.add(const Duration(days: 2)), 0),
      ],
      totalExpense: 80000,
    );

    expect(report.averageDailyExpense, 40000);
  });
}
