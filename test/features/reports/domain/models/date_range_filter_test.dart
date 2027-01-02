import 'package:budget_tracker/core/utils/year_month_utils.dart';
import 'package:budget_tracker/features/reports/domain/models/date_range_filter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DateRangeFilter Model Tests', () {
    test('forMonth spans the local month as UTC instants with label', () {
      final filter = DateRangeFilter.forMonth('2026-10');

      expect(filter.type, DateRangeType.month);
      expect(filter.yearMonth, '2026-10');
      expect(filter.startDate, DateTime(2026, 10, 1, 0, 0, 0).toUtc());
      expect(filter.endDate, DateTime(2026, 10, 31, 23, 59, 59, 999).toUtc());
      expect(filter.label, YearMonthUtils.formatDisplay('2026-10'));
    });

    test('currentMonth initializes with currentYearMonth and isCurrent is true', () {
      final filter = DateRangeFilter.currentMonth();

      expect(filter.type, DateRangeType.month);
      expect(filter.yearMonth, YearMonthUtils.currentYearMonth());
      expect(filter.isCurrent, isTrue);

      final oldMonth = DateRangeFilter.forMonth('2020-01');
      expect(oldMonth.isCurrent, isFalse);
    });

    test('currentWeek initializes with week type, Monday to Sunday span, and isCurrent is true', () {
      final filter = DateRangeFilter.currentWeek();

      expect(filter.type, DateRangeType.week);
      expect(filter.label, 'Minggu Ini');
      expect(filter.startDate.toLocal().weekday, DateTime.monday);
      expect(filter.endDate.weekday, DateTime.sunday);
      expect(filter.endDate.isAfter(filter.startDate), isTrue);
      expect(filter.isCurrent, isTrue);
    });

    test('forWeek with past date creates Monday to Sunday span and formats label', () {
      // 2026-05-13 is a Wednesday
      final pastDate = DateTime(2026, 5, 13);
      final filter = DateRangeFilter.forWeek(pastDate);

      expect(filter.type, DateRangeType.week);
      expect(filter.startDate, DateTime(2026, 5, 11, 0, 0, 0).toUtc()); // Monday
      expect(filter.endDate, DateTime(2026, 5, 17, 23, 59, 59, 999).toUtc()); // Sunday
      expect(filter.label, '11 Mei – 17 Mei 2026');
      expect(filter.isCurrent, isFalse);
    });

    test('custom initializes with custom type and given dates', () {
      final start = DateTime(2026, 5, 10);
      final end = DateTime(2026, 5, 20);
      final filter = DateRangeFilter.custom(
        start: start,
        end: end,
        label: 'Vacation',
      );

      expect(filter.type, DateRangeType.custom);
      expect(filter.startDate, DateTime(2026, 5, 10).toUtc());
      expect(filter.endDate, DateTime(2026, 5, 20, 23, 59, 59, 999).toUtc());
      expect(filter.label, 'Vacation');
      expect(filter.isCurrent, isFalse);
    });

    test('custom automatically orders start and end when inverted and auto-formats label', () {
      final start = DateTime(2026, 10, 20);
      final end = DateTime(2026, 10, 5);
      final filter = DateRangeFilter.custom(start: start, end: end);

      expect(filter.startDate, DateTime(2026, 10, 5).toUtc());
      expect(filter.endDate, DateTime(2026, 10, 20, 23, 59, 59, 999).toUtc());
      expect(filter.label, '5 Okt – 20 Okt 2026');
    });

    test('custom formats single-day range correctly', () {
      final day = DateTime(2026, 10, 15);
      final filter = DateRangeFilter.custom(start: day, end: day);

      expect(filter.startDate, DateTime(2026, 10, 15).toUtc());
      expect(filter.endDate, DateTime(2026, 10, 15, 23, 59, 59, 999).toUtc());
      expect(filter.label, '15 Okt 2026');
    });

    test('copyWith updates specified fields', () {
      final filter = DateRangeFilter.forMonth('2026-10');
      final updated = filter.copyWith(label: 'Custom October');

      expect(updated.label, 'Custom October');
      expect(updated.yearMonth, '2026-10');
      expect(updated.type, DateRangeType.month);
    });

    test('equality and hashCode work properly', () {
      final filter1 = DateRangeFilter.forMonth('2026-10');
      final filter2 = DateRangeFilter.forMonth('2026-10');
      final filter3 = DateRangeFilter.forMonth('2026-11');

      expect(filter1, equals(filter2));
      expect(filter1.hashCode, equals(filter2.hashCode));
      expect(filter1, isNot(equals(filter3)));
    });
  });
}
