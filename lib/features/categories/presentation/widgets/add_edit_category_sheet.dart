import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/default_categories.dart';
import '../../../../core/utils/display_names.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../database/app_database.dart';
import '../../../../database/converters/transaction_type.dart';
import '../../providers/categories_provider.dart';
import 'category_color_picker.dart';
import 'category_icon_picker.dart';

/// Opens [sheet] and returns the category it created, if any.
Future<Category?> showCategorySheet(
  BuildContext context,
  AddEditCategorySheet sheet,
) =>
    showModalBottomSheet<Category>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => sheet,
    );

/// Bottom sheet for creating or editing a category. Pops with the new category
/// after creating one.
class AddEditCategorySheet extends ConsumerStatefulWidget {
  const AddEditCategorySheet({
    super.key,
    this.category,
    this.initialType = TransactionType.expense,
    this.onDelete,
  });

  /// The existing category to edit, or `null` if creating a new category.
  final Category? category;

  /// Default type when creating a new category.
  final TransactionType initialType;

  /// Called after the sheet closes when the user chooses to delete.
  final VoidCallback? onDelete;

  static const List<int> availableColors = CategoryColorPicker.defaultColors;

  static final List<IconData> availableIcons =
      CategoryIconPicker.allIcons.map((item) => item.icon).toList();

  @override
  ConsumerState<AddEditCategorySheet> createState() =>
      _AddEditCategorySheetState();
}

class _AddEditCategorySheetState extends ConsumerState<AddEditCategorySheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  late TransactionType _selectedType;
  late int _selectedColor;
  late IconData _selectedIcon;
  bool _isSaving = false;

  bool get _isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();
    final category = widget.category;
    _nameController = TextEditingController(text: category?.displayName ?? '');
    _selectedType = category?.type ?? widget.initialType;
    _selectedColor =
        category?.color ?? AddEditCategorySheet.availableColors.first;
    _selectedIcon = category != null
        ? DefaultCategories.getIconData(category.icon)
        : (_selectedType == TransactionType.income
            ? Icons.payments
            : Icons.restaurant);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final name = storedCategoryName(widget.category, _nameController.text);
      final icon = _selectedIcon.codePoint.toString();
      final controller = ref.read(categoryControllerProvider.notifier);

      Category? created;
      if (_isEditing) {
        await controller.updateCategory(
          id: widget.category!.id,
          name: name,
          icon: icon,
          color: _selectedColor,
          type: _selectedType,
        );
      } else {
        created = await controller.createCategory(
          name: name,
          icon: icon,
          color: _selectedColor,
          type: _selectedType,
        );
      }
      if (mounted) Navigator.of(context).pop(created);
    } catch (e) {
      debugPrint('Failed to save category: $e');
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kategori gagal disimpan. Coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final onDelete = widget.onDelete;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SheetHeader(title: _isEditing ? 'Ubah kategori' : 'Kategori baru'),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TransactionTypeChips(
                    selected: _selectedType,
                    onSelected: (type) => setState(() => _selectedType = type),
                  ),
                  const SizedBox(height: 12),
                  LabeledTextField(
                    controller: _nameController,
                    label: 'Nama kategori',
                    hint: 'Misalnya Bensin',
                    validator: (value) {
                      final name = value?.trim() ?? '';
                      if (name.isEmpty) return 'Isi nama kategori';
                      if (name.length > 40) return 'Maksimal 40 huruf';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  CategoryColorPicker(
                    selectedColor: _selectedColor,
                    onColorSelected: (color) =>
                        setState(() => _selectedColor = color),
                  ),
                  const SizedBox(height: 20),
                  CategoryIconPicker(
                    selectedIcon: _selectedIcon,
                    selectedColor: _selectedColor,
                    categoryType: _selectedType,
                    onIconSelected: (icon) =>
                        setState(() => _selectedIcon = icon),
                  ),
                ],
              ),
            ),
          ),
        ),
        BottomActions(
          children: [
            BusyFilledButton(
              label: _isEditing ? 'Simpan perubahan' : 'Simpan kategori',
              isBusy: _isSaving,
              onPressed: _save,
            ),
            if (_isEditing && onDelete != null)
              TextButton(
                onPressed: _isSaving
                    ? null
                    : () {
                        Navigator.of(context).pop();
                        onDelete();
                      },
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                child: const Text('Hapus kategori'),
              ),
          ],
        ),
      ],
    );
  }
}
