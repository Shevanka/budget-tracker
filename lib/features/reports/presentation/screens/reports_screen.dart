import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/year_month_utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../dashboard/presentation/widgets/month_selector_header.dart';
import '../../domain/models/date_range_filter.dart';
import '../../providers/reports_provider.dart';
import '../widgets/category_composition.dart';
import '../widgets/spending_bar_chart.dart';

/// Where the money went in a month, a week, or a chosen range of dates.
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(reportsFilterProvider);
    final report = ref.watch(currentCategorySpendingReportProvider);
    final overTime = ref.watch(currentSpendingOverTimeProvider);

    void reload() {
      ref.invalidate(categorySpendingReportProvider);
      ref.invalidate(spendingOverTimeProvider);
    }

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => reload(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Laporan',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 8),
                _PeriodPicker(filter: filter),
                const SizedBox(height: 12),
                report.when(
                  loading: () => AppLoadingState(
                    message: 'Memuat laporan ${filter.label}',
                    rows: 4,
                    padding: EdgeInsets.zero,
                  ),
                  error: (_, _) => AppErrorState(
                    title: 'Laporan gagal dimuat',
                    message: 'Data transaksi Anda tetap tersimpan di ponsel. '
                        'Coba muat ulang laporan ini.',
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    onRetry: reload,
                  ),
                  data: (report) => report.isEmpty
                      ? const AppEmptyState(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          icon: Icons.bar_chart_outlined,
                          title: 'Belum ada pengeluaran',
                          message: 'Pengeluaran yang dicatat di periode ini '
                              'akan muncul di sini.',
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            BigAmount(
                              label: 'Total keluar',
                              amount: report.totalExpense,
                            ),
                            const SizedBox(height: 16),
                            CategoryComposition(report: report),
                            const SizedBox(height: 24),
                            overTime.when(
                              loading: () => const AppLoadingState(
                                message: 'Memuat pengeluaran harian',
                                rows: 1,
                                padding: EdgeInsets.zero,
                              ),
                              error: (_, _) => AppErrorState(
                                title: 'Pengeluaran harian gagal dimuat',
                                padding: EdgeInsets.zero,
                                onRetry: reload,
                              ),
                              data: (report) =>
                                  SpendingBarChart(report: report),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Switches between month, week, and range, with the controls of each.
class _PeriodPicker extends ConsumerWidget {
  const _PeriodPicker({required this.filter});

  final DateRangeFilter filter;

  static const String _last7Days = '7 hari terakhir';
  static const String _last30Days = '30 hari terakhir';
  static const String _thisYear = 'Tahun ini';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(reportsFilterProvider.notifier);

    void selectRange(String label) {
      final now = DateTime.now();
      final (start, end) = switch (label) {
        _last7Days => (DateTime(now.year, now.month, now.day - 6), now),
        _last30Days => (DateTime(now.year, now.month, now.day - 29), now),
        _ => (DateTime(now.year), DateTime(now.year, 12, 31)),
      };
      notifier.setCustom(start, end, label);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppChoiceChips<DateRangeType>(
          values: DateRangeType.values,
          labelOf: (type) => switch (type) {
            DateRangeType.month => 'Bulan',
            DateRangeType.week => 'Minggu',
            DateRangeType.custom => 'Pilih tanggal',
          },
          selected: filter.type,
          onSelected: (type) {
            if (type == filter.type) return;
            switch (type) {
              case DateRangeType.month:
                notifier.resetToCurrentMonth();
              case DateRangeType.week:
                notifier.setWeek();
              case DateRangeType.custom:
                selectRange(_last30Days);
            }
          },
        ),
        const SizedBox(height: 4),
        switch (filter.type) {
          DateRangeType.month => MonthSelectorHeader(
              selectedYearMonth:
                  filter.yearMonth ?? YearMonthUtils.currentYearMonth(),
              onPrevious: notifier.previousMonth,
              onNext: notifier.nextMonth,
              onResetCurrent: notifier.resetToCurrentMonth,
              onMonthSelected: notifier.setMonth,
            ),
          DateRangeType.week => PeriodSelector(
              label: filter.label,
              onPrevious: notifier.previousWeek,
              onNext: notifier.nextWeek,
              previousTooltip: 'Minggu sebelumnya',
              nextTooltip: 'Minggu berikutnya',
              resetLabel: 'Kembali ke minggu ini',
              onReset: filter.isCurrent ? null : notifier.resetToCurrentWeek,
            ),
          DateRangeType.custom => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FieldTile(
                  label: 'Rentang tanggal',
                  value: filter.label,
                  icon: Icons.calendar_today_outlined,
                  onTap: () => _pickRange(context, notifier),
                ),
                const SizedBox(height: 4),
                AppChoiceChips<String>(
                  values: const [_last7Days, _last30Days, _thisYear],
                  labelOf: (label) => label,
                  selected: filter.label,
                  onSelected: selectRange,
                ),
              ],
            ),
        },
      ],
    );
  }

  Future<void> _pickRange(
    BuildContext context,
    ReportsFilterNotifier notifier,
  ) async {
    final picked = await showDateRangePicker(
      context: context,
      // The filter keeps calendar days in UTC, so they must not be converted.
      initialDateRange: DateTimeRange(
        start: DateUtils.dateOnly(filter.startDate),
        end: DateUtils.dateOnly(filter.endDate),
      ),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035, 12, 31),
      helpText: 'Pilih rentang tanggal',
      saveText: 'Pakai',
    );
    if (picked != null) notifier.setCustom(picked.start, picked.end);
  }
}
