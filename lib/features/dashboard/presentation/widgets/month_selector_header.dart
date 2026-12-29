import 'package:flutter/material.dart';

import '../../../../core/utils/year_month_utils.dart';
import 'month_picker_dialog.dart';

/// Month title that opens a month picker, with previous and next buttons and a
/// way back to the current month.
class MonthSelectorHeader extends StatelessWidget {
  final String selectedYearMonth;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback? onResetCurrent;
  final ValueChanged<String>? onMonthSelected;

  const MonthSelectorHeader({
    super.key,
    required this.selectedYearMonth,
    required this.onPrevious,
    required this.onNext,
    this.onResetCurrent,
    this.onMonthSelected,
  });

  Future<void> _pickMonth(BuildContext context) async {
    final picked = await showMonthPickerDialog(
      context: context,
      initialYearMonth: selectedYearMonth,
    );
    if (picked != null && picked != selectedYearMonth) {
      onMonthSelected!(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PeriodSelector(
      label: YearMonthUtils.formatDisplay(selectedYearMonth),
      semanticsHint: 'Ketuk untuk memilih bulan',
      onTapLabel: onMonthSelected == null ? null : () => _pickMonth(context),
      onPrevious: onPrevious,
      onNext: onNext,
      previousTooltip: 'Bulan sebelumnya',
      nextTooltip: 'Bulan berikutnya',
      resetLabel: 'Kembali ke bulan ini',
      onReset: selectedYearMonth == YearMonthUtils.currentYearMonth()
          ? null
          : onResetCurrent,
    );
  }
}

/// Title of a period with previous and next buttons at the right. A link back
/// to the current period appears below when [onReset] is set.
class PeriodSelector extends StatelessWidget {
  const PeriodSelector({
    super.key,
    required this.label,
    required this.onPrevious,
    required this.onNext,
    required this.previousTooltip,
    required this.nextTooltip,
    required this.resetLabel,
    this.onReset,
    this.onTapLabel,
    this.semanticsHint,
  });

  final String label;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final String previousTooltip;
  final String nextTooltip;
  final String resetLabel;
  final VoidCallback? onReset;
  final VoidCallback? onTapLabel;
  final String? semanticsHint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Semantics(
                  button: onTapLabel != null,
                  hint: onTapLabel != null ? semanticsHint : null,
                  child: InkWell(
                    onTap: onTapLabel,
                    borderRadius: BorderRadius.circular(8),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                label,
                                style: theme.textTheme.titleLarge,
                              ),
                            ),
                          ),
                          if (onTapLabel != null) ...[
                            const SizedBox(width: 4),
                            const Icon(Icons.keyboard_arrow_down, size: 24),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: onPrevious,
              icon: const Icon(Icons.chevron_left),
              tooltip: previousTooltip,
            ),
            IconButton(
              onPressed: onNext,
              icon: const Icon(Icons.chevron_right),
              tooltip: nextTooltip,
            ),
          ],
        ),
        if (onReset != null)
          TextButton(
            onPressed: onReset,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              textStyle: theme.textTheme.labelMedium,
            ),
            child: Text(resetLabel),
          ),
      ],
    );
  }
}
