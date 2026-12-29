import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/year_month_utils.dart';

/// Dialog for jumping to a month and year.
class MonthPickerDialog extends StatefulWidget {
  final String initialYearMonth;
  final int minYear;
  final int maxYear;

  const MonthPickerDialog({
    super.key,
    required this.initialYearMonth,
    this.minYear = 2020,
    this.maxYear = 2035,
  });

  @override
  State<MonthPickerDialog> createState() => _MonthPickerDialogState();
}

class _MonthPickerDialogState extends State<MonthPickerDialog> {
  late int _year;

  @override
  void initState() {
    super.initState();
    _year = YearMonthUtils.parse(widget.initialYearMonth).$1;
  }

  void _select(String yearMonth) => Navigator.of(context).pop(yearMonth);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final currentMonth = YearMonthUtils.currentYearMonth();

    Widget monthButton(int month) {
      final yearMonth = YearMonthUtils.toYearMonth(DateTime(_year, month));
      final isSelected = yearMonth == widget.initialYearMonth;
      final isCurrent = yearMonth == currentMonth;

      return MergeSemantics(
        child: Semantics(
          selected: isSelected,
          child: TextButton(
            onPressed: () => _select(yearMonth),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              backgroundColor: isSelected
                  ? colors.primaryContainer
                  : Colors.transparent,
              foregroundColor: isSelected || isCurrent
                  ? colors.primary
                  : colors.onSurface,
              side: isCurrent ? BorderSide(color: colors.primary) : null,
            ),
            child: Text(DateFormat('MMM').format(DateTime(_year, month))),
          ),
        ),
      );
    }

    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('$_year', style: theme.textTheme.titleLarge),
                  ),
                  IconButton(
                    onPressed: _year > widget.minYear
                        ? () => setState(() => _year--)
                        : null,
                    icon: const Icon(Icons.chevron_left),
                    tooltip: 'Tahun sebelumnya',
                  ),
                  IconButton(
                    onPressed: _year < widget.maxYear
                        ? () => setState(() => _year++)
                        : null,
                    icon: const Icon(Icons.chevron_right),
                    tooltip: 'Tahun berikutnya',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (var row = 0; row < 4; row++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    spacing: 8,
                    children: [
                      for (var column = 1; column <= 3; column++)
                        Expanded(child: monthButton(row * 3 + column)),
                    ],
                  ),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => _select(currentMonth),
                    child: const Text('Bulan ini'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Batal'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows a [MonthPickerDialog] and returns the chosen 'YYYY-MM', if any.
Future<String?> showMonthPickerDialog({
  required BuildContext context,
  required String initialYearMonth,
  int minYear = 2020,
  int maxYear = 2035,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => MonthPickerDialog(
      initialYearMonth: initialYearMonth,
      minYear: minYear,
      maxYear: maxYear,
    ),
  );
}
