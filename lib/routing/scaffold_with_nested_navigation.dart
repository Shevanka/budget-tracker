import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_routes.dart';

/// App scaffold hosting the tab content above a bottom bar with four tabs and
/// a central button that records a transaction.
class ScaffoldWithNestedNavigation extends StatelessWidget {
  const ScaffoldWithNestedNavigation({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    Widget tab(int index, IconData icon, IconData activeIcon, String label) {
      final selected = navigationShell.currentIndex == index;
      return Expanded(
        child: _NavigationTab(
          icon: selected ? activeIcon : icon,
          label: label,
          selected: selected,
          onTap: () => _onTap(index),
        ),
      );
    }

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            // Larger text would push the labels out of the fixed bar height.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: Row(
                children: [
                  tab(0, Icons.home_outlined, Icons.home, 'Beranda'),
                  tab(1, Icons.receipt_long_outlined, Icons.receipt_long,
                      'Transaksi'),
                  Expanded(
                    child: Center(
                      child: IconButton.filled(
                        onPressed: () =>
                            context.push(AppRoute.addTransaction.path),
                        tooltip: 'Catat transaksi',
                        icon: const Icon(Icons.add, size: 26),
                        style: IconButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: colors.onPrimary,
                          fixedSize: const Size.square(52),
                        ),
                      ),
                    ),
                  ),
                  tab(2, Icons.bar_chart_outlined, Icons.bar_chart, 'Laporan'),
                  tab(3, Icons.settings_outlined, Icons.settings, 'Setelan'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavigationTab extends StatelessWidget {
  const _NavigationTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      child: InkResponse(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
