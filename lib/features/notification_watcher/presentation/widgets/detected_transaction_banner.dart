import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../routing/app_routes.dart';
import '../../models/draft_transaction.dart';
import '../../providers/draft_transaction_provider.dart';

/// Home screen banner that leads to the drafts read from bank and e-wallet
/// notifications. Hidden when there are none.
class DetectedTransactionBanner extends ConsumerWidget {
  const DetectedTransactionBanner({super.key});

  static String _subtitle(List<DraftTransaction> drafts) {
    if (drafts.length == 1) {
      final draft = drafts.first;
      return draft.isRecognized
          ? '${draft.merchant} ${draft.formattedAmount}, dari ${draft.source}'
          : 'Dari notifikasi ${draft.source}';
    }
    final sources = {for (final draft in drafts) draft.source}.toList();
    return 'Dari notifikasi ${joinNames(sources)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drafts = ref.watch(pendingDraftTransactionsProvider).valueOrNull;
    if (drafts == null || drafts.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final radius = BorderRadius.circular(16);

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Semantics(
        button: true,
        liveRegion: true,
        child: Material(
          color: colors.primaryContainer,
          borderRadius: radius,
          child: InkWell(
            onTap: () => context.push(AppRoute.smartRecordingReview.path),
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${drafts.length} transaksi menunggu ditinjau',
                          style: theme.textTheme.titleSmall,
                        ),
                        Text(
                          _subtitle(drafts),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(Icons.chevron_right, color: colors.primary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Joins names as a sentence: "A", "A dan B", "A, B, dan C", or
/// "A, B, dan 3 lainnya".
String joinNames(List<String> names) => switch (names) {
      [] => '',
      [final a] => a,
      [final a, final b] => '$a dan $b',
      [final a, final b, final c] => '$a, $b, dan $c',
      [final a, final b, ...final rest] => '$a, $b, dan ${rest.length} lainnya',
    };
