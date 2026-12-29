import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/default_categories.dart';
import '../../../../core/theme/app_custom_colors.dart';
import '../../../../core/utils/date_labels.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../database/converters/transaction_type.dart';
import '../../../../routing/app_routes.dart';
import '../../../categories/presentation/widgets/category_picker_field.dart';
import '../../../notification_watcher/models/draft_transaction.dart';
import '../../../notification_watcher/providers/draft_transaction_provider.dart';

/// Reviews the transactions read from bank and e-wallet notifications. Nothing
/// counts towards the budget until it is recorded here.
class SmartRecordingReviewScreen extends ConsumerStatefulWidget {
  const SmartRecordingReviewScreen({super.key});

  @override
  ConsumerState<SmartRecordingReviewScreen> createState() =>
      _SmartRecordingReviewScreenState();
}

class _SmartRecordingReviewScreenState
    extends ConsumerState<SmartRecordingReviewScreen> {
  /// Categories the user changed, by draft ID.
  final Map<String, String> _chosenCategoryIds = {};
  bool _isRecordingAll = false;

  String _categoryIdOf(DraftTransaction draft) =>
      _chosenCategoryIds[draft.id] ??
      draft.suggestedCategoryId ??
      (draft.type == TransactionType.income
          ? DefaultCategories.otherIncomeId
          : DefaultCategories.otherId);

  Future<void> _recordAll(List<DraftTransaction> drafts) async {
    setState(() => _isRecordingAll = true);
    final messenger = ScaffoldMessenger.of(context);
    final count =
        await ref.read(draftTransactionControllerProvider.notifier).confirmAll(
      drafts,
      categoryIds: {
        for (final draft in drafts) draft.id: _categoryIdOf(draft),
      },
    );
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          count == drafts.length
              ? '$count transaksi dicatat'
              : '$count dari ${drafts.length} transaksi dicatat. Coba lagi '
                  'untuk sisanya.',
        ),
      ),
    );
    if (mounted) setState(() => _isRecordingAll = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final drafts = ref.watch(pendingDraftTransactionsProvider);
    final ready =
        drafts.valueOrNull?.where((d) => d.amount > 0).toList() ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Tinjau transaksi')),
      body: drafts.when(
        loading: () => const SingleChildScrollView(
          child: AppLoadingState(message: 'Memuat transaksi dari notifikasi'),
        ),
        error: (_, _) => SingleChildScrollView(
          child: AppErrorState(
            title: 'Transaksi gagal dimuat',
            onRetry: () => ref.invalidate(pendingDraftTransactionsProvider),
          ),
        ),
        data: (drafts) {
          if (drafts.isEmpty) {
            return SingleChildScrollView(
              child: AppEmptyState(
                icon: Icons.task_alt,
                title: 'Tidak ada yang menunggu',
                message: 'Transaksi baru dari notifikasi bank dan e-wallet '
                    'akan muncul di sini.',
                actionLabel: 'Kembali ke Beranda',
                onAction: () => context.go(AppRoute.dashboard.path),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            itemCount: drafts.length + 1,
            separatorBuilder: (_, index) => index == 0
                ? const SizedBox(height: 20)
                : const Divider(height: 33),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Text(
                  '${drafts.length} transaksi terbaca dari notifikasi. Budget '
                  'baru berubah setelah Anda mencatatnya.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                );
              }
              final draft = drafts[index - 1];
              return DraftTransactionReviewItem(
                key: ValueKey(draft.id),
                draft: draft,
                categoryId: _categoryIdOf(draft),
                onCategoryChanged: (id) =>
                    setState(() => _chosenCategoryIds[draft.id] = id),
              );
            },
          );
        },
      ),
      bottomNavigationBar: ready.length > 1
          ? BottomActions(
              children: [
                BusyFilledButton(
                  label: 'Catat semua (${ready.length})',
                  busyLabel: 'Mencatat',
                  isBusy: _isRecordingAll,
                  onPressed: () => _recordAll(ready),
                ),
              ],
            )
          : null,
    );
  }
}

