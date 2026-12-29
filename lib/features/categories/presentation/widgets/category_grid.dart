import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/display_names.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../database/app_database.dart';
import '../../../../database/converters/transaction_type.dart';
import '../../providers/categories_provider.dart';
import 'add_edit_category_sheet.dart';

/// All active categories of a type as tiles, so one tap selects a category.
class CategoryGrid extends ConsumerWidget {
  const CategoryGrid({
    super.key,
    required this.type,
    required this.selectedCategoryId,
    required this.onSelected,
    this.errorMessage,
    this.canCreate = true,
  });

  final TransactionType type;
  final String? selectedCategoryId;
  final ValueChanged<Category> onSelected;
  final String? errorMessage;

  /// Whether the last tile creates a new category.
  final bool canCreate;

  Future<void> _create(BuildContext context) async {
    final created = await showCategorySheet(
      context,
      AddEditCategorySheet(initialType: type),
    );
    if (created != null && created.type == type) onSelected(created);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final categories = ref.watch(activeCategoriesByTypeProvider(type));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        categories.when(
          skipLoadingOnReload: true,
          loading: () => Text(
            'Memuat kategori',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          error: (_, _) => AppErrorState(
            title: 'Kategori gagal dimuat',
            padding: EdgeInsets.zero,
            onRetry: () => ref.invalidate(activeCategoriesByTypeProvider(type)),
          ),
          data: (active) {
            final tiles = <Widget>[
              for (final category in _withSelected(ref, active))
                _GridTile(
                  icon: CategoryIcon(category, size: 24),
                  label: category.displayName,
                  selected: category.id == selectedCategoryId,
                  onTap: () => onSelected(category),
                ),
              if (canCreate)
                _GridTile(
                  icon: const Icon(Icons.add, size: 24),
                  label: 'Baru',
                  semanticsLabel: 'Buat kategori baru',
                  onTap: () => _create(context),
                ),
            ];
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: tiles.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                // Three wider tiles keep long names whole at large text sizes.
                crossAxisCount:
                    MediaQuery.textScalerOf(context).scale(10) > 11.5 ? 3 : 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: 52 + MediaQuery.textScalerOf(context).scale(28),
              ),
              itemBuilder: (_, index) => tiles[index],
            );
          },
        ),
        if (errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Semantics(
              liveRegion: true,
              child: Text(
                errorMessage!,
                style: theme.textTheme.bodySmall?.copyWith(color: colors.error),
              ),
            ),
          ),
      ],
    );
  }

  /// Adds the selected category when it is no longer active, so that editing
  /// an old transaction still shows what it belongs to.
  List<Category> _withSelected(WidgetRef ref, List<Category> active) {
    final id = selectedCategoryId;
    if (id == null || active.any((c) => c.id == id)) return active;
    final selected = ref.watch(categoryByIdProvider(id)).valueOrNull;
    return selected == null || selected.type != type
        ? active
        : [selected, ...active];
  }
}

class _GridTile extends StatelessWidget {
  const _GridTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.semanticsLabel,
    this.selected = false,
  });

  final Widget icon;
  final String label;
  final String? semanticsLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.primaryContainer : colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: selected
              ? BorderSide(color: colors.primary, width: 2)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                icon,
                const SizedBox(height: 6),
                Flexible(
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.3,
                    child: Text(
                      label,
                      semanticsLabel: semanticsLabel,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: selected ? colors.primary : colors.onSurface,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
