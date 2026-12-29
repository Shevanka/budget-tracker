import 'package:flutter/material.dart';

import '../../../../core/theme/app_custom_colors.dart';
import '../../domain/models/budget_status.dart';

/// Colour of bars and warnings for a budget [level].
Color budgetLevelColor(BuildContext context, BudgetStatusLevel level) {
  final colors = context.customColors;
  return switch (level) {
    BudgetStatusLevel.safe => colors.budgetSafe,
    BudgetStatusLevel.warning => colors.budgetWarning,
    BudgetStatusLevel.danger => colors.budgetDanger,
  };
}