/// One detected transaction with its category, the original notification, and
/// the actions to record, change, or skip it.
class DraftTransactionReviewItem extends ConsumerStatefulWidget {
  const DraftTransactionReviewItem({
    super.key,
    required this.draft,
    required this.categoryId,
    required this.onCategoryChanged,
  });

  final DraftTransaction draft;
  final String categoryId;
  final ValueChanged<String> onCategoryChanged;

  @override
  ConsumerState<DraftTransactionReviewItem> createState() =>
      _DraftTransactionReviewItemState();
}

class _DraftTransactionReviewItemState
    extends ConsumerState<DraftTransactionReviewItem> {
  bool _isRecording = false;
  bool _isSkipping = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final draft = widget.draft;
    final isIncome = draft.type == TransactionType.income;
    final hasAmount = draft.amount > 0;
    final rawBody = draft.rawBody ?? '';
    final muted = theme.textTheme.bodySmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${draft.source}, ${DateLabels.dayAndTime(draft.receivedAt.toLocal())}',
          style: muted,
        ),
        const SizedBox(height: 2),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(draft.merchant, style: theme.textTheme.titleMedium),
            ),
            if (hasAmount) ...[
              const SizedBox(width: 12),
              Text(
                '${isIncome ? '+' : '-'}${draft.formattedAmount}',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: isIncome ? context.customColors.income : null,
                ),
              ),
            ],
          ],
        ),
        if (!hasAmount)
          Text('Nominal tidak terbaca. Isi dulu di formulir.', style: muted),
        Align(
          alignment: Alignment.centerLeft,
          child: CategoryPickerField(
            selectedCategoryId: widget.categoryId,
            categoryType: draft.type,
            onCategorySelected: (category) =>
                widget.onCategoryChanged(category.id),
          ),
        ),
        if (rawBody.isNotEmpty) ...[
          ExpandableText(title: 'Isi notifikasi asli', text: rawBody),
          const SizedBox(height: 14),
        ],
        Row(
          spacing: 8,
          children: [
            if (hasAmount) ...[
              Expanded(
                child: BusyFilledButton(
                  label: 'Catat',
                  busyLabel: 'Mencatat',
                  isBusy: _isRecording,
                  onPressed: _isSkipping ? null : _record,
                ),
              ),
              OutlinedButton(
                onPressed: _openForm,
                child: const Text('Ubah'),
              ),
            ] else
              Expanded(
                child: FilledButton(
                  onPressed: _openForm,
                  child: const Text('Isi nominal'),
                ),
              ),
            TextButton(
              onPressed: _isSkipping || _isRecording ? null : _skip,
              child: const Text('Lewati'),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _record() async {
    setState(() => _isRecording = true);
    final messenger = ScaffoldMessenger.of(context);
    final draft = widget.draft;
    final success = await ref
        .read(draftTransactionControllerProvider.notifier)
        .confirmDraft(draft: draft, categoryId: widget.categoryId);

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          success
              ? '${draft.merchant} ${draft.formattedAmount} dicatat'
              : 'Transaksi gagal dicatat. Coba lagi.',
        ),
      ),
    );
    if (mounted) setState(() => _isRecording = false);
  }

  Future<void> _skip() async {
    setState(() => _isSkipping = true);
    final messenger = ScaffoldMessenger.of(context);
    final success = await ref
        .read(draftTransactionControllerProvider.notifier)
        .dismissDraft(widget.draft.id);

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Transaksi dilewati' : 'Transaksi gagal dilewati. Coba lagi.',
        ),
      ),
    );
    if (mounted) setState(() => _isSkipping = false);
  }

  void _openForm() {
    final draft = widget.draft;
    context.push(
      AppRoute.addTransaction.path,
      extra: {
        'amount': draft.amount,
        'source': draft.source,
        'categoryId': widget.categoryId,
        'note': draft.merchant,
        'date': draft.receivedAt,
        'type': draft.type,
        'notificationLogId': draft.id,
      },
    );
  }
}
