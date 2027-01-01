import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../database/converters/transaction_type.dart';
import '../../../../routing/app_routes.dart';
import '../../providers/draft_transaction_provider.dart';

/// In-app banner displayed on the dashboard when new unconfirmed transactions
/// have been detected from banking and e-wallet notifications.
class DetectedTransactionBanner extends ConsumerWidget {
  const DetectedTransactionBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draftsAsync = ref.watch(pendingDraftTransactionsProvider);

    return draftsAsync.maybeWhen(
      data: (drafts) {
        if (drafts.isEmpty) {
          return const SizedBox.shrink();
        }

        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final count = drafts.length;
        final firstDraft = drafts.first;

        final title = count == 1
            ? 'Transaksi Baru Terdeteksi'
            : '$count Transaksi Baru Terdeteksi';

        final preposition =
            firstDraft.type == TransactionType.income ? 'dari' : 'di';
        final subtitle = count == 1
            ? '${firstDraft.formattedAmount} $preposition ${firstDraft.merchant} (${firstDraft.source})'
            : 'Ketuk untuk meninjau dan mengonfirmasi transaksi dari bank & e-wallet';

        return Semantics(
          container: true,
          liveRegion: true,
          label: '$title. $subtitle. Ketuk tombol Tinjau untuk meninjau.',
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Material(
              color: colorScheme.primaryContainer.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: () => context.push(AppRoute.smartRecordingReview.path),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: colorScheme.primary.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      ExcludeSemantics(
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.notifications_active_rounded,
                            color: colorScheme.onPrimary,
                            size: 24,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onPrimaryContainer.withValues(alpha: 0.8),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Semantics(
                        button: true,
                        label: 'Tinjau $count transaksi terdeteksi',
                        child: FilledButton.tonal(
                          onPressed: () => context.push(AppRoute.smartRecordingReview.path),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            minimumSize: const Size(64, 48),
                          ),
                          child: const Text('Tinjau'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}
