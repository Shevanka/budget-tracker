import 'package:flutter/material.dart';

import '../../../../core/theme/category_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/display_names.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/models/category_spending.dart';

/// Answers "what did I spend most on?" with one stacked bar and a row per
/// category. Tapping a category highlights its part of the bar.
class CategoryComposition extends StatefulWidget {
  const CategoryComposition({super.key, required this.report});

  final CategorySpendingReport report;

  @override
  State<CategoryComposition> createState() => _CategoryCompositionState();
}

class _CategoryCompositionState extends State<CategoryComposition> {
  String? _selectedId;

  void _toggle(String id) =>
      setState(() => _selectedId = _selectedId == id ? null : id);

  @override
  Widget build(BuildContext context) {
    final items = widget.report.items;
    final hasSelection = items.any((i) => i.category.id == _selectedId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Paling banyak untuk apa?'),
        ExcludeSemantics(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 28,
              child: Row(
                spacing: 3,
                children: [
                  for (final item in items)
                    Expanded(
                      flex: item.amount,
                      child: GestureDetector(
                        onTap: () => _toggle(item.category.id),
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity:
                              hasSelection && item.category.id != _selectedId
                                  ? 0.25
                                  : 1,
                          child: ColoredBox(
                            color: readableCategoryColor(
                              Color(item.category.color),
                            ),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final item in items)
          _CategoryRow(
            item: item,
            selected: item.category.id == _selectedId,
            onTap: () => _toggle(item.category.id),
          ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final CategorySpending item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final rounded = item.percentage.round();
    final share = rounded == 0 ? '<1%' : '$rounded%';
    final count = '${item.transactionCount} transaksi';

    return Semantics(
      button: true,
      selected: selected,
      label: '${item.category.displayName}, ${item.amount.toIdr()}, '
          '${rounded == 0 ? 'kurang dari 1' : rounded} persen, $count',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Row(
            children: [
              CategoryIcon(item.category),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.category.displayName,
                      style: theme.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (selected)
                      Text(
                        count,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: muted),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                share,
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              ),
              const SizedBox(width: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 96),
                child: Text(
                  item.amount.toIdr(),
                  textAlign: TextAlign.end,
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
