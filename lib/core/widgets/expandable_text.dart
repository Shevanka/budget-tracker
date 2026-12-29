import 'package:flutter/material.dart';

/// Quiet block that shows its [text] after the title is tapped.
class ExpandableText extends StatelessWidget {
  const ExpandableText({super.key, required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        minTileHeight: 48,
        tilePadding: const EdgeInsets.symmetric(horizontal: 14),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        iconColor: colors.onSurfaceVariant,
        collapsedIconColor: colors.onSurfaceVariant,
        title: Text(
          title,
          style: theme.textTheme.labelMedium
              ?.copyWith(color: colors.onSurfaceVariant),
        ),
        children: [Text(text, style: theme.textTheme.bodySmall)],
      ),
    );
  }
}
