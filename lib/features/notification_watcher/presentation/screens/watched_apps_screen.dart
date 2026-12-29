import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/widgets.dart';
import '../../constants/watched_apps.dart';
import '../../providers/notification_watcher_provider.dart';

/// Chooses which bank and e-wallet notifications are read. Nothing changes
/// until the choice is saved.
class WatchedAppsScreen extends ConsumerStatefulWidget {
  const WatchedAppsScreen({super.key});

  @override
  ConsumerState<WatchedAppsScreen> createState() => _WatchedAppsScreenState();
}

class _WatchedAppsScreenState extends ConsumerState<WatchedAppsScreen> {
  late Set<String> _selected = {...ref.read(enabledWatchedAppIdsProvider)};

  void _save() {
    ref.read(enabledWatchedAppIdsProvider.notifier).setAll(_selected);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Pilihan aplikasi disimpan')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    List<Widget> group(String title, InstitutionType type) => [
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GroupLabel(title),
          ),
          for (final app in WatchedApps.allApps.where((a) => a.type == type))
            SwitchListTile(
              value: _selected.contains(app.id),
              onChanged: (value) => setState(
                () => value ? _selected.add(app.id) : _selected.remove(app.id),
              ),
              title: Text(app.name, style: theme.textTheme.titleSmall),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            ),
        ];

    return Scaffold(
      appBar: AppBar(title: const Text('Aplikasi yang dibaca')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Hanya notifikasi dari aplikasi yang Anda nyalakan yang dibaca.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Wrap(
              children: [
                TextButton(
                  onPressed: () => setState(
                    () => _selected = {
                      for (final app in WatchedApps.allApps) app.id,
                    },
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: const Text('Nyalakan semua'),
                ),
                TextButton(
                  onPressed: () => setState(() => _selected = {}),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: const Text('Matikan semua'),
                ),
              ],
            ),
          ),
          ...group('Bank', InstitutionType.bank),
          ...group('E-wallet', InstitutionType.eWallet),
        ],
      ),
      bottomNavigationBar: BottomActions(
        children: [
          FilledButton(onPressed: _save, child: const Text('Simpan pilihan')),
        ],
      ),
    );
  }
}
