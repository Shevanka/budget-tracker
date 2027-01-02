import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Centralized notification channels and details configuration for Android.
abstract final class NotificationChannels {
  /// Channel for 80% budget threshold warning alerts.
  static const budgetWarning = AndroidNotificationChannel(
    'budget_warnings',
    'Peringatan anggaran (80%)',
    description: 'Muncul saat pengeluaran mencapai 80% dari batas anggaran',
    importance: Importance.high,
  );

  /// Channel for 100% budget threshold exceeded alerts.
  static const budgetExceeded = AndroidNotificationChannel(
    'budget_exceeded',
    'Anggaran terlampaui (100%)',
    description: 'Muncul saat pengeluaran melebihi batas anggaran',
    importance: Importance.max,
  );

  /// Channel for daily reminders and review notifications.
  static const budgetReminder = AndroidNotificationChannel(
    'budget_reminders',
    'Pengingat catatan',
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
    'Peringatan anggaran (80%)',
    channelDescription: 'Muncul saat pengeluaran mencapai 80% dari batas anggaran',
    importance: Importance.high,
    priority: Priority.high,
    icon: 'ic_notification',
  );

  /// Android notification details for 100% exceeded alerts.
  static const exceededDetails = AndroidNotificationDetails(
    'budget_exceeded',
    'Anggaran terlampaui (100%)',
    channelDescription: 'Muncul saat pengeluaran melebihi batas anggaran',
    importance: Importance.max,
    priority: Priority.max,
    icon: 'ic_notification',
  );

  /// Android notification details for reminders.
  static const reminderDetails = AndroidNotificationDetails(
    'budget_reminders',
    'Pengingat catatan',
    channelDescription: 'Pengingat harian dan transaksi yang perlu ditinjau',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
    icon: 'ic_notification',
  );
}
