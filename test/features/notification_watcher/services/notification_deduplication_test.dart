import 'package:budget_tracker/core/constants/default_categories.dart';
import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/database_provider.dart';
import 'package:budget_tracker/features/notification_watcher/providers/draft_transaction_provider.dart';
import 'package:budget_tracker/features/notification_watcher/providers/notification_watcher_provider.dart';
import 'package:budget_tracker/features/transactions/providers/transactions_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notification_listener_service/notification_event.dart';

/// A notification stays in the Android drawer until the user swipes it away,
/// so the app reads the same one again on every launch and every resume.
void main() {
  late AppDatabase db;
  late ProviderContainer container;

  ServiceNotificationEvent drawerNotification({
    String content = 'Pembelian di INDOMARET Rp 45.000,00 di rek *1234',
    int timestamp = 1790000000000,
  }) =>
      ServiceNotificationEvent(
        id: 7,
        title: 'm-BCA',
        canReply: false,
        haveExtraPicture: false,
        hasRemoved: false,
        packageName: 'com.bca',
        content: content,
        onGoing: false,
        timestamp: timestamp,
        appIcon: null,
        extrasPicture: null,
        largeIcon: null,
      );

  Future<void> readDrawer(ServiceNotificationEvent event) =>
      container.read(notificationWatcherServiceProvider).processEvent(event);

  setUp(() async {
    db = AppDatabase.inMemory(seedDefaults: true);
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  test('reading the same drawer notification twice keeps one draft', () async {
    await readDrawer(drawerNotification());
    await readDrawer(drawerNotification());

    expect(await db.notificationLogDao.getUnparsedLogs(), hasLength(1));
  });

  test('a repeated read does not announce the transaction again', () async {
    final watcher = container.read(notificationWatcherServiceProvider);

    expect(await watcher.processEvent(drawerNotification()), isNotNull);
    expect(await watcher.processEvent(drawerNotification()), isNull);
  });

  test('two real purchases with the same text at different times are both kept',
      () async {
    await readDrawer(drawerNotification(timestamp: 1790000000000));
    await readDrawer(drawerNotification(timestamp: 1790003600000));

    expect(await db.notificationLogDao.getUnparsedLogs(), hasLength(2));
  });

  test('a confirmed draft does not come back on the next read', () async {
    await readDrawer(drawerNotification());
    final drafts =
        await container.read(pendingDraftTransactionsProvider.future);
    final saved = await container
        .read(draftTransactionControllerProvider.notifier)
        .confirmDraft(
          draft: drafts.single,
          categoryId: DefaultCategories.shoppingId,
        );
    expect(saved, isTrue);

    await readDrawer(drawerNotification());

    expect(await db.notificationLogDao.getUnparsedLogs(), isEmpty);
  });

  test('a skipped draft does not come back on the next read', () async {
    await readDrawer(drawerNotification());
    final log = (await db.notificationLogDao.getUnparsedLogs()).single;
    await container
        .read(draftTransactionControllerProvider.notifier)
        .dismissDraft(log.id);

    await readDrawer(drawerNotification());

    expect(await db.notificationLogDao.getUnparsedLogs(), isEmpty);
  });

  test('a transaction saved from a notification can be deleted and restored',
      () async {
    await readDrawer(drawerNotification());
    final drafts =
        await container.read(pendingDraftTransactionsProvider.future);
    await container
        .read(draftTransactionControllerProvider.notifier)
        .confirmDraft(
          draft: drafts.single,
          categoryId: DefaultCategories.shoppingId,
        );
    final saved =
        (await db.transactionDao.getTransactionsWithCategory()).single;

    final controller = container.read(transactionControllerProvider.notifier);
    final deleted =
        await controller.deleteTransactionWithUndo(saved.transaction.id);

    expect(deleted, isNotNull);
    expect(await db.transactionDao.getTransactionsWithCategory(), isEmpty);
    // The notification must not turn into a draft again after the delete.
    await readDrawer(drawerNotification());
    expect(await db.notificationLogDao.getUnparsedLogs(), isEmpty);

    expect(await controller.restoreTransaction(deleted!), isTrue);
    expect(await db.transactionDao.getTransactionsWithCategory(), hasLength(1));
  });
}
