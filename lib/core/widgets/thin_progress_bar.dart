import 'package:flutter/material.dart';

/// Rounded bar filled up to [ratio]. Decorative: put the value in text or in
/// the semantics of the parent.
class ThinProgressBar extends StatelessWidget {
  const ThinProgressBar({
    super.key,
    required this.ratio,
    required this.color,
    this.height = 6,
  });

  final double ratio;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height / 2);

    return ExcludeSemantics(
      child: Container(
        height: height,
        width: double.infinity,
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.outlineVariant,
          borderRadius: radius,
        ),
        child: AnimatedFractionallySizedBox(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          widthFactor: ratio.clamp(0.0, 1.0),
          child: DecoratedBox(
            decoration: BoxDecoration(color: color, borderRadius: radius),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}
