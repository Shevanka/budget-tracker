import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/widgets.dart';
import '../../../alerts/presentation/widgets/notification_permission_banner.dart';
import '../../../budget/providers/budget_provider.dart';
import '../../../notification_watcher/presentation/widgets/detected_transaction_banner.dart';
import '../../providers/dashboard_provider.dart';
import '../widgets/widgets.dart';

/// Home screen. Answers "how much can I still spend?" first, then what needs
/// review, then the month in detail.
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final month = ref.read(selectedDashboardMonthProvider);
        ref.read(budgetControllerProvider.notifier).ensureBudgetForMonth(month);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final month = ref.watch(selectedDashboardMonthProvider);
    final monthNotifier = ref.read(selectedDashboardMonthProvider.notifier);
    final summaryAsync = ref.watch(monthlyFinancialSummaryProvider(month));
    final hasBudget =
        ref.watch(monthlyBudgetStatusProvider(month)).valueOrNull?.hasBudget ??
            false;
    // Before the first budget and transaction there is nothing to list yet.
    final showDetails =
        hasBudget || (summaryAsync.valueOrNull?.hasActivity ?? true);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(monthlyFinancialSummaryProvider(month));
            ref.invalidate(monthlyBudgetStatusProvider(month));
            ref.invalidate(previousAvailableBudgetProvider(month));
            ref.invalidate(recentTransactionsForMonthProvider(month));
            await ref
                .read(budgetControllerProvider.notifier)
                .ensureBudgetForMonth(month);
          },
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragEnd: (details) {
              final velocity = details.primaryVelocity ?? 0;
              if (velocity < -200) {
                monthNotifier.nextMonth();
              } else if (velocity > 200) {
                monthNotifier.previousMonth();
              }
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MonthSelectorHeader(
                    selectedYearMonth: month,
                    onPrevious: monthNotifier.previousMonth,
                    onNext: monthNotifier.nextMonth,
                    onResetCurrent: monthNotifier.resetToCurrentMonth,
                    onMonthSelected: monthNotifier.setMonth,
                  ),
                  const SizedBox(height: 12),
                  DashboardBudgetOverview(selectedYearMonth: month),
                  const DetectedTransactionBanner(),
                  if (showDetails) ...[
                    const SizedBox(height: 20),
                    summaryAsync.when(
                      loading: () => const AppLoadingState(
                        message: 'Memuat ringkasan bulan',
                        rows: 1,
                        padding: EdgeInsets.symmetric(vertical: 8),
                      ),
                      error: (_, _) => AppErrorState(
                        title: 'Ringkasan bulan gagal dimuat',
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        onRetry: () => ref.invalidate(
                          monthlyFinancialSummaryProvider(month),
                        ),
                      ),
                      data: (summary) => MonthSummaryRows(summary: summary),
                    ),
                    const NotificationPermissionBanner(),
                    DashboardCategoryBudgets(selectedYearMonth: month),
                    const SizedBox(height: 24),
                    DashboardRecentTransactions(selectedYearMonth: month),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
