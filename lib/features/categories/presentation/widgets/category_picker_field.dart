import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/display_names.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../database/app_database.dart';
import '../../../../database/converters/transaction_type.dart';
import '../../providers/categories_provider.dart';
import 'category_grid.dart';

/// Compact row with the selected category that opens a sheet to change it.
class CategoryPickerField extends ConsumerWidget {
  const CategoryPickerField({
    super.key,
    required this.selectedCategoryId,
    required this.categoryType,
    required this.onCategorySelected,
  });

  final String? selectedCategoryId;
  final TransactionType categoryType;
  final ValueChanged<Category> onCategorySelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final selected = ref
        .watch(activeCategoriesByTypeProvider(categoryType))
        .valueOrNull
        ?.where((c) => c.id == selectedCategoryId)
        .firstOrNull;

    return Semantics(
      button: true,
      hint: 'Ketuk untuk mengganti kategori',
      child: InkWell(
        onTap: () => _openPicker(context),
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected != null) ...[
                CategoryIcon(selected, size: 20),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  selected?.displayName ?? 'Pilih kategori',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: selected == null ? muted : null,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.keyboard_arrow_down, size: 20, color: muted),
            ],
          ),
        ),
      ),
    );
  }

  void _openPicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHeader(title: 'Pilih kategori'),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: CategoryGrid(
                  type: categoryType,
                  selectedCategoryId: selectedCategoryId,
                  canCreate: false,
                  onSelected: (category) {
                    onCategorySelected(category);
                    Navigator.of(sheetContext).pop();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
