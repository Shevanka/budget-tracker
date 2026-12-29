import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_labels.dart';
import '../../../../core/utils/display_names.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../database/app_database.dart';
import '../../../../database/converters/transaction_type.dart';
import '../../../../routing/app_routes.dart';
import '../../../categories/presentation/widgets/category_grid.dart';
import '../../../categories/providers/categories_provider.dart';
import '../../../notification_watcher/providers/notification_watcher_provider.dart';
import '../../../smart_recording/models/parsed_receipt.dart';
import '../../../smart_recording/services/category_suggester.dart';
import '../../providers/transactions_provider.dart';
import '../widgets/payment_source_field.dart';

/// Screen for creating a new transaction or editing an existing one.
class AddEditTransactionScreen extends ConsumerStatefulWidget {
  const AddEditTransactionScreen({
    super.key,
    this.transactionId,
    this.initialAmount,
    this.initialSource,
    this.initialCategoryId,
    this.initialNote,
    this.initialDate,
    this.initialType,
    this.notificationLogId,
  });

  final String? transactionId;
  final int? initialAmount;
  final String? initialSource;
  final String? initialCategoryId;
  final String? initialNote;
  final DateTime? initialDate;
  final TransactionType? initialType;
  final String? notificationLogId;

  bool get isEditing => transactionId != null && transactionId!.isNotEmpty;

  @override
  ConsumerState<AddEditTransactionScreen> createState() =>
      _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState
    extends ConsumerState<AddEditTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _sourceController = TextEditingController();
  final _noteController = TextEditingController();

  TransactionType _selectedType = TransactionType.expense;
  String? _selectedCategoryId;
  String? _categoryError;
  DateTime _selectedDate = DateTime.now();

  bool _isLoadingInitial = false;
  bool _isSaving = false;
  int _sourceVersion = 0;

