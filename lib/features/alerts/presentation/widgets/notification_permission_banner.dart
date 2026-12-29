import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/alerts_provider.dart';

/// Asks for the Android 13+ notification permission that budget alerts need.
/// Hidden once granted or put off.
class NotificationPermissionBanner extends ConsumerWidget {
  const NotificationPermissionBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(notificationPermissionDismissedProvider)) {
      return const SizedBox.shrink();
    }
    final isGranted = ref.watch(notificationPermissionProvider).valueOrNull;
    if (isGranted != false) return const SizedBox.shrink();

    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nyalakan peringatan budget',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 2),
          Text(
            'Anda diberi tahu saat pengeluaran mencapai 80% dan 100% dari budget.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Wrap(
            spacing: 16,
            children: [
              TextButton(
                onPressed: () => _request(context, ref),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                child: const Text('Nyalakan'),
              ),
              TextButton(
                onPressed: () => ref
                    .read(notificationPermissionDismissedProvider.notifier)
                    .state = true,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  foregroundColor: theme.colorScheme.onSurfaceVariant,
                ),
                child: const Text('Nanti saja'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _request(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final granted = await ref
        .read(notificationPermissionProvider.notifier)
        .requestPermission();
    if (!granted) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Izin notifikasi belum diberikan. Anda bisa menyalakannya di '
            'pengaturan ponsel.',
          ),
        ),
      );
    }
  }
}
