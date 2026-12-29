import 'package:flutter/material.dart';

/// Says what is loading above grey rows that hold the place of the content.
class AppLoadingState extends StatelessWidget {
  const AppLoadingState({
    super.key,
    this.message = 'Memuat data',
    this.rows = 3,
    this.padding = const EdgeInsets.all(20),
  });

  /// What is being loaded, e.g. "Memuat transaksi November".
  final String message;

  /// Number of placeholder rows.
  final int rows;

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.surfaceContainerLow;

    Widget bar(double width, double height) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
          ),
        );

    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            for (var i = 0; i < rows; i++)
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          bar(120, 14),
                          const SizedBox(height: 8),
                          bar(80, 12),
                        ],
                      ),
                    ),
                    bar(72, 14),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