  /// The transaction being edited, as stored.
  Transaction? _original;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      _isLoadingInitial = true;
      _loadExistingTransaction();
    } else {
      _sourceController.text = widget.initialSource ?? 'Cash';
      if (widget.initialAmount != null && widget.initialAmount! > 0) {
        _amountController.text = CurrencyFormatter.format(
          widget.initialAmount!,
          includeSymbol: false,
        );
      }
      if (widget.initialCategoryId != null) {
        _selectedCategoryId = widget.initialCategoryId;
      }
      if (widget.initialNote != null) {
        _noteController.text = widget.initialNote!;
      }
      if (widget.initialDate != null) {
        _selectedDate = widget.initialDate!.toLocal();
      }
      if (widget.initialType != null) {
        _selectedType = widget.initialType!;
      }
    }
  }

  Future<void> _loadExistingTransaction() async {
    final tx = await ref.read(transactionByIdProvider(widget.transactionId!).future);
    if (!mounted) return;

    if (tx != null) {
      setState(() {
        _original = tx;
        _selectedType = tx.type;
        _amountController.text =
            CurrencyFormatter.format(tx.amount, includeSymbol: false);
        _selectedCategoryId = tx.categoryId;
        _sourceController.text = tx.source;
        _selectedDate = tx.date.toLocal();
        _noteController.text = tx.note ?? '';
        _isLoadingInitial = false;
      });
    } else {
      setState(() {
        _isLoadingInitial = false;
      });
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _sourceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isExpense = _selectedType == TransactionType.expense;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Ubah transaksi' : 'Catat transaksi'),
        actions: [
          if (widget.isEditing)
            IconButton(
              icon: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              tooltip: 'Hapus transaksi',
              onPressed: _isLoadingInitial ? null : _confirmDelete,
            )
          else if (MediaQuery.textScalerOf(context).scale(10) > 11.5)
            // Enlarged text leaves no room for both the title and the label.
            IconButton(
              icon: Icon(
                Icons.document_scanner_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
              tooltip: 'Pindai struk',
              onPressed: _scanReceipt,
            )
          else
            TextButton.icon(
              onPressed: _scanReceipt,
              icon: const Icon(Icons.document_scanner_outlined, size: 20),
              label: const Text('Pindai struk'),
              style: TextButton.styleFrom(
                textStyle: Theme.of(context).textTheme.labelMedium,
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoadingInitial
          ? const SingleChildScrollView(
              child: AppLoadingState(message: 'Memuat transaksi'),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TransactionTypeChips(
                      selected: _selectedType,
                      onSelected: (type) {
                        if (type == _selectedType) return;
                        setState(() {
                          _selectedType = type;
                          _selectedCategoryId = null;
                          _categoryError = null;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    BigAmountField(
                      controller: _amountController,
                      label: 'Nominal',
                      validator: (value) {
                        final amount = CurrencyFormatter.tryParse(value);
                        return amount == null || amount <= 0
                            ? 'Isi nominal lebih dari Rp 0'
                            : null;
                      },
                    ),
                    const SizedBox(height: 24),
                    const GroupLabel('Kategori'),
                    const SizedBox(height: 8),
                    CategoryGrid(
                      type: _selectedType,
                      selectedCategoryId: _selectedCategoryId,
                      errorMessage: _categoryError,
                      onSelected: (category) => _selectCategory(category.id),
                    ),
                    const SizedBox(height: 20),
                    PaymentSourceField(
                      // Rebuilt when a scanned receipt brings another source.
                      key: ValueKey(_sourceVersion),
                      controller: _sourceController,
                      label: isExpense ? 'Dibayar dengan' : 'Diterima di',
                    ),
                    const SizedBox(height: 16),
                    FieldTile(
                      label: 'Tanggal',
                      value: DateLabels.day(_selectedDate, withYear: true),
                      icon: Icons.calendar_today_outlined,
                      onTap: _pickDate,
                    ),
                    const SizedBox(height: 8),
                    LabeledTextField(
                      controller: _noteController,
                      label: 'Catatan (opsional)',
                      hint: isExpense ? 'Misalnya makan siang' : null,
                      maxLines: 3,
                    ),
                    _buildCategorySuggestion(),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: _isLoadingInitial
          ? null
          : BottomActions(
              children: [
                BusyFilledButton(
                  label: widget.isEditing
                      ? 'Simpan perubahan'
                      : 'Simpan ${_selectedType.displayName.toLowerCase()}',
                  isBusy: _isSaving,
                  onPressed: _saveTransaction,
                ),
              ],
            ),
    );
  }

  void _selectCategory(String id) => setState(() {
        _selectedCategoryId = id;
        _categoryError = null;
      });

  /// Offers the category that matches the words in the note.
  Widget _buildCategorySuggestion() {
    final categories =
        ref.watch(activeCategoriesByTypeProvider(_selectedType)).valueOrNull ??
            const <Category>[];

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _noteController,
      builder: (context, note, _) {
        final id = CategorySuggester.suggest(note.text.trim())?.categoryId;
        final category = categories.where((c) => c.id == id).firstOrNull;
        if (category == null || id == _selectedCategoryId) {
          return const SizedBox.shrink();
        }

        final theme = Theme.of(context);
        final radius = BorderRadius.circular(14);
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Semantics(
            button: true,
            child: Material(
              color: theme.colorScheme.primaryContainer,
              borderRadius: radius,
              child: InkWell(
                key: const ValueKey('category_suggestion_chip'),
                onTap: () => _selectCategory(category.id),
                borderRadius: radius,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      CategoryIcon(category, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Cocok dengan kategori ${category.displayName}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Pakai',
                        style: theme.textTheme.labelMedium
                            ?.copyWith(color: theme.colorScheme.primary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _scanReceipt() async {
    final result = await context.push<dynamic>(AppRoute.receiptPicker.path);
    if (!mounted || result == null) return;

    // Already saved on the receipt screen.
    if (result is Transaction) {
      if (context.canPop()) context.pop();
      return;
    }

    if (result is ParsedReceipt) {
      setState(() {
        _selectedType = TransactionType.expense;
        if (result.source?.isNotEmpty ?? false) {
          _sourceController.text = result.source!;
          _sourceVersion++;
        }
        if (result.amount != null && result.amount! > 0) {
          _amountController.text = CurrencyFormatter.format(
            result.amount!,
            includeSymbol: false,
          );
        }
        if (result.merchant != null && result.merchant!.isNotEmpty) {
          final summary = result.itemsSummary;
          _noteController.text = summary.isNotEmpty
              ? '${result.merchant} ($summary)'
              : result.merchant!;
        }
        if (result.date != null) {
          _selectedDate = result.date!.toLocal();
        }
        if (result.suggestedCategoryId != null) {
          _selectedCategoryId = result.suggestedCategoryId;
          _categoryError = null;
        }
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedDate.hour,
          _selectedDate.minute,
        );
      });
    }
  }

  Future<void> _saveTransaction() async {
    setState(() {
      _categoryError = _selectedCategoryId == null ? 'Pilih kategori' : null;
    });

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid || _selectedCategoryId == null) {
      return;
    }

    final amount = CurrencyFormatter.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final controller = ref.read(transactionControllerProvider.notifier);

    if (widget.isEditing) {
      final success = await controller.updateTransaction(
        id: widget.transactionId!,
        amount: amount,
        type: _selectedType,
        categoryId: _selectedCategoryId!,
        source: storedSourceName(_sourceController.text),
        date: _selectedDate,
        note: _noteController.text.trim().isNotEmpty
            ? _noteController.text.trim()
            : null,
      );

      if (!mounted) return;
      setState(() {
        _isSaving = false;
      });

      final messenger = ScaffoldMessenger.of(context);
      if (success) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Perubahan disimpan')),
        );
        if (context.canPop()) {
          context.pop();
        }
      } else {
        messenger.showSnackBar(
          const SnackBar(content: Text('Perubahan gagal disimpan. Coba lagi.')),
        );
      }
    } else {
      final created = await controller.createTransaction(
        amount: amount,
        type: _selectedType,
        categoryId: _selectedCategoryId!,
        source: storedSourceName(_sourceController.text),
        date: _selectedDate,
        note: _noteController.text.trim().isNotEmpty
            ? _noteController.text.trim()
            : null,
      );

      if (created != null && widget.notificationLogId != null) {
        await ref.read(notificationLogServiceProvider).markAsParsed(
          logId: widget.notificationLogId!,
          transactionId: created.id,
        );
      }

      if (!mounted) return;
      setState(() {
        _isSaving = false;
      });

      final messenger = ScaffoldMessenger.of(context);
      if (created != null) {
        messenger.showSnackBar(
          SnackBar(
            content: Text('${_selectedType.displayName} dicatat'),
          ),
        );
        if (context.canPop()) {
          context.pop();
        }
      } else {
        messenger.showSnackBar(
          const SnackBar(content: Text('Transaksi gagal disimpan. Coba lagi.')),
        );
      }
    }
  }

  Future<void> _confirmDelete() async {
    final original = _original;
    if (original == null) return;

    final category = ref
        .read(activeCategoriesByTypeProvider(original.type))
        .valueOrNull
        ?.where((c) => c.id == original.categoryId)
        .firstOrNull;
    final note = original.note?.trim() ?? '';
    final title = note.isNotEmpty ? note : category?.displayName ?? 'transaksi';
    final budget = original.type == TransactionType.expense
        ? ' dan budget ${category?.displayName ?? 'bulan ini'} dihitung ulang'
        : '';

    final confirmed = await showDeleteDialog(
      context,
      title: 'Hapus $title?',
      message: '${original.type.displayName} ${original.amount.toIdr()} akan '
          'dihapus$budget. Anda bisa membatalkannya sesaat setelah dihapus.',
      confirmLabel: 'Hapus transaksi',
    );

    if (confirmed && mounted) {
      final controller = ref.read(transactionControllerProvider.notifier);
      final deletedTx =
          await controller.deleteTransactionWithUndo(widget.transactionId!);

      if (!mounted) return;

      final messenger = ScaffoldMessenger.of(context);
      if (deletedTx != null) {
        if (context.canPop()) {
          context.pop();
        }
        messenger.showSnackBar(
          SnackBar(
            content: const Text('Transaksi dihapus'),
            persist: false,
            action: SnackBarAction(
              label: 'Urungkan',
              onPressed: () {
                controller.restoreTransaction(deletedTx);
              },
            ),
          ),
        );
      } else {
        messenger.showSnackBar(
          const SnackBar(content: Text('Transaksi gagal dihapus. Coba lagi.')),
        );
      }
    }
  }
}
