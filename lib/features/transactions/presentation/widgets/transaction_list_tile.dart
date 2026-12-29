import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_custom_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_labels.dart';
import '../../../../core/utils/display_names.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../database/converters/transaction_type.dart';
import '../../../../database/daos/transaction_dao.dart';
import '../../../../routing/app_routes.dart';

/// One transaction. Opens the edit form when tapped.
class TransactionListTile extends StatelessWidget {
  const TransactionListTile({
    super.key,
    required this.item,
    this.onTap,
    this.showTime = true,
  });

  final TransactionWithCategory item;
  final VoidCallback? onTap;
  final bool showTime;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final transaction = item.transaction;
    final category = item.category;
    final isExpense = transaction.type == TransactionType.expense;

    final note = transaction.note?.trim() ?? '';
    final categoryName = category?.displayName ?? 'Tanpa kategori';
    final title = note.isNotEmpty ? note : categoryName;
    final details = [
      if (note.isNotEmpty) categoryName,
      sourceDisplayName(transaction.source),
      if (showTime) DateLabels.time(transaction.date.toLocal()),
    ].join(', ');
    final amount = transaction.amount.toIdr();

    void open() => context.push(
          AppRoute.editTransaction.path.replaceAll(':id', transaction.id),
        );

    return Semantics(
      button: true,
      label: '$title, $details, '
          '${isExpense ? 'pengeluaran' : 'pemasukan'} $amount',
      excludeSemantics: true,
      onTap: onTap ?? open,
      child: InkWell(
        onTap: onTap ?? open,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              CategoryIconTile(category),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      details,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                isExpense ? '-$amount' : '+$amount',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: isExpense
                      ? context.customColors.expense
                      : context.customColors.income,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
