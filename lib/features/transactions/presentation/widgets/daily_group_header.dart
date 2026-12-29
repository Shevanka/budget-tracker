import 'package:flutter/material.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../domain/models/daily_transaction_group.dart';

/// Date of a day of transactions, with the day's net amount at the right.
class DailyGroupHeader extends StatelessWidget {
  const DailyGroupHeader({super.key, required this.group});

  final DailyTransactionGroup group;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    final label = group.getDateHeaderLabel();
    final net = group.netAmount;
    final expense = group.totalExpense > 0
        ? ', keluar ${group.totalExpense.toIdr()}'
        : '';
    final income =
        group.totalIncome > 0 ? ', masuk ${group.totalIncome.toIdr()}' : '';

    return Semantics(
      header: true,
      label: '$label$expense$income',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(color: color),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              net > 0 ? '+${net.toIdr()}' : net.toIdr(),
              style: theme.textTheme.bodySmall?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
