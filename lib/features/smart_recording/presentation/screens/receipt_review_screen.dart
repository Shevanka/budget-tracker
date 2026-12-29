import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/default_categories.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_labels.dart';
import '../../../../core/utils/display_names.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../database/converters/transaction_type.dart';
import '../../../../routing/app_routes.dart';
import '../../../categories/presentation/widgets/category_grid.dart';
import '../../../transactions/presentation/widgets/payment_source_field.dart';
import '../../../transactions/providers/transactions_provider.dart';
import '../../models/parsed_receipt.dart';
import '../../providers/smart_recording_provider.dart';

/// Checks and corrects the data read from a receipt.
///
/// Pops with the saved transaction, or with the corrected [ParsedReceipt] when
/// the user wants to finish in the transaction form.
class ReceiptReviewScreen extends ConsumerStatefulWidget {
  const ReceiptReviewScreen({super.key, this.initialReceipt});

  final ParsedReceipt? initialReceipt;

  @override
  ConsumerState<ReceiptReviewScreen> createState() =>
      _ReceiptReviewScreenState();
}

class _ReceiptReviewScreenState extends ConsumerState<ReceiptReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _merchantController = TextEditingController();
  final _sourceController = TextEditingController(text: 'Cash');

  late final ParsedReceipt? _receipt =
      widget.initialReceipt ?? ref.read(latestParsedReceiptProvider);

  String? _selectedCategoryId;
  String? _categoryError;
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final receipt = _receipt;
    if (receipt == null) return;

    final amount = receipt.amount ?? 0;
    if (amount > 0) {
      _amountController.text =
          CurrencyFormatter.format(amount, includeSymbol: false);
    }
    _merchantController.text = receipt.merchant ?? '';
    _selectedDate = receipt.date?.toLocal() ?? _selectedDate;
    _selectedCategoryId =
        receipt.suggestedCategoryId ?? DefaultCategories.otherId;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _merchantController.dispose();
    _sourceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final receipt = _receipt;
    if (receipt == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Periksa struk')),
        body: SingleChildScrollView(
          child: AppEmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'Belum ada struk',
            message: 'Foto struk dulu, lalu hasilnya bisa diperiksa di sini.',
            actionLabel: 'Pindai struk',
            onAction: () =>
                context.pushReplacement(AppRoute.receiptPicker.path),
          ),
        ),
      );
    }

    final theme = Theme.of(context);
    final suggestedName = receipt.suggestedCategoryName;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Periksa struk'),
        actions: [
          TextButton(
            onPressed: () => context.canPop()
                ? context.pop()
                : context.pushReplacement(AppRoute.receiptPicker.path),
            style: TextButton.styleFrom(textStyle: theme.textTheme.labelMedium),
            child: const Text('Foto ulang'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BigAmountField(
                controller: _amountController,
                label: 'Total belanja',
                validator: (value) {
                  final amount = CurrencyFormatter.tryParse(value);
                  return amount == null || amount <= 0
                      ? 'Isi total lebih dari Rp 0'
                      : null;
                },
              ),
              const SizedBox(height: 12),
              LabeledTextField(
                controller: _merchantController,
                label: 'Nama toko',
                hint: 'Misalnya Indomaret',
                textCapitalization: TextCapitalization.words,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Isi nama toko'
                    : null,
              ),
              const SizedBox(height: 8),
              FieldTile(
                label: 'Tanggal',
                value: DateLabels.day(_selectedDate, withYear: true),
                icon: Icons.calendar_today_outlined,
                onTap: _pickDate,
              ),
              if (receipt.items.isNotEmpty) ...[
                const SizedBox(height: 20),
                GroupLabel('Barang terbaca (${receipt.items.length})'),
                const SizedBox(height: 4),
                for (final item in receipt.items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.quantity != null && item.quantity != 1
                                ? '${item.quantity} ${item.name}'
                                : item.name,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(item.formattedTotalPrice),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 20),
              GroupLabel(
                suggestedName == null
                    ? 'Kategori'
                    : 'Kategori, disarankan '
                        '${defaultCategoryDisplayName(suggestedName)}',
              ),
              const SizedBox(height: 8),
              CategoryGrid(
                type: TransactionType.expense,
                selectedCategoryId: _selectedCategoryId,
                errorMessage: _categoryError,
                onSelected: (category) => setState(() {
                  _selectedCategoryId = category.id;
                  _categoryError = null;
                }),
              ),
              const SizedBox(height: 20),
              PaymentSourceField(controller: _sourceController),
              if (receipt.rawText.isNotEmpty) ...[
                const SizedBox(height: 8),
                ExpandableText(
                  title: 'Tulisan asli di struk',
                  text: receipt.rawText,
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActions(
        children: [
          BusyFilledButton(
            label: 'Simpan pengeluaran',
            isBusy: _isSaving,
            onPressed: () => _save(receipt),
          ),
          TextButton(
            onPressed: _isSaving ? null : () => _finishInForm(receipt),
            child: const Text('Lengkapi di formulir'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(
      () => _selectedDate = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _selectedDate.hour,
        _selectedDate.minute,
      ),
    );
  }

  /// Shop name with the scanned items, e.g. "Indomaret (2 item: Susu, Roti)".
  String _note(ParsedReceipt receipt) {
    final merchant = _merchantController.text.trim();
    final items = receipt.itemsSummary;
    return items.isEmpty ? merchant : '$merchant ($items)';
  }

  Future<void> _save(ParsedReceipt receipt) async {
    setState(
      () => _categoryError =
          _selectedCategoryId == null ? 'Pilih kategori' : null,
    );
    final isValid = _formKey.currentState?.validate() ?? false;
    final amount = CurrencyFormatter.tryParse(_amountController.text);
    if (!isValid || _selectedCategoryId == null || amount == null) return;

    setState(() => _isSaving = true);
    final messenger = ScaffoldMessenger.of(context);
    final created =
        await ref.read(transactionControllerProvider.notifier).createTransaction(
              amount: amount,
              type: TransactionType.expense,
              categoryId: _selectedCategoryId!,
              source: storedSourceName(_sourceController.text),
              date: _selectedDate,
              note: _note(receipt),
            );

    if (!mounted) return;
    setState(() => _isSaving = false);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          created != null
              ? 'Pengeluaran ${amount.toIdr()} dicatat'
              : 'Transaksi gagal disimpan. Coba lagi.',
        ),
      ),
    );
    if (created != null && context.canPop()) context.pop(created);
  }

  void _finishInForm(ParsedReceipt receipt) {
    final amount =
        CurrencyFormatter.tryParse(_amountController.text) ?? receipt.amount;
    final source = storedSourceName(_sourceController.text);

    if (context.canPop()) {
      context.pop(
        ParsedReceipt(
          merchant: _merchantController.text.trim(),
          amount: amount,
          date: _selectedDate,
          suggestedCategoryId: _selectedCategoryId,
          suggestedCategoryName: receipt.suggestedCategoryName,
          rawText: receipt.rawText,
          imagePath: receipt.imagePath,
          lines: receipt.lines,
          items: receipt.items,
          cleanLines: receipt.cleanLines,
          source: source,
        ),
      );
      return;
    }
    context.pushReplacement(
      AppRoute.addTransaction.path,
      extra: {
        'amount': amount,
        'source': source,
        'categoryId': _selectedCategoryId,
        'note': _note(receipt),
        'date': _selectedDate,
        'type': TransactionType.expense,
      },
    );
  }
}
