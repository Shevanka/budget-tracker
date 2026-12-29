import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/year_month_utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../dashboard/presentation/widgets/month_selector_header.dart';
import '../../providers/transactions_provider.dart';
import '../widgets/daily_group_header.dart';
import '../widgets/transaction_list_tile.dart';
import '../widgets/transactions_empty_state.dart';

/// Transactions of one month, grouped by day with the newest first.
class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedTransactionsMonthProvider);
    final monthName = YearMonthUtils.formatDisplay(month, pattern: 'MMMM');

    void select(String yearMonth) =>
        ref.read(selectedTransactionsMonthProvider.notifier).state = yearMonth;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Transaksi',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(height: 12),
                  MonthSelectorHeader(
                    selectedYearMonth: month,
                    onPrevious: () =>
                        select(YearMonthUtils.previousYearMonth(month)),
                    onNext: () => select(YearMonthUtils.nextYearMonth(month)),
                    onResetCurrent: () =>
                        select(YearMonthUtils.currentYearMonth()),
                    onMonthSelected: select,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ref.watch(groupedTransactionsForMonthProvider(month)).when(
                    loading: () => SingleChildScrollView(
                      child: AppLoadingState(
                        message: 'Memuat transaksi $monthName',
                        rows: 5,
                      ),
                    ),
                    error: (_, _) => SingleChildScrollView(
                      child: AppErrorState(
                        title: 'Transaksi gagal dimuat',
                        onRetry: () =>
                            ref.invalidate(transactionsStreamProvider),
                      ),
                    ),
                    data: (groups) {
                      if (groups.isEmpty) {
                        return SingleChildScrollView(
                          child: TransactionsEmptyState(yearMonth: month),
                        );
                      }
                      return ListView.builder(
                        key: PageStorageKey(month),
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        itemCount: groups.length,
                        itemBuilder: (context, index) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            DailyGroupHeader(group: groups[index]),
                            for (final item in groups[index].items)
                              TransactionListTile(item: item),
                          ],
                        ),
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
