import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/year_month_utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../routing/app_routes.dart';
import '../../../transactions/presentation/widgets/transaction_list_tile.dart';
import '../../../transactions/providers/transactions_provider.dart';
import '../../providers/dashboard_provider.dart';

/// Up to five latest transactions of the month, with a link to all of them.
class DashboardRecentTransactions extends ConsumerWidget {
  final String selectedYearMonth;

  const DashboardRecentTransactions({
    super.key,
    required this.selectedYearMonth,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final month = YearMonthUtils.formatDisplay(selectedYearMonth);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Transaksi terakhir',
          actionLabel: 'Lihat semua',
          onAction: () {
            ref.read(selectedTransactionsMonthProvider.notifier).state =
                selectedYearMonth;
            context.go(AppRoute.transactions.path);
          },
        ),
        ref.watch(recentTransactionsForMonthProvider(selectedYearMonth)).when(
              loading: () => const AppLoadingState(
                message: 'Memuat transaksi terakhir',
                padding: EdgeInsets.symmetric(vertical: 8),
              ),
              error: (_, _) => AppErrorState(
                title: 'Transaksi gagal dimuat',
                padding: const EdgeInsets.symmetric(vertical: 8),
                onRetry: () => ref.invalidate(
                  recentTransactionsForMonthProvider(selectedYearMonth),
                ),
              ),
              data: (transactions) => transactions.isEmpty
                  ? Text(
                      'Belum ada transaksi di $month.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  : Column(
                      children: [
                        for (final item in transactions)
                          TransactionListTile(item: item, showTime: false),
                      ],
                    ),
            ),
      ],
    );
  }
}
