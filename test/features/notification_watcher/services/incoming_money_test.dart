import 'package:budget_tracker/core/constants/default_categories.dart';
import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/converters/transaction_type.dart';
import 'package:budget_tracker/database/database_provider.dart';
import 'package:budget_tracker/features/notification_watcher/constants/watched_apps.dart';
import 'package:budget_tracker/features/notification_watcher/providers/draft_transaction_provider.dart';
import 'package:budget_tracker/features/notification_watcher/providers/notification_watcher_provider.dart';
import 'package:budget_tracker/features/notification_watcher/services/notification_parser.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const parser = NotificationParser();

  group('Money coming in is never recorded as an expense', () {
    test('incoming transfer names the sender', () {
      final result = parser.parse(
        appPackage: 'com.bca',
        body: 'Transfer masuk Rp 500.000 dari BUDI SANTOSO ke rek *1234 berhasil.',
      );

      expect(result!.type, TransactionType.income);
      expect(result.amount, 500000);
      expect(result.merchant, 'BUDI SANTOSO');
      expect(result.source, 'BCA');
      expect(result.suggestedCategoryId, DefaultCategories.otherIncomeId);
    });

    test('incoming money without a sender is still income', () {
      final result = parser.parse(
        appPackage: 'id.dana',
        body: 'Dana masuk sebesar Rp 75.000 ke saldo DANA kamu.',
      );

      expect(result!.type, TransactionType.income);
      expect(result.amount, 75000);
    });

    test('"Kamu menerima transfer" is income', () {
      final result = parser.parse(
        appPackage: 'com.gojek.gopay',
        body: 'Kamu menerima transfer Rp 20.000 dari SITI.',
      );

      expect(result!.type, TransactionType.income);
      expect(result.merchant, 'SITI');
    });

    test('a salary payment is filed under salary', () {
      final result = parser.parse(
        appPackage: 'id.co.bri.brimo',
        body: 'Dana masuk Rp 3.500.000 dari PT MAJU JAYA (GAJI OKT).',
      );

      expect(result!.type, TransactionType.income);
      expect(result.suggestedCategoryId, DefaultCategories.salaryId);
    });

    test('an outgoing transfer is still an expense', () {
      final result = parser.parse(
        appPackage: 'id.co.bri.brimo',
        body: 'Transfer keluar Rp 100.000 ke AHMAD berhasil.',
      );

      expect(result!.type, TransactionType.expense);
    });
  });

  group('Pending drafts', () {
    late AppDatabase db;
    late ProviderContainer container;

    setUp(() {
      db = AppDatabase.inMemory(seedDefaults: true);
      container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)],
      );
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test('confirm all files incoming money under an income category', () async {
      await container.read(notificationLogServiceProvider).logRaw(
            appPackage: 'com.bca',
            body: 'Transfer masuk Rp 500.000 dari BUDI ke rek *1234',
          );
      final drafts =
          await container.read(pendingDraftTransactionsProvider.future);
      await container
          .read(draftTransactionControllerProvider.notifier)
          .confirmAll(drafts);

      final saved =
          (await db.transactionDao.getTransactionsWithCategory()).single;
      expect(saved.transaction.type, TransactionType.income);
      expect(saved.category!.type, TransactionType.income);
    });

    test('messages that are not about a payment are left out', () async {
      final logs = container.read(notificationLogServiceProvider);
      await logs.logRaw(
        appPackage: 'com.gojek.app',
        body: 'Driver kamu sudah sampai di titik jemput.',
      );
      await logs.logRaw(
        appPackage: 'com.shopee.id',
        body: 'Flash sale mulai jam 12, harga mulai Rp 1.000!',
      );

      expect(
        await container.read(pendingDraftTransactionsProvider.future),
        isEmpty,
      );
    });

    test('a payment in an unknown wording stays in the list', () async {
      await container.read(notificationLogServiceProvider).logRaw(
            appPackage: 'com.bca',
            body: 'Kartu debit Anda dipakai. Nominal Rp 45.000.',
          );

      final drafts =
          await container.read(pendingDraftTransactionsProvider.future);
      expect(drafts.single.isRecognized, isFalse);
    });
  });

  test('watched apps use the package names published on Google Play', () {
    const published = {
      'id.bmri.livin': 'mandiri',
      'src.com.bni': 'bni',
      'id.bni.wondr': 'bni',
      'id.co.bankbkemobile.digitalbank': 'seabank',
      'com.bsm.activity2': 'bsi',
      'co.id.bankbsi.superapp': 'bsi',
      'net.myinfosys.PermataMobileX': 'permata',
    };

    published.forEach((package, appId) {
      expect(WatchedApps.findByPackage(package)?.id, appId, reason: package);
    });
  });
}
