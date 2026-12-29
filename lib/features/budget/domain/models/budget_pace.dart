import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/year_month_utils.dart';

/// Compares how much of a monthly budget is spent with how far the month is,
/// and works out what is safe to spend per day.
class BudgetPace {
  const BudgetPace._({
    required this.limit,
    required this.spent,
    required this.daysInMonth,
    required this.today,
  });

  factory BudgetPace.calculate({
    required String yearMonth,
    required int limit,
    required int spent,
    DateTime? now,
  }) {
    final date = now ?? DateTime.now();
    return BudgetPace._(
      limit: limit,
      spent: spent,
      daysInMonth: YearMonthUtils.getEndOfMonth(yearMonth).day,
      today: YearMonthUtils.toYearMonth(date) == yearMonth ? date.day : null,
    );
  }

  final int limit;
  final int spent;
  final int daysInMonth;

  /// Day of the month, or null when the month is not the current one.
  final int? today;

  bool get isCurrentMonth => today != null;

  /// Days left including today, or null outside the current month.
  int? get daysLeft => today == null ? null : daysInMonth - today! + 1;

  /// Amount that can be spent per day until the end of the month, or null
  /// outside the current month. Rounded down so it never promises too much.
  int? get perDay {
    final days = daysLeft;
    if (days == null) return null;
    final remaining = limit - spent;
    if (remaining <= 0) return 0;
    final exact = remaining ~/ days;
    return exact < 1000 ? exact : exact - exact % 100;
  }

  int get spentPercent => limit > 0 ? (spent / limit * 100).round() : 0;

  int get monthPercent => ((today ?? daysInMonth) / daysInMonth * 100).round();

  /// One sentence that explains the pace bar.
  String get sentence {
    final base = 'Terpakai ${spent.toIdr()} dari ${limit.toIdr()}';
    if (!isCurrentMonth || spent > limit) return '$base, atau $spentPercent%.';
    if (spentPercent < monthPercent) {
      return '$base. Baru $spentPercent%, '
          'padahal bulan sudah berjalan $monthPercent%.';
    }
    if (spentPercent > monthPercent) {
      return '$base. Sudah $spentPercent%, '
          'padahal bulan baru berjalan $monthPercent%.';
    }
    return '$base. Sudah $spentPercent%, sama dengan jalannya bulan.';
  }
}
