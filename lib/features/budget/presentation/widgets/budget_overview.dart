import 'package:flutter/material.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/year_month_utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/models/budget_pace.dart';
import '../../domain/models/budget_status.dart';
import 'budget_level_color.dart';

/// What is left of the monthly budget, how much of it is safe to spend per
/// day, and whether spending is ahead of the month.
class BudgetOverview extends StatelessWidget {
  const BudgetOverview({super.key, required this.status, this.now});

  final MonthlyBudgetStatus status;

  /// Overrides the current time in tests.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pace = BudgetPace.calculate(
      yearMonth: status.yearMonth,
      limit: status.totalLimit,
      spent: status.totalSpent,
      now: now,
    );
    final levelColor = budgetLevelColor(context, status.statusLevel);
    final perDay = pace.perDay;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BigAmount(
          label: status.isExceeded ? 'Lewat budget' : 'Sisa budget',
          amount: status.totalRemaining.abs(),
          color: status.isExceeded ? levelColor : null,
        ),
        if (perDay != null)
          Text(
            perDay > 0
                ? '${perDay.toIdr()} per hari sampai ${pace.daysInMonth} '
                    '${YearMonthUtils.formatDisplay(status.yearMonth, pattern: 'MMMM')}'
                : 'Budget bulan ini sudah habis',
            style: theme.textTheme.bodyMedium,
          ),
        const SizedBox(height: 20),
        _PaceBar(pace: pace, color: levelColor),
        const SizedBox(height: 8),
        Text(
          pace.sentence,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Bar of spent budget with a line at today's place in the month. Hidden from
/// screen readers because [BudgetPace.sentence] says the same.
class _PaceBar extends StatelessWidget {
  const _PaceBar({required this.pace, required this.color});

  final BudgetPace pace;
  final Color color;

  static const double _labelWidth = 28;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = pace.today;
    final days = [
      for (final day in [1, 8, 15, 22, pace.daysInMonth])
        if (today == null || (day - today).abs() >= 3) day,
      ?today,
    ];

    return ExcludeSemantics(
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            double position(int day) => width * day / pace.daysInMonth;

            return SizedBox(
              height: 52,
              child: Stack(
                children: [
                  Positioned(
                    top: 8,
                    left: 0,
                    right: 0,
                    child: ThinProgressBar(
                      ratio: pace.limit > 0 ? pace.spent / pace.limit : 0,
                      color: color,
                      height: 14,
                    ),
                  ),
                  if (today != null)
                    Positioned(
                      top: 0,
                      left: (position(today) - 1.5).clamp(0, width - 3),
                      child: Container(
                        width: 3,
                        height: 30,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  for (final day in days)
                    Positioned(
                      bottom: 0,
                      left: (position(day) - _labelWidth / 2)
                          .clamp(0, width - _labelWidth),
                      width: _labelWidth,
                      child: Text(
                        '$day',
                        textAlign: day == 1
                            ? TextAlign.start
                            : day == pace.daysInMonth
                                ? TextAlign.end
                                : TextAlign.center,
                        style: day == today
                            ? theme.textTheme.labelMedium
                            : theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
