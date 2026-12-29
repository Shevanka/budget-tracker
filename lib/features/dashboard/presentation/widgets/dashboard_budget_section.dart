import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/year_month_utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../routing/app_routes.dart';
import '../../../budget/presentation/widgets/widgets.dart';
import '../../../budget/providers/budget_provider.dart';

/// What is left of the month's budget, or how to start one.
class DashboardBudgetOverview extends ConsumerWidget {
  final String selectedYearMonth;

  const DashboardBudgetOverview({super.key, required this.selectedYearMonth});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final previous = ref
        .watch(previousAvailableBudgetProvider(selectedYearMonth))
        .valueOrNull;

    return ref.watch(monthlyBudgetStatusProvider(selectedYearMonth)).when(
          loading: () => const AppLoadingState(
            message: 'Memuat budget',
            rows: 2,
            padding: EdgeInsets.symmetric(vertical: 8),
          ),
          error: (_, _) => AppErrorState(
            title: 'Budget gagal dimuat',
            padding: const EdgeInsets.symmetric(vertical: 8),
            onRetry: () =>
                ref.invalidate(monthlyBudgetStatusProvider(selectedYearMonth)),
          ),
          data: (status) {
            if (status.hasBudget) return BudgetOverview(status: status);

            return BudgetStart(
              yearMonth: selectedYearMonth,
              onSetUp: () => openBudgetSetup(context, selectedYearMonth),
              onAddTransaction: () =>
                  context.push(AppRoute.addTransaction.path),
              previousYearMonth: previous?.yearMonth,
              onCopyPrevious: previous == null
                  ? null
                  : () => _copyBudget(context, ref, previous.yearMonth),
            );
          },
        );
  }

  Future<void> _copyBudget(
    BuildContext context,
    WidgetRef ref,
    String from,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final copied = await ref
        .read(budgetControllerProvider.notifier)
        .copyBudget(fromYearMonth: from, toYearMonth: selectedYearMonth);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          copied
              ? 'Budget ${YearMonthUtils.formatDisplay(from)} disalin'
              : 'Budget gagal disalin. Coba lagi.',
        ),
      ),
    );
  }
}

/// The three categories closest to their limit.
class DashboardCategoryBudgets extends ConsumerWidget {
  final String selectedYearMonth;

  const DashboardCategoryBudgets({super.key, required this.selectedYearMonth});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status =
        ref.watch(monthlyBudgetStatusProvider(selectedYearMonth)).valueOrNull;
    if (status == null || !status.hasBudget) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final categories = status.categoryStatuses
        .where((c) => c.hasLimit || c.spent > 0)
        .take(3)
        .toList();
    void openSetup() => openBudgetSetup(context, selectedYearMonth);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Budget kategori',
            actionLabel: 'Atur',
            onAction: openSetup,
          ),
          if (categories.isEmpty)
            Text('Belum ada batas per kategori.', style: muted),
          for (final category in categories)
            CategoryBudgetRow(status: category, onTap: openSetup),
          if (status.unbudgetedSpent > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${status.unbudgetedSpent.toIdr()} keluar di kategori tanpa batas.',
                style: muted?.copyWith(fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }
}

/// Opens the budget form for [yearMonth].
void openBudgetSetup(BuildContext context, String yearMonth) =>
    context.push('${AppRoute.budgetSetup.path}?yearMonth=$yearMonth');
