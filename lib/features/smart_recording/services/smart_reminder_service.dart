import 'package:flutter/foundation.dart';

import '../../../database/app_database.dart';
import '../../../database/converters/transaction_type.dart';
import '../../../routing/app_routes.dart';
import '../../alerts/services/notification_service.dart';
import '../models/smart_reminder_status.dart';

/// Service responsible for periodic smart reminder notifications ("Did you spend today?").
///
/// Evaluates daily transaction recording and reminds users if they haven't logged
/// any expenses for the day.
class SmartReminderService {
  final AppDatabase _db;
  final NotificationService _notificationService;
  final DateTime Function() _clock;

  Future<void> _pendingSync = Future.value();

  /// Default notification ID for the smart reminder.
  static const int reminderNotificationId = 888888;

  /// Standard English notification title and body.
  static const String defaultTitle = 'Did you spend today?';
  static const String defaultBody =
      "You haven't recorded any expenses today. Tap to add your spending before the day ends!";

  /// Standard Indonesian notification title and body.
  static const String defaultIndonesianTitle = 'Sudah catat pengeluaran hari ini?';
  static const String defaultIndonesianBody =
      'Kamu belum mencatat pengeluaran hari ini. Ketuk untuk mencatat transaksi sebelum hari berganti!';

  SmartReminderService({
    required AppDatabase db,
    required NotificationService notificationService,
    DateTime Function()? clock,
  })  : _db = db,
        _notificationService = notificationService,
        _clock = clock ?? DateTime.now;

  /// How many days ahead reminders are scheduled. They stop if the app is not
  /// opened for longer than this.
  static const int scheduledDays = 7;

  /// Notification ID of the scheduled reminder for [weekday] (1 = Monday).
  static int scheduledNotificationId(int weekday) =>
      reminderNotificationId + weekday;

  /// Evaluates today's transactions and sends a smart reminder notification if no expenses
  /// were recorded, or if [force] is true (e.g. for testing / simulation from settings).
  Future<SmartReminderStatus> evaluateAndRemind({bool force = false}) async {
    final now = _clock();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);

    final todayTransactions =
        await _db.transactionDao.getTransactionsByDateRange(startOfDay, endOfDay);

    final todayExpenses = todayTransactions
        .where((t) => t.type == TransactionType.expense)
        .toList();

    final expenseCount = todayExpenses.length;
    final expenseSum = todayExpenses.fold<int>(0, (sum, t) => sum + t.amount);

    if (expenseCount == 0 || force) {
      const title = defaultTitle;
      final body = expenseCount == 0
          ? defaultBody
          : 'Great job! You have logged $expenseCount expense${expenseCount > 1 ? 's' : ''} today.';

      await _notificationService.showReminder(
        id: reminderNotificationId,
        title: title,
        body: body,
        payload: AppRoute.addTransaction.path,
      );

      return SmartReminderStatus(
        didNotify: true,
        todayExpenseCount: expenseCount,
        todayExpenseSum: expenseSum,
        notificationTitle: title,
        notificationBody: body,
        message: expenseCount == 0
            ? 'Reminder sent: No expenses recorded today.'
            : 'Simulated reminder sent: $expenseCount expense(s) already logged.',
      );
    }

    return SmartReminderStatus(
      didNotify: false,
      todayExpenseCount: expenseCount,
      todayExpenseSum: expenseSum,
      message: 'Reminder skipped: User already logged $expenseCount expense(s) today.',
    );
  }

  /// Replaces the scheduled daily reminders for the next [scheduledDays] days.
  ///
  /// Today is skipped if its time has passed or an expense is already recorded.
  /// Call this whenever the settings or transactions change and when the app is
  /// opened. Calls run one at a time so an older one cannot overwrite a newer one.
  Future<void> syncSchedule({
    required bool enabled,
    required int hour,
    required int minute,
  }) {
    final next = _pendingSync.then(
      (_) => _syncSchedule(enabled: enabled, hour: hour, minute: minute),
    );
    _pendingSync = next.catchError(
      (Object e) => debugPrint('Failed to sync daily reminders: $e'),
    );
    return _pendingSync;
  }

  Future<void> _syncSchedule({
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    for (var weekday = 1; weekday <= scheduledDays; weekday++) {
      await _notificationService.cancel(scheduledNotificationId(weekday));
    }
    if (!enabled) {
      await _notificationService.cancel(reminderNotificationId);
      return;
    }

    final now = _clock();
    final todayTransactions = await _db.transactionDao.getTransactionsByDateRange(
      DateTime(now.year, now.month, now.day),
      DateTime(now.year, now.month, now.day, 23, 59, 59, 999),
    );
    final hasExpenseToday =
        todayTransactions.any((t) => t.type == TransactionType.expense);

    for (var offset = 0; offset < scheduledDays; offset++) {
      final date = DateTime(now.year, now.month, now.day + offset, hour, minute);
      if (!date.isAfter(now) || (offset == 0 && hasExpenseToday)) continue;

      await _notificationService.scheduleReminder(
        id: scheduledNotificationId(date.weekday),
        title: defaultTitle,
        body: defaultBody,
        scheduledDate: date,
        payload: AppRoute.addTransaction.path,
      );
    }
  }
}
