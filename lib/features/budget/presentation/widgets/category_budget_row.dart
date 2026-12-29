import 'package:flutter/material.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/display_names.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/models/budget_status.dart';
import 'budget_level_color.dart';

/// One category with what is left of its limit and a bar of what is spent.
class CategoryBudgetRow extends StatelessWidget {
  const CategoryBudgetRow({super.key, required this.status, this.onTap});

  final CategoryBudgetStatus status;
  final VoidCallback? onTap;

  String get _note {
    if (!status.hasLimit) return '${status.spent.toIdr()}, tanpa batas';
    if (status.isExceeded) return 'Lewat ${(-status.remaining).toIdr()}';
    if (status.remaining == 0) return 'Habis';
    return switch (status.statusLevel) {
      BudgetStatusLevel.safe => 'Sisa ${status.remaining.toIdr()}',
      _ => 'Hampir habis, sisa ${status.remaining.toIdr()}',
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = budgetLevelColor(context, status.statusLevel);
    final isSafe = status.statusLevel == BudgetStatusLevel.safe;

    return Semantics(
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              Row(
                children: [
                  CategoryIcon(status.category),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      status.category.displayName,
                      style: theme.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _note,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color:
                          isSafe ? theme.colorScheme.onSurfaceVariant : color,
                    ),
                  ),
                ],
              ),
              if (status.hasLimit) ...[
                const SizedBox(height: 8),
                ThinProgressBar(ratio: status.ratio, color: color),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
