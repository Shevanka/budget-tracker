import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/display_names.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../database/app_database.dart';
import '../../../../database/converters/transaction_type.dart';
import '../../providers/categories_provider.dart';
import '../widgets/add_edit_category_sheet.dart';

/// Lists the categories of a type and lets the user add, edit, delete, and
/// restore them.
class CategoryManagerScreen extends ConsumerStatefulWidget {
  const CategoryManagerScreen({super.key});

  @override
  ConsumerState<CategoryManagerScreen> createState() =>
      _CategoryManagerScreenState();
}

class _CategoryManagerScreenState extends ConsumerState<CategoryManagerScreen> {
  TransactionType _selectedType = TransactionType.expense;

  void _add() =>
      showCategorySheet(context, AddEditCategorySheet(initialType: _selectedType));

  void _edit(Category category) => showCategorySheet(
        context,
        AddEditCategorySheet(
          category: category,
          onDelete: category.isActive ? () => _delete(category) : null,
        ),
      );

  Future<void> _delete(Category category) async {
    final controller = ref.read(categoryControllerProvider.notifier);
    final name = category.displayName;
    final count = await controller.getTransactionCount(category.id);
    if (!mounted) return;

    if (count > 0) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('$name masih dipakai'),
          content: Text(
            'Ada $count transaksi di kategori ini. Pindahkan transaksinya ke '
            'kategori lain, lalu hapus lagi.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Tutup'),
            ),
          ],
        ),
      );
      return;
    }

    final confirmed = await showDeleteDialog(
      context,
      title: 'Hapus kategori $name?',
      message: 'Kategori ini tidak bisa dipilih lagi untuk transaksi baru. '
          'Anda bisa memulihkannya dari daftar Tidak dipakai.',
      confirmLabel: 'Hapus kategori',
    );
    if (!confirmed || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await controller.softDeleteCategory(category.id);
      messenger.showSnackBar(
        SnackBar(
          content: Text('Kategori $name dihapus'),
          persist: false,
          action: SnackBarAction(
            label: 'Urungkan',
            onPressed: () => controller.restoreCategory(category.id),
          ),
        ),
      );
    } catch (e) {
      debugPrint('Failed to delete category: $e');
      messenger.showSnackBar(
        const SnackBar(content: Text('Kategori gagal dihapus. Coba lagi.')),
      );
    }
  }

  Future<void> _restore(Category category) async {
    final messenger = ScaffoldMessenger.of(context);
    await ref
        .read(categoryControllerProvider.notifier)
        .restoreCategory(category.id);
    messenger.showSnackBar(
      SnackBar(content: Text('Kategori ${category.displayName} dipulihkan')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filter = (type: _selectedType, includeInactive: true);

    return Scaffold(
      appBar: AppBar(title: const Text('Kategori')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TransactionTypeChips(
              selected: _selectedType,
              onSelected: (type) => setState(() => _selectedType = type),
            ),
          ),
          Expanded(
            child: ref.watch(categoriesByFilterProvider(filter)).when(
                  loading: () => const SingleChildScrollView(
                    child: AppLoadingState(message: 'Memuat kategori'),
                  ),
                  error: (_, _) => SingleChildScrollView(
                    child: AppErrorState(
                      title: 'Kategori gagal dimuat',
                      onRetry: () =>
                          ref.invalidate(categoriesByFilterProvider(filter)),
                    ),
                  ),
                  data: _buildList,
                ),
          ),
        ],
      ),
      bottomNavigationBar: BottomActions(
        children: [
          FilledButton(onPressed: _add, child: const Text('Tambah kategori')),
        ],
      ),
    );
  }

  Widget _buildList(List<Category> categories) {
    final active = categories.where((c) => c.isActive).toList();
    final inactive = categories.where((c) => !c.isActive).toList();
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        if (active.isEmpty)
          AppEmptyState(
            icon: Icons.category_outlined,
            title:
                'Belum ada kategori ${_selectedType.displayName.toLowerCase()}',
            message: 'Tambahkan kategori untuk mengelompokkan transaksi.',
          ),
        for (final category in active)
          ListTile(
            onTap: () => _edit(category),
            leading: CategoryIcon(category, size: 24),
            title: Text(category.displayName),
            subtitle:
                category.isDefault ? const Text('Bawaan aplikasi') : null,
            trailing: const Icon(Icons.chevron_right),
          ),
        if (inactive.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 4),
            child: GroupLabel('Tidak dipakai'),
          ),
          for (final category in inactive)
            ListTile(
              onTap: () => _edit(category),
              leading: CategoryIcon(category, size: 24, enabled: false),
              title: Text(
                category.displayName,
                style: TextStyle(color: muted),
              ),
              subtitle: const Text('Transaksi lama tetap tersimpan'),
              trailing: TextButton(
                onPressed: () => _restore(category),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                child: const Text('Pulihkan'),
              ),
            ),
        ],
      ],
    );
  }
}
