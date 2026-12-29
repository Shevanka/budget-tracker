import 'package:flutter/material.dart';

import '../../../../core/theme/app_custom_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/models/financial_summary.dart';

/// Money in, money out, and the difference for one month.
class MonthSummaryRows extends StatelessWidget {
  const MonthSummaryRows({super.key, required this.summary});

  final MonthlyFinancialSummary summary;

  static String _signed(int amount) =>
      amount > 0 ? '+${amount.toIdr()}' : amount.toIdr();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget row(String label, String amount, {Color? color}) => MergeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    amount,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.titleSmall?.copyWith(color: color),
                  ),
                ),
              ],
            ),
          ),
        );

    return Column(
      children: [
        row(
          'Masuk',
          _signed(summary.totalIncome),
          color: context.customColors.income,
        ),
        row('Keluar', _signed(-summary.totalExpense)),
        row('Selisih', _signed(summary.netBalance)),
      ],
    );
  }
}
