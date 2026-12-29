import 'package:budget_tracker/core/utils/date_labels.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 18, 15);

  test('day names today, yesterday and older days in Indonesian', () {
    expect(DateLabels.day(DateTime(2026, 11, 18, 1), now: now),
        'Hari ini, 18 November');
    expect(DateLabels.day(DateTime(2026, 11, 17, 23), now: now),
        'Kemarin, 17 November');
    expect(DateLabels.day(DateTime(2026, 11, 15), now: now),
        'Minggu, 15 November');
  });

  test('day adds the year when it differs or when asked', () {
    expect(DateLabels.day(DateTime(2025, 12, 31), now: now),
        'Rabu, 31 Desember 2025');
    expect(DateLabels.day(now, now: now, withYear: true),
        'Hari ini, 18 November 2026');
  });

  test('yesterday works across a month boundary', () {
    expect(
      DateLabels.day(DateTime(2026, 10, 31), now: DateTime(2026, 11, 1)),
      'Kemarin, 31 Oktober',
    );
  });

  test('dayAndTime reads naturally inside a sentence', () {
    expect(DateLabels.dayAndTime(DateTime(2026, 11, 18, 9, 12), now: now),
        'hari ini 09.12');
    expect(DateLabels.dayAndTime(DateTime(2026, 11, 17, 19, 50), now: now),
        'kemarin 19.50');
    expect(DateLabels.dayAndTime(DateTime(2026, 11, 2, 7, 5), now: now),
        '2 November 07.05');
  });
}
