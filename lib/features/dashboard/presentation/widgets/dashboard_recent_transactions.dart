import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/year_month_utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../routing/app_routes.dart';
import '../../../transactions/presentation/widgets/transaction_list_tile.dart';
import '../../providers/dashboard_provider.dart';

/// A section widget on the dashboard displaying the up to 5 most recent
/// transactions for the active month, with quick navigation to all transactions.
class DashboardRecentTransactions extends ConsumerWidget {
  final String selectedYearMonth;

  const DashboardRecentTransactions({
    super.key,
    required this.selectedYearMonth,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final recentAsync =
        ref.watch(recentTransactionsForMonthProvider(selectedYearMonth));
    final displayMonth = YearMonthUtils.formatDisplay(selectedYearMonth);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section Header Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 20,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Transaksi Terbaru',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => context.go(AppRoute.transactions.path),
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Lihat Semua'),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward_rounded, size: 16),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        recentAsync.when(
          loading: () => const AppLoadingState(
            height: 120,
            message: 'Memuat transaksi terbaru...',
          ),
          error: (error, _) => AppErrorState(
            isCard: true,
            title: 'Gagal memuat transaksi terbaru',
            message: error.toString(),
            onRetry: () => ref.invalidate(
              recentTransactionsForMonthProvider(selectedYearMonth),
            ),
          ),
          data: (transactions) {
            if (transactions.isEmpty) {
              return Card(
                elevation: 0,
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 40,
                        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Belum ada transaksi di $displayMonth',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Catat pengeluaran dan pemasukan untuk melihatnya di sini.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        onPressed: () =>
                            context.push(AppRoute.addTransaction.path),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Tambah Transaksi'),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Card(
              elevation: 0,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: Column(
                children: [
                  ...transactions.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;
                    final isLast = index == transactions.length - 1;

                    return Column(
                      children: [
                        TransactionListTile(item: item),
                        if (!isLast)
                          Divider(
                            height: 1,
                            thickness: 1,
                            indent: 64,
                            endIndent: 16,
                            color: colorScheme.outlineVariant
                                .withValues(alpha: 0.4),
                          ),
                      ],
                    );
                  }),
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: colorScheme.outlineVariant.withValues(alpha: 0.4),
                  ),
                  InkWell(
                    onTap: () => context.go(AppRoute.transactions.path),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Lihat Semua Transaksi',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
