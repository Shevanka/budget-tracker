import 'package:intl/intl.dart';

/// Indonesian labels for dates as people say them ("Hari ini, 18 November").
abstract final class DateLabels {
  /// Label for the day of [date]. The year is added when it is not this year,
  /// or always when [withYear] is true.
  static String day(DateTime date, {DateTime? now, bool withYear = false}) {
    final today = now ?? DateTime.now();
    final pattern =
        withYear || date.year != today.year ? 'd MMMM yyyy' : 'd MMMM';
    final name = switch (_daysAgo(date, today)) {
      0 => 'Hari ini',
      1 => 'Kemarin',
      _ => DateFormat('EEEE').format(date),
    };
    return '$name, ${DateFormat(pattern).format(date)}';
  }

  /// Short form for use inside a sentence, e.g. "hari ini 09.12".
  static String dayAndTime(DateTime date, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final name = switch (_daysAgo(date, today)) {
      0 => 'hari ini',
      1 => 'kemarin',
      _ => DateFormat(date.year == today.year ? 'd MMMM' : 'd MMMM yyyy')
          .format(date),
    };
    return '$name ${time(date)}';
  }

  /// Time as "09.12".
  static String time(DateTime date) => DateFormat('HH.mm').format(date);

  static int _daysAgo(DateTime date, DateTime today) =>
      DateTime.utc(today.year, today.month, today.day)
          .difference(DateTime.utc(date.year, date.month, date.day))
          .inDays;
}
