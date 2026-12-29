import 'package:budget_tracker/features/budget/domain/models/budget_pace.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  BudgetPace pace({
    String month = '2026-11',
    int limit = 3000000,
    int spent = 1497000,
    DateTime? now,
  }) =>
      BudgetPace.calculate(
        yearMonth: month,
        limit: limit,
        spent: spent,
        now: now ?? DateTime(2026, 11, 18, 10),
      );

  test('splits what is left over the days left, today included', () {
    final p = pace();
    expect(p.daysLeft, 13);
    expect(p.perDay, 115600); // 1.503.000 / 13 rounded down to hundreds
    expect(p.today, 18);
    expect(p.daysInMonth, 30);
  });

  test('last day of the month gets everything that is left', () {
    expect(pace(now: DateTime(2026, 11, 30)).daysLeft, 1);
    expect(pace(now: DateTime(2026, 11, 30)).perDay, 1503000);
  });

  test('has no daily allowance once the budget is used up', () {
    expect(pace(spent: 3000000).perDay, 0);
    expect(pace(spent: 3500000).perDay, 0);
  });

  test('small remainders are not rounded down to zero', () {
    expect(pace(limit: 100, spent: 0, now: DateTime(2026, 11, 29)).perDay, 50);
  });

  test('other months have no today marker or daily allowance', () {
    final past = pace(month: '2026-10');
    expect(past.isCurrentMonth, isFalse);
    expect(past.today, isNull);
    expect(past.perDay, isNull);
  });

  group('sentence', () {
    test('says when spending is slower than the month', () {
      expect(
        pace().sentence,
        'Terpakai Rp 1.497.000 dari Rp 3.000.000. '
        'Baru 50%, padahal bulan sudah berjalan 60%.',
      );
    });

    test('says when spending is faster than the month', () {
      expect(
        pace(spent: 2400000).sentence,
        'Terpakai Rp 2.400.000 dari Rp 3.000.000. '
        'Sudah 80%, padahal bulan baru berjalan 60%.',
      );
    });

    test('says when both match', () {
      expect(
        pace(spent: 1800000).sentence,
        'Terpakai Rp 1.800.000 dari Rp 3.000.000. '
        'Sudah 60%, sama dengan jalannya bulan.',
      );
    });

    test('only states the share for an over budget or other month', () {
      expect(
        pace(spent: 3300000).sentence,
        'Terpakai Rp 3.300.000 dari Rp 3.000.000, atau 110%.',
      );
      expect(
        pace(month: '2026-10').sentence,
        'Terpakai Rp 1.497.000 dari Rp 3.000.000, atau 50%.',
      );
    });
  });
}
