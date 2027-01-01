import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../database/converters/transaction_type.dart';
import '../../../../routing/app_routes.dart';
import '../../../categories/presentation/widgets/category_picker_field.dart';
import '../../../notification_watcher/providers/notification_watcher_provider.dart';
import '../../../smart_recording/models/parsed_receipt.dart';
import '../../../smart_recording/services/category_suggester.dart';
import '../../providers/transactions_provider.dart';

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

  static const List<String> _commonSources = [
    'Cash',
    'BCA',
    'Mandiri',
    'GoPay',
    'OVO',
    'DANA',
    'ShopeePay',
  ];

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
        _selectedDate = widget.initialDate!;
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
        _selectedType = tx.type;
        _amountController.text = CurrencyFormatter.format(tx.amount).replaceFirst('Rp ', '');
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (_isLoadingInitial) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.isEditing ? 'Edit Transaction' : 'Add Transaction'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Transaction' : 'Add Transaction'),
        actions: [
          if (widget.isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete Transaction',
              onPressed: _confirmDelete,
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Type Selector (Expense / Income)
                SegmentedButton<TransactionType>(
                  segments: const [
                    ButtonSegment<TransactionType>(
                      value: TransactionType.expense,
                      label: Text('Expense'),
                      icon: Icon(Icons.arrow_downward, color: AppColors.expense),
                    ),
                    ButtonSegment<TransactionType>(
                      value: TransactionType.income,
                      label: Text('Income'),
                      icon: Icon(Icons.arrow_upward, color: AppColors.income),
                    ),
                  ],
                  selected: {_selectedType},
                  onSelectionChanged: (newSelection) {
                    final newType = newSelection.first;
                    if (newType != _selectedType) {
                      setState(() {
                        _selectedType = newType;
                        _selectedCategoryId = null;
                        _categoryError = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 24),

                // Amount Field
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    const CurrencyInputFormatter(),
                  ],
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: _selectedType == TransactionType.expense
                        ? AppColors.expense
                        : AppColors.income,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Amount',
                    prefixText: 'Rp ',
                    prefixStyle: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: _selectedType == TransactionType.expense
                          ? AppColors.expense
                          : AppColors.income,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    filled: true,
                    fillColor: colorScheme.surfaceContainerLow,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter an amount';
                    }
                    final parsed = CurrencyFormatter.tryParse(value);
                    if (parsed == null || parsed <= 0) {
                      return 'Please enter a valid amount greater than 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Category Picker
                CategoryPickerField(
                  selectedCategoryId: _selectedCategoryId,
                  categoryType: _selectedType,
                  errorMessage: _categoryError,
                  onCategorySelected: (cat) {
                    setState(() {
                      _selectedCategoryId = cat.id;
                      _categoryError = null;
                    });
                  },
                ),
                const SizedBox(height: 20),

                // Source Input & Quick Chips
                TextFormField(
                  controller: _sourceController,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Payment Method / Source',
                    hintText: 'e.g. Cash, BCA, GoPay',
                    prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    filled: true,
                    fillColor: colorScheme.surfaceContainerLow,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please specify the payment method or source';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _commonSources.map((source) {
                      final isSelected = _sourceController.text.trim().toLowerCase() ==
                          source.toLowerCase();
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(source),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() {
                              _sourceController.text = source;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),

                // Date Picker Tile
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: colorScheme.outline.withValues(alpha: 0.5),
                      ),
                      borderRadius: BorderRadius.circular(16),
                      color: colorScheme.surfaceContainerLow,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          color: colorScheme.onSurfaceVariant,
                          size: 22,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Transaction Date',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                DateFormat('EEEE, d MMMM yyyy').format(_selectedDate),
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.edit_calendar_outlined,
                          size: 20,
                          color: colorScheme.primary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Note Field
                TextFormField(
                  controller: _noteController,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Note (Optional)',
                    hintText: 'e.g. Lunch with colleagues',
                    prefixIcon: const Icon(Icons.notes_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    filled: true,
                    fillColor: colorScheme.surfaceContainerLow,
                  ),
                ),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _noteController,
                  builder: (context, noteValue, _) {
                    final note = noteValue.text.trim();
                    if (note.isEmpty) return const SizedBox.shrink();
                    final suggestion = CategorySuggester.suggest(note);
                    if (_selectedType == TransactionType.income ||
                        suggestion == null ||
                        _selectedCategoryId == suggestion.categoryId) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: InkWell(
                        key: const ValueKey('category_suggestion_chip'),
                        onTap: () {
                          setState(() {
                            _selectedCategoryId = suggestion.categoryId;
                            _categoryError = null;
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.secondaryContainer
                                .withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color:
                                  colorScheme.secondary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.auto_awesome,
                                size: 16,
                                color: colorScheme.secondary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Saran Kategori: ${suggestion.categoryName} ("${suggestion.matchedKeyword}")',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSecondaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                'Terapkan',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colorScheme.secondary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),

                // Receipt Scanner Action Button
                OutlinedButton.icon(
                  onPressed: _scanReceipt,
                  icon: const Icon(Icons.document_scanner_outlined),
                  label: const Text('Scan Receipt (OCR)'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Save Button
                FilledButton(
                  onPressed: _isSaving ? null : _saveTransaction,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : Text(
                          widget.isEditing ? 'Update Transaction' : 'Save Transaction',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colorScheme.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _scanReceipt() async {
    final result = await context.push<dynamic>(AppRoute.receiptPicker.path);
    if (!mounted || result == null) return;

    if (result is ParsedReceipt) {
      setState(() {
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
      _categoryError = _selectedCategoryId == null ? 'Please select a category' : null;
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
        source: _sourceController.text.trim(),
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
          const SnackBar(content: Text('Transaction updated')),
        );
        if (context.canPop()) {
          context.pop();
        }
      } else {
        messenger.showSnackBar(
          const SnackBar(content: Text('Failed to update transaction')),
        );
      }
    } else {
      final created = await controller.createTransaction(
        amount: amount,
        type: _selectedType,
        categoryId: _selectedCategoryId!,
        source: _sourceController.text.trim(),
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
          const SnackBar(content: Text('Transaction saved')),
        );
        if (context.canPop()) {
          context.pop();
        }
      } else {
        messenger.showSnackBar(
          const SnackBar(content: Text('Failed to save transaction')),
        );
      }
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Transaction'),
          content: const Text(
            'Are you sure you want to delete this transaction?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.expense,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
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
            content: const Text('Transaction deleted'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                controller.restoreTransaction(deletedTx);
              },
            ),
          ),
        );
      } else {
        messenger.showSnackBar(
          const SnackBar(content: Text('Failed to delete transaction')),
        );
      }
    }
  }
}
