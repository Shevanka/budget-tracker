import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/widgets.dart';
import '../../constants/watched_apps.dart';
import '../../providers/notification_watcher_provider.dart';

/// Explains why the app reads notifications and opens the Android page where
/// that access is granted or withdrawn.
///
/// Turns the watcher on and closes once the user comes back with access.
class NotificationAccessScreen extends ConsumerStatefulWidget {
  const NotificationAccessScreen({super.key});

  @override
  ConsumerState<NotificationAccessScreen> createState() =>
      _NotificationAccessScreenState();
}

class _NotificationAccessScreenState
    extends ConsumerState<NotificationAccessScreen>
    with WidgetsBindingObserver {
  bool _awaitingAccess = false;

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
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state != AppLifecycleState.resumed) return;
    await ref.read(notificationAccessPermissionProvider.notifier).refresh();
    if (!mounted) return;
    _finishIfGranted(
      ref.read(notificationAccessPermissionProvider).valueOrNull ?? false,
    );
  }

  Future<void> _openSystemSettings() async {
    _awaitingAccess =
        !await ref.read(notificationAccessPermissionProvider.future);
    final granted = await ref
        .read(notificationAccessPermissionProvider.notifier)
        .requestPermission();
    if (mounted) _finishIfGranted(granted);
  }

  void _finishIfGranted(bool granted) {
    if (!granted || !_awaitingAccess) return;
    _awaitingAccess = false;
    ref.read(notificationWatcherEnabledProvider.notifier).state = true;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Catat otomatis sudah menyala')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    Widget point(IconData icon, String title, String text) => Padding(
          padding: const EdgeInsets.only(top: 24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Icon(icon, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall),
                    Text(
                      text,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Catat otomatis')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Transaksi bank tercatat tanpa mengetik',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Izinkan aplikasi membaca notifikasi bank dan e-wallet. Anda '
              'tetap memeriksa setiap transaksi sebelum dicatat.',
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
            const SizedBox(height: 4),
            point(
              Icons.lock_outline,
              'Tetap di ponsel Anda',
              'Notifikasi dianalisis di ponsel dan tidak dikirim ke internet.',
            ),
            point(
              Icons.notifications_outlined,
              'Hanya aplikasi pilihan Anda',
              '${WatchedApps.allApps.length} bank dan e-wallet didukung, bisa '
                  'dimatikan satu per satu.',
            ),
            point(
              Icons.settings_outlined,
              'Bisa dicabut kapan saja',
              'Lewat Setelan, Izin akses notifikasi.',
            ),
            const SizedBox(height: 24),
            Text(
              'Di halaman berikutnya, pilih Budget Tracker lalu nyalakan izin '
              'akses notifikasi.',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActions(
        children: [
          FilledButton(
            onPressed: _openSystemSettings,
            child: const Text('Buka pengaturan izin'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Nanti saja'),
          ),
        ],
      ),
    );
  }
}
