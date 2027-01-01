import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../routing/app_routes.dart';
import '../../../alerts/providers/alerts_provider.dart';
import '../../../notification_watcher/constants/watched_apps.dart';
import '../../../notification_watcher/presentation/widgets/notification_access_dialog.dart';
import '../../../notification_watcher/presentation/widgets/watched_apps_dialog.dart';
import '../../../notification_watcher/providers/notification_watcher_provider.dart';
import '../../../smart_recording/providers/smart_reminder_provider.dart';

/// Settings screen providing links to budget and category management,
/// and toggles/permission controls for budget threshold notifications (Android 13+)
/// and the bank/e-wallet notification watcher (Special App Access).
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen>
    with WidgetsBindingObserver {
  bool _awaitingAccessPermission = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(notificationPermissionProvider.notifier).refresh();
      ref.read(notificationAccessPermissionProvider.notifier).refresh().then((_) {
        final hasAccess =
            ref.read(notificationAccessPermissionProvider).valueOrNull ?? false;
        if (hasAccess && _awaitingAccessPermission) {
          _awaitingAccessPermission = false;
          ref.read(notificationWatcherEnabledProvider.notifier).state = true;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Budget alerts permission
    final alertPermissionAsync = ref.watch(notificationPermissionProvider);
    final isAlertPermissionGranted = alertPermissionAsync.valueOrNull ?? false;

    // Smart Spending Reminder
    final isReminderEnabled = ref.watch(smartReminderEnabledProvider);
    final reminderTime = ref.watch(smartReminderTimeProvider);

    // Notification watcher access permission & toggle
    final accessPermissionAsync = ref.watch(notificationAccessPermissionProvider);
    final hasNotificationAccess = accessPermissionAsync.valueOrNull ?? false;
    final isWatcherEnabled = ref.watch(notificationWatcherEnabledProvider);
    final enabledWatchedAppIds = ref.watch(enabledWatchedAppIdsProvider);

    final String watchedAppsSubtitle;
    if (enabledWatchedAppIds.isEmpty) {
      watchedAppsSubtitle = 'Belum ada yang dipilih — ketuk untuk memilih';
    } else if (enabledWatchedAppIds.length == WatchedApps.allApps.length) {
      watchedAppsSubtitle =
          'Semua ${WatchedApps.allApps.length} bank & e-wallet aktif (BCA, Mandiri, GoPay, dll.)';
    } else {
      watchedAppsSubtitle =
          '${enabledWatchedAppIds.length} dari ${WatchedApps.allApps.length} bank & e-wallet aktif';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: ListView(
        children: [
          // Section: Budget & Data
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Anggaran & Data',
              style: theme.textTheme.titleSmall?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: const Text('Kategori'),
            subtitle: const Text('Kelola kategori pengeluaran dan pemasukan'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoute.categoryManager.path),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.tune_outlined),
            title: const Text('Atur Anggaran'),
            subtitle: const Text('Tentukan batas anggaran bulanan'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoute.budgetSetup.path),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.document_scanner_outlined),
            title: const Text('Tinjau Transaksi Terdeteksi'),
            subtitle: const Text('Periksa transaksi dari notifikasi bank'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoute.smartRecordingReview.path),
          ),
          const Divider(),

          // Section: Notifications & Alerts (Android 13+ POST_NOTIFICATIONS)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Notifikasi & Peringatan',
              style: theme.textTheme.titleSmall?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SwitchListTile(
            secondary: Icon(
              isAlertPermissionGranted
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_off_outlined,
            ),
            title: const Text('Notifikasi Anggaran'),
            subtitle: Text(
              isAlertPermissionGranted
                  ? 'Aktif — peringatan saat 80% dan 100%'
                  : 'Nonaktif — ketuk untuk memberi izin notifikasi',
            ),
            value: isAlertPermissionGranted,
            onChanged: (value) async {
              if (value) {
                final granted = await ref
                    .read(notificationPermissionProvider.notifier)
                    .requestPermission();
                if (!granted && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Izin notifikasi ditolak. Aktifkan lewat pengaturan sistem.',
                      ),
                    ),
                  );
                }
              } else {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Untuk mematikan notifikasi, ubah izinnya di pengaturan sistem.',
                      ),
                    ),
                  );
                }
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.notification_add_outlined),
            title: const Text('Coba Peringatan Anggaran'),
            subtitle: const Text('Kirim contoh notifikasi 80%'),
            enabled: isAlertPermissionGranted,
            onTap: isAlertPermissionGranted
                ? () async {
                    await ref.read(notificationServiceProvider).showBudgetWarning(
                          id: 999999,
                          title: 'Peringatan Anggaran: Simulasi',
                          body:
                              'Pengeluaran untuk Makanan telah mencapai 85% (Rp 850.000 dari Rp 1.000.000).',
                        );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Contoh notifikasi terkirim!'),
                        ),
                      );
                    }
                  }
                : null,
          ),
          SwitchListTile(
            secondary: Icon(
              isReminderEnabled
                  ? Icons.alarm_on_outlined
                  : Icons.alarm_off_outlined,
            ),
            title: const Text('Pengingat Harian'),
            subtitle: Text(
              !isReminderEnabled
                  ? 'Nonaktif — nyalakan untuk diingatkan jika belum mencatat'
                  : isAlertPermissionGranted
                      ? 'Aktif pukul ${reminderTime.format(context)}, hanya jika belum mencatat'
                      : 'Perlu izin notifikasi — nyalakan Notifikasi Anggaran di atas',
            ),
            value: isReminderEnabled,
            onChanged: (value) {
              ref.read(smartReminderEnabledProvider.notifier).state = value;
            },
          ),
          ListTile(
            leading: const Icon(Icons.schedule_outlined),
            title: const Text('Jam Pengingat'),
            subtitle: Text(reminderTime.format(context)),
            trailing: const Icon(Icons.chevron_right),
            enabled: isReminderEnabled,
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: reminderTime,
              );
              if (picked != null) {
                ref.read(smartReminderTimeProvider.notifier).state = picked;
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.schedule_send_outlined),
            title: const Text('Coba Pengingat Harian'),
            subtitle: const Text('Kirim contoh pengingat sekarang'),
            enabled: isAlertPermissionGranted,
            onTap: isAlertPermissionGranted
                ? () async {
                    final status = await ref
                        .read(smartReminderServiceProvider)
                        .evaluateAndRemind(force: true);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(status.message),
                        ),
                      );
                    }
                  }
                : null,
          ),
          const Divider(),

          // Section: Notification Watcher (Bank & E-Wallet Auto-Recording)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Catat Otomatis dari Notifikasi',
              style: theme.textTheme.titleSmall?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SwitchListTile(
            secondary: Icon(
              hasNotificationAccess && isWatcherEnabled
                  ? Icons.mark_email_read_outlined
                  : Icons.mark_email_unread_outlined,
            ),
            title: const Text('Pantau Bank & E-Wallet'),
            subtitle: Text(
              !hasNotificationAccess
                  ? 'Perlu izin — ketuk untuk memberi Akses Notifikasi'
                  : isWatcherEnabled
                      ? 'Aktif — membaca BCA, Mandiri, BNI, GoPay, dll.'
                      : 'Dijeda — nyalakan untuk mencatat otomatis',
            ),
            value: isWatcherEnabled && hasNotificationAccess,
            onChanged: (value) async {
              if (value) {
                if (!hasNotificationAccess) {
                  _awaitingAccessPermission = true;
                  await NotificationAccessDialog.show(context);
                } else {
                  ref.read(notificationWatcherEnabledProvider.notifier).state = true;
                }
              } else {
                _awaitingAccessPermission = false;
                ref.read(notificationWatcherEnabledProvider.notifier).state = false;
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.security_outlined),
            title: const Text('Status Akses Notifikasi'),
            subtitle: Text(
              hasNotificationAccess
                  ? 'Diizinkan — pasif dan hemat baterai'
                  : 'Belum diizinkan — perlu izin khusus Android',
            ),
            trailing: hasNotificationAccess
                ? const Icon(Icons.check_circle, color: Colors.green, size: 20)
                : TextButton(
                    onPressed: () {
                      _awaitingAccessPermission = true;
                      NotificationAccessDialog.show(context);
                    },
                    child: const Text('Izinkan'),
                  ),
            onTap: !hasNotificationAccess
                ? () {
                    _awaitingAccessPermission = true;
                    NotificationAccessDialog.show(context);
                  }
                : null,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.apps_rounded),
            title: const Text('Aplikasi yang Dipantau'),
            subtitle: Text(watchedAppsSubtitle),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${enabledWatchedAppIds.length}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right),
              ],
            ),
            onTap: () => WatchedAppsDialog.show(context),
          ),
        ],
      ),
    );
  }
}
