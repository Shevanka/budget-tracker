import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Darkens a category colour just enough to reach 3:1 contrast against
/// [AppColors.surface], so light choices such as yellow stay visible as icons
/// and chart segments.
Color readableCategoryColor(Color color) {
  const minContrast = 3.0;
  final background = AppColors.surface.computeLuminance() + 0.05;
  var hsl = HSLColor.fromColor(color);
  while (background / (hsl.toColor().computeLuminance() + 0.05) < minContrast &&
      hsl.lightness > 0) {
    hsl = hsl.withLightness((hsl.lightness - 0.02).clamp(0.0, 1.0));
  }
  return hsl == HSLColor.fromColor(color) ? color : hsl.toColor();
}
