import 'package:flutter/material.dart';

import '../../database/converters/transaction_type.dart';
import '../utils/display_names.dart';

/// Row of chips where one value is selected. Wraps onto new lines, or scrolls
/// sideways when [scrollable] is true.
class AppChoiceChips<T> extends StatelessWidget {
  const AppChoiceChips({
    super.key,
    required this.values,
    required this.labelOf,
    required this.selected,
    required this.onSelected,
    this.scrollable = false,
  });

  final List<T> values;
  final String Function(T value) labelOf;
  final T? selected;
  final ValueChanged<T> onSelected;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final chips = [
      for (final value in values)
        ChoiceChip(
          label: Text(labelOf(value)),
          selected: value == selected,
          onSelected: (_) => onSelected(value),
          showCheckmark: false,
          backgroundColor: colors.surfaceContainerLow,
          selectedColor: colors.primaryContainer,
          labelStyle: theme.textTheme.labelMedium?.copyWith(
            color: value == selected ? colors.primary : colors.onSurface,
          ),
          labelPadding: EdgeInsets.zero,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          side: BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
    ];

    if (scrollable) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(spacing: 8, children: chips),
      );
    }
    return Wrap(spacing: 8, children: chips);
  }
}

/// Switches between expense and income.
class TransactionTypeChips extends StatelessWidget {
  const TransactionTypeChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final TransactionType selected;
  final ValueChanged<TransactionType> onSelected;

  @override
  Widget build(BuildContext context) => AppChoiceChips<TransactionType>(
        values: const [TransactionType.expense, TransactionType.income],
        labelOf: (type) => type.displayName,
        selected: selected,
        onSelected: onSelected,
      );
}
