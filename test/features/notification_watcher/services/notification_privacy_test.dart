import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/database_provider.dart';
import 'package:budget_tracker/features/notification_watcher/providers/notification_watcher_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notification_listener_service/notification_event.dart';

/// The listener can read every notification of a watched app, so the app keeps
/// only what it needs.
void main() {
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

  ServiceNotificationEvent event(
    String package,
    String content, {
    DateTime? at,
  }) =>
      ServiceNotificationEvent(
        id: 1,
        title: '',
        canReply: false,
        haveExtraPicture: false,
        hasRemoved: false,
        packageName: package,
        content: content,
        onGoing: false,
        timestamp: (at ?? DateTime(2026, 10, 30)).millisecondsSinceEpoch,
        appIcon: null,
        extrasPicture: null,
        largeIcon: null,
      );

  test('chats and promotions are not stored', () async {
    final watcher = container.read(notificationWatcherServiceProvider);
    for (final message in [
      event('com.gojek.app', 'Driver: saya sudah di depan ya kak'),
      event('com.bca', 'Kode OTP Anda 123456. Jangan berikan kepada siapa pun.'),
      event('com.shopee.id', 'Flash sale mulai jam 12, harga mulai Rp 1.000!'),
    ]) {
      expect(await watcher.processEvent(message), isNull);
    }

    expect(await db.notificationLogDao.getAllLogs(), isEmpty);
  });

  test('the text of handled notifications is erased after 30 days', () async {
    final watcher = container.read(notificationWatcherServiceProvider);
    final logs = container.read(notificationLogServiceProvider);
    final old = event(
      'com.bca',
      'Pembelian di INDOMARET Rp 45.000',
      at: DateTime.now().subtract(const Duration(days: 31)),
    );
    final saved = await watcher.processEvent(old);
    await logs.dismissLog(saved!.log.id);

    await logs.eraseOldText();

    final row = (await db.notificationLogDao.getAllLogs()).single;
    expect(row.title, isNull);
    expect(row.body, isNull);
    // The row itself stays, so the same notification is still recognised.
    expect(await watcher.processEvent(old), isNull);
  });

  test('notifications still waiting for review keep their text', () async {
    await container.read(notificationWatcherServiceProvider).processEvent(
          event(
            'com.bca',
            'Pembelian di INDOMARET Rp 45.000',
            at: DateTime.now().subtract(const Duration(days: 31)),
          ),
        );

    await container.read(notificationLogServiceProvider).eraseOldText();

    expect(
      (await db.notificationLogDao.getAllLogs()).single.body,
      contains('INDOMARET'),
    );
  });
}
