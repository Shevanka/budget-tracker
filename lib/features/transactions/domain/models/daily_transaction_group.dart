import '../../../../core/utils/date_labels.dart';
import '../../../../database/converters/transaction_type.dart';
import '../../../../database/daos/transaction_dao.dart';

/// Represents transactions grouped by a single local calendar day, including daily totals.
class DailyTransactionGroup {
  final DateTime date;
  final List<TransactionWithCategory> items;
  final int totalExpense;
  final int totalIncome;

  const DailyTransactionGroup({
    required this.date,
    required this.items,
    required this.totalExpense,
    required this.totalIncome,
  });

  /// Net balance for this day (income - expense).
  int get netAmount => totalIncome - totalExpense;

  /// Header label, e.g. "Hari ini, 18 November" or "Minggu, 15 November".
  String getDateHeaderLabel({DateTime? referenceNow}) =>
      DateLabels.day(date, now: referenceNow);

  /// Groups a flat list of [TransactionWithCategory] items by local calendar day (descending).
  static List<DailyTransactionGroup> fromTransactions(
    List<TransactionWithCategory> transactions,
  ) {
    if (transactions.isEmpty) return const [];

    final map = <DateTime, List<TransactionWithCategory>>{};

    for (final item in transactions) {
      final localDate = item.transaction.date.toLocal();
      final dayKey = DateTime(localDate.year, localDate.month, localDate.day);
      map.putIfAbsent(dayKey, () => []).add(item);
    }

    final sortedKeys = map.keys.toList()..sort((a, b) => b.compareTo(a));

    return sortedKeys.map((dayKey) {
      final dayItems = map[dayKey]!;
      var expense = 0;
      var income = 0;

      for (final it in dayItems) {
        if (it.transaction.type == TransactionType.expense) {
          expense += it.transaction.amount;
        } else if (it.transaction.type == TransactionType.income) {
          income += it.transaction.amount;
        }
      }

      return DailyTransactionGroup(
        date: dayKey,
        items: dayItems,
        totalExpense: expense,
        totalIncome: income,
      );
    }).toList();
  }
}
