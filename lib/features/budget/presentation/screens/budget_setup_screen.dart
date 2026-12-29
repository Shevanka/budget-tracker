import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/display_names.dart';
import '../../../../core/utils/year_month_utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../database/app_database.dart';
import '../../../../database/converters/transaction_type.dart';
import '../../../../database/database_provider.dart';
import '../../../categories/providers/categories_provider.dart';
import '../../../dashboard/presentation/widgets/month_selector_header.dart';
import '../../domain/models/budget_status.dart';
import '../../providers/budget_provider.dart';

/// Screen allowing the user to configure total budget and per-category spending limits
/// for any selected month.
class BudgetSetupScreen extends ConsumerStatefulWidget {
  const BudgetSetupScreen({
    super.key,
    this.initialYearMonth,
  });

  /// The month to display initially in 'YYYY-MM' format (defaults to current month).
  final String? initialYearMonth;

  @override
  ConsumerState<BudgetSetupScreen> createState() => _BudgetSetupScreenState();
}

class _BudgetSetupScreenState extends ConsumerState<BudgetSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _totalLimitController = TextEditingController();

  late String _yearMonth;
  String? _currentBudgetId;
  bool _isLoading = true;
  bool _isSaving = false;

  /// Ordered list of categories currently configured for this budget.
  final List<Category> _selectedCategories = [];

  /// Controllers for each category limit, keyed by category ID.
  final Map<String, TextEditingController> _categoryControllers = {};

  @override
  void initState() {
    super.initState();
    _yearMonth =
        widget.initialYearMonth ?? YearMonthUtils.currentYearMonth();
    _totalLimitController.addListener(_onFieldChanged);
    _loadBudgetForMonth(_yearMonth);
  }

  @override
  void dispose() {
    _totalLimitController.removeListener(_onFieldChanged);
    _totalLimitController.dispose();
    for (final controller in _categoryControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onFieldChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  /// Loads budget data for [ym] ('YYYY-MM') from the database into form controllers.
  Future<void> _loadBudgetForMonth(String ym) async {
    setState(() => _isLoading = true);

    final budgetDao = ref.read(budgetDaoProvider);
    final categoryDao = ref.read(categoryDaoProvider);

    final budget = await budgetDao.getBudgetForMonth(ym);

    // Dispose previous category controllers
    for (final controller in _categoryControllers.values) {
      controller.dispose();
    }
    _categoryControllers.clear();
    _selectedCategories.clear();

    if (budget != null) {
      _currentBudgetId = budget.id;
      _totalLimitController.text =
          CurrencyFormatter.format(budget.totalLimit, includeSymbol: false);

      final budgetCategories = await budgetDao.getBudgetCategories(budget.id);
      final allCategories = await categoryDao.getAllCategories();
      final catMap = {for (final c in allCategories) c.id: c};

      for (final bc in budgetCategories) {
        final cat = catMap[bc.categoryId];
        if (cat != null) {
          _selectedCategories.add(cat);
          final controller = TextEditingController(
            text: CurrencyFormatter.format(bc.limitAmount, includeSymbol: false),
          );
          controller.addListener(_onFieldChanged);
          _categoryControllers[cat.id] = controller;
        }
      }
    } else {
      _currentBudgetId = null;
      _totalLimitController.clear();
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _changeMonth(String nextYm) {
    if (_yearMonth == nextYm) return;
    setState(() {
      _yearMonth = nextYm;
    });
    _loadBudgetForMonth(nextYm);
  }

  String get _monthName => YearMonthUtils.formatDisplay(_yearMonth);

  int get _parsedTotalLimit =>
      CurrencyFormatter.tryParse(_totalLimitController.text) ?? 0;

  int get _parsedCategoryTotal {
    int sum = 0;
    for (final controller in _categoryControllers.values) {
      sum += CurrencyFormatter.tryParse(controller.text) ?? 0;
    }
    return sum;
  }

  Future<void> _openAddCategorySheet() async {
    final allExpenseCategories = await ref.read(
      activeCategoriesByTypeProvider(TransactionType.expense).future,
    );

    final alreadySelectedIds = _selectedCategories.map((c) => c.id).toSet();
    final availableCategories = allExpenseCategories
        .where((c) => !alreadySelectedIds.contains(c.id))
        .toList();

    if (!mounted) return;

    if (availableCategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua kategori sudah punya batas'),
        ),
      );
      return;
    }

    final chosen = await showModalBottomSheet<Category>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHeader(title: 'Pilih kategori'),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final category in availableCategories)
                    ListTile(
                      leading: CategoryIcon(category, size: 24),
                      title: Text(category.displayName),
                      onTap: () => Navigator.of(sheetContext).pop(category),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (chosen != null && mounted) {
      setState(() {
        _selectedCategories.add(chosen);
        final controller = TextEditingController();
        controller.addListener(_onFieldChanged);
        _categoryControllers[chosen.id] = controller;
      });
    }
  }

  void _removeCategory(Category category) {
    setState(() {
      _selectedCategories.removeWhere((c) => c.id == category.id);
      final controller = _categoryControllers.remove(category.id);
      controller?.dispose();
    });
  }

  Future<void> _confirmDeleteBudget() async {
    final budgetId = _currentBudgetId;
    if (budgetId == null) return;

    final confirmed = await showDeleteDialog(
      context,
      title: 'Hapus budget $_monthName?',
      message: 'Total budget dan semua batas kategori bulan ini dihapus. '
          'Transaksi Anda tetap tersimpan.',
      confirmLabel: 'Hapus budget',
    );
    if (!confirmed || !mounted) return;

    try {
      await ref.read(budgetControllerProvider.notifier).deleteBudget(budgetId);
      if (!mounted) return;
      _showMessage('Budget $_monthName dihapus');
      _loadBudgetForMonth(_yearMonth);
    } catch (e) {
      debugPrint('Failed to delete budget: $e');
      if (mounted) _showMessage('Budget gagal dihapus. Coba lagi.');
    }
  }

  void _showMessage(String message) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _saveBudget() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final totalLimit = _parsedTotalLimit;
    if (totalLimit <= 0) return;

    final categoryLimits = <String, int>{};
    for (final cat in _selectedCategories) {
      final controller = _categoryControllers[cat.id];
      if (controller != null) {
        final amount = CurrencyFormatter.tryParse(controller.text) ?? 0;
        if (amount > 0) {
          categoryLimits[cat.id] = amount;
        }
      }
    }

    setState(() => _isSaving = true);
    try {
      await ref.read(budgetControllerProvider.notifier).saveBudget(
            yearMonth: _yearMonth,
            totalLimit: totalLimit,
            categoryLimits: categoryLimits,
          );

      if (mounted) {
        _showMessage('Budget $_monthName disimpan');
        _loadBudgetForMonth(_yearMonth);
      }
    } catch (e) {
      debugPrint('Failed to save budget: $e');
      if (mounted) _showMessage('Budget gagal disimpan. Coba lagi.');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final spentByCategory = {
      for (final status in ref
              .watch(monthlyBudgetStatusProvider(_yearMonth))
              .valueOrNull
              ?.categoryStatuses ??
          const <CategoryBudgetStatus>[])
        status.category.id: status.spent,
    };
    final isCurrent = _yearMonth == YearMonthUtils.currentYearMonth();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Atur budget'),
        actions: [
          if (_currentBudgetId != null)
            IconButton(
              icon: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              tooltip: 'Hapus budget',
              onPressed: _confirmDeleteBudget,
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MonthSelectorHeader(
              selectedYearMonth: _yearMonth,
              onPrevious: () =>
                  _changeMonth(YearMonthUtils.previousYearMonth(_yearMonth)),
              onNext: () =>
                  _changeMonth(YearMonthUtils.nextYearMonth(_yearMonth)),
              onResetCurrent: () =>
                  _changeMonth(YearMonthUtils.currentYearMonth()),
              onMonthSelected: _changeMonth,
            ),
            const SizedBox(height: 12),
            if (_isLoading)
              const AppLoadingState(
                message: 'Memuat budget',
                padding: EdgeInsets.zero,
              )
            else
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BigAmountField(
                      controller: _totalLimitController,
                      label: isCurrent
                          ? 'Total budget bulan ini'
                          : 'Total budget $_monthName',
                      validator: (value) {
                        final amount = CurrencyFormatter.tryParse(value);
                        return amount == null || amount <= 0
                            ? 'Isi total budget lebih dari Rp 0'
                            : null;
                      },
                    ),
                    const SizedBox(height: 12),
                    _AllocationSummary(
                      total: _parsedTotalLimit,
                      allocated: _parsedCategoryTotal,
                    ),
                    const SizedBox(height: 16),
                    SectionHeader(
                      title: 'Batas per kategori',
                      actionLabel: 'Tambah',
                      onAction: _openAddCategorySheet,
                    ),
                    if (_selectedCategories.isEmpty)
                      Text(
                        'Belum ada. Tambahkan batas untuk kategori yang ingin '
                        'Anda jaga, misalnya Makanan.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                    for (final category in _selectedCategories)
                      _CategoryLimitRow(
                        key: ValueKey(category.id),
                        category: category,
                        spent: spentByCategory[category.id] ?? 0,
                        controller: _categoryControllers[category.id]!,
                        onRemove: () => _removeCategory(category),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActions(
        children: [
          BusyFilledButton(
            label: 'Simpan budget',
            isBusy: _isSaving,
            onPressed: _isLoading ? null : _saveBudget,
          ),
        ],
      ),
    );
  }
}

/// How much of the total is divided over categories, with a warning when the
/// category limits add up to more than the total.
class _AllocationSummary extends StatelessWidget {
  const _AllocationSummary({required this.total, required this.allocated});

  final int total;
  final int allocated;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isOver = total > 0 && allocated > total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ThinProgressBar(
          ratio: total > 0 ? allocated / total : 0,
          color: isOver ? colors.error : colors.primary,
          height: 14,
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          children: [
            Text(
              'Sudah dibagi ${allocated.toIdr()}',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            if (total > 0 && !isOver)
              Text(
                'Belum dibagi ${(total - allocated).toIdr()}',
                style: theme.textTheme.labelMedium,
              ),
          ],
        ),
        if (isOver)
          Semantics(
            liveRegion: true,
            child: Text(
              'Batas kategori melebihi total budget sebesar '
              '${(allocated - total).toIdr()}.',
              style: theme.textTheme.labelMedium?.copyWith(color: colors.error),
            ),
          ),
      ],
    );
  }
}

class _CategoryLimitRow extends StatelessWidget {
  const _CategoryLimitRow({
    super.key,
    required this.category,
    required this.spent,
    required this.controller,
    required this.onRemove,
  });

  final Category category;
  final int spent;
  final TextEditingController controller;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = category.displayName;

    final label = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: theme.textTheme.titleSmall),
        Text(
          'Terpakai ${spent.toIdr()}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
    final field = Semantics(
      label: 'Batas $name dalam rupiah',
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: const [CurrencyInputFormatter()],
        textAlign: TextAlign.end,
        style: theme.textTheme.titleSmall,
        decoration: const InputDecoration(
          hintText: '0',
          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 13),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) return null;
          final amount = CurrencyFormatter.tryParse(value);
          return amount == null || amount <= 0 ? 'Harus lebih dari 0' : null;
        },
      ),
    );
    // Large text leaves no room for the name beside the field, so the field
    // moves below it.
    final stacked = MediaQuery.textScalerOf(context).scale(10) > 11.5;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CategoryIcon(category, size: 24),
          const SizedBox(width: 8),
          Expanded(
            child: stacked
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [label, const SizedBox(height: 8), field],
                  )
                : label,
          ),
          if (!stacked) ...[
            const SizedBox(width: 8),
            SizedBox(width: 112, child: field),
          ],
          IconButton(
            icon: const Icon(Icons.close, size: 22),
            tooltip: 'Hapus batas $name',
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}
