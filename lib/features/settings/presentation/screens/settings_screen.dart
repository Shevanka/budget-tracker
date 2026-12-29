import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/year_month_utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../database/converters/transaction_type.dart';
import '../../../../routing/app_routes.dart';
import '../../../alerts/providers/alerts_provider.dart';
import '../../../budget/providers/budget_provider.dart';
import '../../../categories/providers/categories_provider.dart';
import '../../../notification_watcher/constants/watched_apps.dart';
import '../../../notification_watcher/providers/draft_transaction_provider.dart';
import '../../../notification_watcher/providers/notification_watcher_provider.dart';
import '../../../smart_recording/providers/smart_reminder_provider.dart';

/// Links to budget and category management, and controls for automatic
/// recording and reminders.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen>
    with WidgetsBindingObserver {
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
    // Permissions may have been changed in the system settings.
    if (state == AppLifecycleState.resumed) {
      ref.read(notificationPermissionProvider.notifier).refresh();
      ref.read(notificationAccessPermissionProvider.notifier).refresh();
    }
  }

  void _showMessage(String message) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));

  void _toggleWatcher(bool enable, {required bool hasAccess}) {
    if (enable && !hasAccess) {
      context.push(AppRoute.notificationAccess.path);
    } else {
      ref.read(notificationWatcherEnabledProvider.notifier).state = enable;
    }
  }

  Future<void> _toggleBudgetAlerts(bool enable) async {
    if (!enable) {
      _showMessage('Matikan izin notifikasi aplikasi ini di pengaturan ponsel.');
      return;
    }
    final granted = await ref
        .read(notificationPermissionProvider.notifier)
        .requestPermission();
    if (!granted && mounted) {
      _showMessage(
        'Izin notifikasi belum diberikan. Nyalakan di pengaturan ponsel.',
      );
    }
  }

  Future<void> _sendSampleAlert() async {
    await ref.read(notificationServiceProvider).showBudgetWarning(
          id: 999999,
          title: 'Contoh peringatan budget',
          body: 'Pengeluaran untuk Makanan telah mencapai 85% (Rp 850.000 dari '
              'Rp 1.000.000).',
        );
    if (mounted) _showMessage('Contoh peringatan dikirim');
  }

  Future<void> _sendSampleReminder() async {
    final status = await ref
        .read(smartReminderServiceProvider)
        .evaluateAndRemind(force: true);
    if (mounted) _showMessage(status.message);
  }

  String get _budgetSummary {
    final month = YearMonthUtils.currentYearMonth();
    final name = YearMonthUtils.formatDisplay(month, pattern: 'MMMM');
    final status = ref.watch(monthlyBudgetStatusProvider(month)).valueOrNull;
    if (status == null) return 'Total dan batas per kategori';
    return status.hasBudget
        ? '${status.totalLimit.toIdr()} untuk $name'
        : 'Belum diatur untuk $name';
  }

  String get _categorySummary {
    final expense = ref
        .watch(activeCategoriesByTypeProvider(TransactionType.expense))
        .valueOrNull;
    final income = ref
        .watch(activeCategoriesByTypeProvider(TransactionType.income))
        .valueOrNull;
    if (expense == null || income == null) return 'Pengeluaran dan pemasukan';
    return '${expense.length} pengeluaran, ${income.length} pemasukan';
  }

  String get _draftSummary {
    final drafts = ref.watch(pendingDraftTransactionsProvider).valueOrNull;
    return drafts == null || drafts.isEmpty
        ? 'Tidak ada yang menunggu'
        : '${drafts.length} menunggu ditinjau';
  }

  String get _watchedAppsSummary {
    final enabled = ref.watch(enabledWatchedAppIdsProvider).length;
    final total = WatchedApps.allApps.length;
    if (enabled == 0) return 'Belum ada yang dipilih';
    return enabled == total
        ? '$total bank dan e-wallet'
        : '$enabled dari $total bank dan e-wallet';
  }

  @override
  Widget build(BuildContext context) {
    final alertsAllowed =
        ref.watch(notificationPermissionProvider).valueOrNull ?? false;
    final hasAccess =
        ref.watch(notificationAccessPermissionProvider).valueOrNull ?? false;
    final watcherOn = hasAccess && ref.watch(notificationWatcherEnabledProvider);
    final reminderOn = ref.watch(smartReminderEnabledProvider);
    final reminderTime = ref.watch(smartReminderTimeProvider);
    final time = '${reminderTime.hour.toString().padLeft(2, '0')}.'
        '${reminderTime.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Semantics(
                header: true,
                child: Text(
                  'Setelan',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            const _Group('Budget dan kategori'),
            _LinkRow(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Budget bulanan',
              subtitle: _budgetSummary,
              onTap: () => context.push(AppRoute.budgetSetup.path),
            ),
            _LinkRow(
              icon: Icons.category_outlined,
              title: 'Kategori',
              subtitle: _categorySummary,
              onTap: () => context.push(AppRoute.categoryManager.path),
            ),
            const _Group('Catat otomatis'),
            SwitchListTile(
              secondary: const Icon(Icons.notifications_outlined),
              title: const Text('Baca notifikasi bank'),
              subtitle: const Text(
                'Dibaca di ponsel ini saja, tidak dikirim ke internet',
              ),
              value: watcherOn,
              onChanged: (value) => _toggleWatcher(value, hasAccess: hasAccess),
            ),
            _LinkRow(
              icon: Icons.lock_outline,
              title: 'Izin akses notifikasi',
              subtitle: hasAccess ? 'Sudah diizinkan' : 'Belum diizinkan',
              onTap: () => context.push(AppRoute.notificationAccess.path),
            ),
            _LinkRow(
              icon: Icons.checklist,
              title: 'Aplikasi yang dibaca',
              subtitle: _watchedAppsSummary,
              onTap: () => context.push(AppRoute.watchedApps.path),
            ),
            _LinkRow(
              icon: Icons.receipt_long_outlined,
              title: 'Tinjau transaksi',
              subtitle: _draftSummary,
              onTap: () => context.push(AppRoute.smartRecordingReview.path),
            ),
            const _Group('Pengingat'),
            SwitchListTile(
              secondary: const Icon(Icons.error_outline),
              title: const Text('Peringatan budget'),
              subtitle: const Text('Saat terpakai 80% dan 100%'),
              value: alertsAllowed,
              onChanged: _toggleBudgetAlerts,
            ),
            SwitchListTile(
              secondary: const Icon(Icons.schedule),
              title: const Text('Pengingat harian'),
              subtitle: Text('Pukul $time, jika belum ada pengeluaran tercatat'),
              value: reminderOn,
              // The root app widget listens to this setting and reschedules.
              onChanged: (value) =>
                  ref.read(smartReminderEnabledProvider.notifier).state = value,
            ),
            const _Group('Coba notifikasi'),
            _LinkRow(
              icon: Icons.notification_add_outlined,
              title: 'Kirim contoh peringatan budget',
              subtitle: alertsAllowed
                  ? 'Muncul di laci notifikasi'
                  : 'Nyalakan Peringatan budget dulu',
              onTap: alertsAllowed ? _sendSampleAlert : null,
            ),
            _LinkRow(
              icon: Icons.notification_add_outlined,
              title: 'Kirim contoh pengingat harian',
              subtitle: alertsAllowed
                  ? 'Muncul di laci notifikasi'
                  : 'Nyalakan Peringatan budget dulu',
              onTap: alertsAllowed ? _sendSampleReminder : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 4),
        child: GroupLabel(title),
      );
}

/// Row that opens something. Disabled when [onTap] is null.
class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        enabled: onTap != null,
        onTap: onTap,
      );
}
