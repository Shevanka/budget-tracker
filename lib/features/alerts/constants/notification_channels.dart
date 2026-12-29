import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Centralized notification channels and details configuration for Android.
abstract final class NotificationChannels {
  /// Channel for 80% budget threshold warning alerts.
  static const budgetWarning = AndroidNotificationChannel(
    'budget_warnings',
    'Budget hampir habis (80%)',
    description: 'Saat pengeluaran mencapai 80% budget',
    importance: Importance.high,
  );

  /// Channel for 100% budget threshold exceeded alerts.
  static const budgetExceeded = AndroidNotificationChannel(
    'budget_exceeded',
    'Budget terlampaui (100%)',
    description: 'Saat pengeluaran mencapai 100% budget',
    importance: Importance.max,
  );

  /// Channel for daily reminders and review notifications.
  static const budgetReminder = AndroidNotificationChannel(
    'budget_reminders',
    'Pengingat dan transaksi baru',
    description: 'Pengingat harian dan transaksi yang perlu ditinjau',
    importance: Importance.defaultImportance,
  );

  /// All notification channels registered with the system.
  static const allChannels = [
    budgetWarning,
    budgetExceeded,
    budgetReminder,
  ];

  /// Android notification details for 80% warning alerts.
  static const warningDetails = AndroidNotificationDetails(
    'budget_warnings',
    'Budget hampir habis (80%)',
    channelDescription: 'Saat pengeluaran mencapai 80% budget',
    importance: Importance.high,
    priority: Priority.high,
    icon: '@mipmap/ic_launcher',
  );

  /// Android notification details for 100% exceeded alerts.
  static const exceededDetails = AndroidNotificationDetails(
    'budget_exceeded',
    'Budget terlampaui (100%)',
    channelDescription: 'Saat pengeluaran mencapai 100% budget',
    importance: Importance.max,
    priority: Priority.max,
    icon: '@mipmap/ic_launcher',
  );

  /// Android notification details for reminders.
  static const reminderDetails = AndroidNotificationDetails(
    'budget_reminders',
    'Pengingat dan transaksi baru',
    channelDescription: 'Pengingat harian dan transaksi yang perlu ditinjau',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
    icon: '@mipmap/ic_launcher',
  );
}
