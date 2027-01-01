import 'package:budget_tracker/core/constants/default_categories.dart';
import 'package:budget_tracker/database/app_database.dart';
import 'package:budget_tracker/database/converters/transaction_type.dart';
import 'package:budget_tracker/database/database_provider.dart';
import 'package:budget_tracker/features/alerts/providers/alerts_provider.dart';
import 'package:budget_tracker/features/alerts/services/notification_service.dart';
import 'package:budget_tracker/features/smart_recording/providers/smart_reminder_provider.dart';
import 'package:budget_tracker/features/smart_recording/services/smart_reminder_service.dart';
import 'package:budget_tracker/features/transactions/providers/transactions_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records what Android would have scheduled, like the real alarm list does.
class FakeNotificationService extends Fake implements NotificationService {
  final Map<int, DateTime> scheduled = {};

  @override
  bool get isInitialized => true;

  @override
  Future<void> scheduleReminder({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    String? payload,
  }) async {
    scheduled[id] = at;
  }

  @override
  Future<void> cancel(int id) async => scheduled.remove(id);

  List<DateTime> get times => scheduled.values.toList()..sort();
}

void main() {
  late AppDatabase db;
  late FakeNotificationService notifications;

  setUp(() {
    db = AppDatabase.inMemory(seedDefaults: true);
    notifications = FakeNotificationService();
  });

  tearDown(() => db.close());

  Future<void> spend(DateTime date) => db.transactionDao.insertTransaction(
        TransactionsCompanion.insert(
          id: 'tx-$date',
          amount: 15000,
          type: TransactionType.expense,
          categoryId: DefaultCategories.foodId,
          source: 'Tunai',
          date: date.toUtc(),
          createdAt: date.toUtc(),
        ),
      );

  SmartReminderService serviceAt(DateTime now) => SmartReminderService(
        db: db,
        notificationService: notifications,
        clock: () => now,
      );

  group('syncSchedule', () {
    test('plans one reminder a day at the chosen time', () async {
      await serviceAt(DateTime(2026, 10, 30, 9))
          .syncSchedule(enabled: true, hour: 20, minute: 15);

      expect(notifications.times, hasLength(SmartReminderService.scheduledDays));
      expect(notifications.times.first, DateTime(2026, 10, 30, 20, 15));
      expect(notifications.times[1], DateTime(2026, 10, 31, 20, 15));
      expect(notifications.times[2], DateTime(2026, 11, 1, 20, 15));
    });

    test('skips today once an expense is recorded', () async {
      await spend(DateTime(2026, 10, 30, 7));

      await serviceAt(DateTime(2026, 10, 30, 9))
          .syncSchedule(enabled: true, hour: 20, minute: 0);

      expect(notifications.times.first, DateTime(2026, 10, 31, 20));
    });

    test('skips today when the time has already passed', () async {
      await serviceAt(DateTime(2026, 10, 30, 21))
          .syncSchedule(enabled: true, hour: 20, minute: 0);

      expect(notifications.times.first, DateTime(2026, 10, 31, 20));
    });

    test('a new time replaces the old plan', () async {
      final service = serviceAt(DateTime(2026, 10, 30, 9));
      await service.syncSchedule(enabled: true, hour: 20, minute: 0);
      await service.syncSchedule(enabled: true, hour: 21, minute: 30);

      expect(notifications.times.map((t) => t.hour).toSet(), {21});
    });

    test('turning the reminder off clears the plan', () async {
      final service = serviceAt(DateTime(2026, 10, 30, 9));
      await service.syncSchedule(enabled: true, hour: 20, minute: 0);
      await service.syncSchedule(enabled: false, hour: 20, minute: 0);

      expect(notifications.scheduled, isEmpty);
    });
  });

  test('the plan follows the settings and new expenses', () async {
    final now = DateTime.now();
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        notificationServiceProvider.overrideWithValue(notifications),
      ],
    );
    addTearDown(container.dispose);
    container.read(smartReminderTimeProvider.notifier).state =
        const TimeOfDay(hour: 23, minute: 59);
    container.listen(smartReminderSyncProvider, (_, _) {});

    bool remindsToday() => notifications.times.any((t) => t.day == now.day);
    await pumpEventQueue(times: 50);
    expect(remindsToday(), isTrue);

    await container.read(transactionControllerProvider.notifier).createTransaction(
          amount: 12000,
          type: TransactionType.expense,
          categoryId: DefaultCategories.foodId,
          source: 'Tunai',
          date: now,
        );
    await pumpEventQueue(times: 50);
    expect(remindsToday(), isFalse);
    expect(notifications.scheduled, isNotEmpty);

    container.read(smartReminderEnabledProvider.notifier).state = false;
    await pumpEventQueue(times: 50);
    expect(notifications.scheduled, isEmpty);
  });
}
