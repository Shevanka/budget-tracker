import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/models/spending_over_time.dart';

/// Answers "which day did I spend most?" with a sentence, a bar per day, and a
/// dashed line at the daily average.
class SpendingBarChart extends StatelessWidget {
  const SpendingBarChart({super.key, required this.report});

  final SpendingOverTimeReport report;

  static const double _height = 164;

  @override
  Widget build(BuildContext context) {
    final peak = report.highestSpendingDay;
    if (peak == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final date = DateFormat('d MMMM').format(peak.date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Hari apa yang paling boros?'),
        Text(
          '$date, ${peak.amount.toIdr()}. Garis putus-putus menandai rata-rata '
          '${report.averageDailyExpense.toIdr()} per hari.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        // The sentence above already says what the chart shows.
        ExcludeSemantics(
          child: SizedBox(
            height: _height,
            child: LayoutBuilder(
              builder: (context, constraints) => BarChart(
                _chartData(theme, constraints.maxWidth),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Label under the bar at [index], or null to leave it blank.
  String? _label(int index) {
    final items = report.items;
    final date = items[index].date;
    if (items.length <= 7) return items[index].dayOfWeek;
    if (items.length > 62) {
      return date.day == 1 ? DateFormat('MMM').format(date) : null;
    }
    final isLast = index == items.length - 1;
    // Leaves room for the label of the last day.
    final isInterval = index % 7 == 0 && items.length - 1 - index >= 4;
    return isLast || isInterval ? '${date.day}' : null;
  }

  BarChartData _chartData(ThemeData theme, double width) {
    final colors = theme.colorScheme;
    final maxY = report.maxDailyExpense * 1.05;
    final barWidth = (width / report.items.length * 0.6).clamp(0.5, 20.0);
    final labelStyle = theme.textTheme.bodySmall
        ?.copyWith(color: colors.onSurfaceVariant, fontSize: 12);

    return BarChartData(
      alignment: BarChartAlignment.spaceBetween,
      maxY: maxY,
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      extraLinesData: ExtraLinesData(
        horizontalLines: [
          HorizontalLine(
            y: report.averageDailyExpense.toDouble(),
            color: colors.onSurface,
            strokeWidth: 1,
            dashArray: [3, 4],
          ),
        ],
      ),
      barTouchData: BarTouchData(
        touchTooltipData: BarTouchTooltipData(
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          getTooltipColor: (_) => colors.inverseSurface,
          tooltipBorderRadius: BorderRadius.circular(10),
          getTooltipItem: (group, _, _, _) {
            final item = report.items[group.x];
            return BarTooltipItem(
              '${item.formattedDate}\n${item.amount.toIdr()}',
              theme.textTheme.labelMedium!
                  .copyWith(color: colors.onInverseSurface),
            );
          },
        ),
      ),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(),
        rightTitles: const AxisTitles(),
        leftTitles: const AxisTitles(),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            getTitlesWidget: (value, meta) {
              final label = _label(value.toInt());
              if (label == null) return const SizedBox.shrink();
              return SideTitleWidget(
                meta: meta,
                fitInside: SideTitleFitInsideData.fromTitleMeta(
                  meta,
                  distanceFromEdge: 0,
                ),
                child: Text(label, style: labelStyle),
              );
            },
          ),
        ),
      ),
      barGroups: [
        for (final (index, item) in report.items.indexed)
          BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                // Days without spending keep a thin mark on the baseline.
                toY: item.amount > 0 ? item.amount.toDouble() : maxY * 0.015,
                color: item.amount > 0 ? colors.primary : colors.outlineVariant,
                width: barWidth,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(2)),
              ),
            ],
          ),
      ],
    );
  }
}
