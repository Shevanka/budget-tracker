import 'package:budget_tracker/core/utils/year_month_utils.dart';
import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/converters/transaction_type.dart';
import 'package:budget_tracker/database/database_provider.dart';
import 'package:budget_tracker/features/reports/domain/models/date_range_filter.dart';
import 'package:budget_tracker/features/reports/providers/reports_provider.dart';
import 'package:budget_tracker/features/smart_recording/services/receipt_parser.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Months and days follow the phone's calendar, not UTC.
///
/// In a UTC environment local time and UTC are the same, so these tests only
/// catch a regression when they run in another zone, for example:
/// `TZ=Asia/Jakarta flutter test test/core/utils/local_calendar_test.dart`
void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    db = AppDatabase.inMemory(seedDefaults: true);
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    final category = (await db.categoryDao
            .getActiveCategories(type: TransactionType.expense))
        .first;
    // Breakfast at 06:30 on the first day of November, local time.
    await db.transactionDao.insertTransaction(
      TransactionsCompanion.insert(
        id: 'breakfast',
        amount: 15000,
        type: TransactionType.expense,
        categoryId: category.id,
        source: 'Tunai',
        date: DateTime(2026, 11, 1, 6, 30),
        createdAt: DateTime(2026, 11, 1, 6, 30),
        note: const drift.Value('Nasi pecel'),
      ),
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('month boundaries are local midnights', () {
    expect(
      YearMonthUtils.getStartOfMonth('2026-11')
          .isAtSameMomentAs(DateTime(2026, 11)),
      isTrue,
    );
    expect(
      YearMonthUtils.getEndOfMonth('2026-11')
          .isAtSameMomentAs(DateTime(2026, 11, 30, 23, 59, 59, 999)),
      isTrue,
    );
  });

  test('a UTC instant belongs to the month on the local calendar', () {
    expect(
      YearMonthUtils.toYearMonth(DateTime(2026, 11, 1, 6, 30).toUtc()),
      '2026-11',
    );
  });

  test('an early expense on the 1st counts in the new month', () async {
    Future<int> spent(String month) => db.transactionDao.getTotalSpent(
          YearMonthUtils.getStartOfMonth(month),
          YearMonthUtils.getEndOfMonth(month),
        );

    expect(await spent('2026-11'), 15000);
    expect(await spent('2026-10'), 0);
  });

  test('the daily chart puts an early expense on its own day', () async {
    final report = await container.read(
      spendingOverTimeProvider(DateRangeFilter.forMonth('2026-11')).future,
    );

    expect(report.items, hasLength(30));
    expect(report.items.first.date.day, 1);
    expect(report.items.first.amount, 15000);
  });

  test('week and custom filters cover whole local days', () {
    final week = DateRangeFilter.forWeek(DateTime(2026, 11, 4, 9));
    expect(week.startDate.isAtSameMomentAs(DateTime(2026, 11, 2)), isTrue);
    expect(
      week.endDate.isAtSameMomentAs(DateTime(2026, 11, 8, 23, 59, 59, 999)),
      isTrue,
    );

    final custom = DateRangeFilter.custom(
      start: DateTime(2026, 11, 1),
      end: DateTime(2026, 11, 3),
    );
    expect(custom.startDate.isAtSameMomentAs(DateTime(2026, 11)), isTrue);
    expect(
      custom.endDate.isAtSameMomentAs(DateTime(2026, 11, 3, 23, 59, 59, 999)),
      isTrue,
    );
  });

  test('the time printed on a receipt is local time', () {
    final date = const ReceiptParser().extractDate(['31/10/2026 19:30']);

    expect(date!.isAtSameMomentAs(DateTime(2026, 10, 31, 19, 30)), isTrue);
  });
}
