import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/year_month_utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../routing/app_routes.dart';
import '../../../notification_watcher/providers/notification_watcher_provider.dart';

/// Shown when [yearMonth] has no transactions.
class TransactionsEmptyState extends ConsumerWidget {
  const TransactionsEmptyState({super.key, required this.yearMonth});

  final String yearMonth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (year, _) = YearMonthUtils.parse(yearMonth);
    final month = YearMonthUtils.formatDisplay(
      yearMonth,
      pattern: year == DateTime.now().year ? 'MMMM' : 'MMMM yyyy',
    );
    // Only offered while access is known to be missing.
    final canTurnOnWatcher =
        ref.watch(notificationAccessPermissionProvider).valueOrNull == false;

    return AppEmptyState(
      icon: Icons.receipt_long_outlined,
      title: 'Belum ada transaksi di $month',
      message: canTurnOnWatcher
          ? 'Catat sendiri, atau biarkan aplikasi membacanya dari notifikasi '
              'bank dan e-wallet.'
          : 'Transaksi yang Anda catat akan muncul di sini.',
      actionLabel: 'Catat transaksi',
      onAction: () => context.push(AppRoute.addTransaction.path),
      secondaryActionLabel: canTurnOnWatcher ? 'Nyalakan catat otomatis' : null,
      onSecondaryAction: () => context.push(AppRoute.notificationAccess.path),
    );
  }
}
