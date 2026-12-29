import 'package:flutter/material.dart';

import '../../../../core/utils/year_month_utils.dart';
import '../../../../core/widgets/widgets.dart';

/// Shown on the home screen while the month has no budget.
class BudgetStart extends StatelessWidget {
  const BudgetStart({
    super.key,
    required this.yearMonth,
    required this.onSetUp,
    required this.onAddTransaction,
    this.previousYearMonth,
    this.onCopyPrevious,
  });

  final String yearMonth;
  final VoidCallback onSetUp;
  final VoidCallback onAddTransaction;

  /// Latest earlier month that has a budget.
  final String? previousYearMonth;
  final VoidCallback? onCopyPrevious;

  @override
  Widget build(BuildContext context) {
    final isCurrent = yearMonth == YearMonthUtils.currentYearMonth();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppEmptyState(
          padding: const EdgeInsets.only(top: 12),
          icon: Icons.account_balance_wallet_outlined,
          title: isCurrent
              ? 'Mulai dari budget bulan ini'
              : 'Belum ada budget di ${YearMonthUtils.formatDisplay(yearMonth)}',
          message: 'Tentukan total budget, lalu Beranda menunjukkan berapa '
              'yang aman dibelanjakan setiap hari.',
          actionLabel: 'Atur budget',
          onAction: onSetUp,
          secondaryActionLabel: onCopyPrevious == null
              ? null
              : 'Salin budget ${YearMonthUtils.formatDisplay(previousYearMonth!)}',
          onSecondaryAction: onCopyPrevious,
        ),
        const SizedBox(height: 8),
        if (onCopyPrevious == null)
          OutlinedButton(
            onPressed: onAddTransaction,
            child: const Text('Catat transaksi dulu'),
          )
        else
          TextButton(
            onPressed: onAddTransaction,
            child: const Text('Catat transaksi dulu'),
          ),
      ],
    );
  }
}
