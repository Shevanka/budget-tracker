import '../../../database/app_database.dart';
import '../../../database/converters/transaction_type.dart';
import '../../../routing/app_routes.dart';
import '../../alerts/services/notification_service.dart';
import '../models/smart_reminder_status.dart';

/// Service responsible for daily smart reminder notifications ("Did you spend today?").
///
/// Evaluates daily transaction recording and reminds users if they haven't logged
/// any expenses for the day.
class SmartReminderService {
  final AppDatabase _db;
  final NotificationService _notificationService;
  final DateTime Function() _clock;

  Future<void> _lastSync = Future.value();

  /// Default notification ID for the smart reminder.
  static const int reminderNotificationId = 888888;

  /// First notification ID of the scheduled reminders, one ID per day.
  static const int firstScheduledId = 888900;

  /// How many days ahead reminders are scheduled. The plan is renewed every
  /// time the app is opened.
  static const int scheduledDays = 14;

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

  /// Evaluates today's transactions and sends a smart reminder notification if no expenses
  /// were recorded, or if [force] is true (e.g. for testing / simulation from settings).
  Future<SmartReminderStatus> evaluateAndRemind({bool force = false}) async {
    final todayExpenses = await _todayExpenses();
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

  /// Replaces the scheduled reminders with one per day at [hour]:[minute].
  ///
  /// Today is skipped once an expense is recorded or the time has passed.
  /// Android shows these notifications itself, so the app may be closed.
  Future<void> syncSchedule({
    required bool enabled,
    required int hour,
    required int minute,
  }) {
    // Runs one after another, so an older plan never overwrites a newer one.
    return _lastSync = _lastSync.then(
      (_) => _replaceSchedule(enabled: enabled, hour: hour, minute: minute),
    );
  }

  Future<void> _replaceSchedule({
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    if (!_notificationService.isInitialized) return;

    for (var day = 0; day < scheduledDays; day++) {
      await _notificationService.cancel(firstScheduledId + day);
    }
    if (!enabled) {
      await _notificationService.cancel(reminderNotificationId);
      return;
    }

    final now = _clock();
    final hasExpenseToday = (await _todayExpenses()).isNotEmpty;
    for (var day = 0; day < scheduledDays; day++) {
      final at = DateTime(now.year, now.month, now.day + day, hour, minute);
      if (!at.isAfter(now) || (day == 0 && hasExpenseToday)) continue;

      await _notificationService.scheduleReminder(
        id: firstScheduledId + day,
        title: defaultTitle,
        body: defaultBody,
        at: at,
        payload: AppRoute.addTransaction.path,
      );
    }
  }

  Future<List<Transaction>> _todayExpenses() async {
    final now = _clock();
    final transactions = await _db.transactionDao.getTransactionsByDateRange(
      DateTime(now.year, now.month, now.day),
      DateTime(now.year, now.month, now.day, 23, 59, 59, 999),
    );
    return transactions
        .where((t) => t.type == TransactionType.expense)
        .toList();
  }
}
