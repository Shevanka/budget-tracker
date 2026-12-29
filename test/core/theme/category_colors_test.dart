import 'package:budget_tracker/core/theme/app_colors.dart';
import 'package:budget_tracker/core/theme/category_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  final hi = x > y ? x : y, lo = x > y ? y : x;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('every palette colour stays visible as an icon on the surface', () {
    for (final color in AppColors.categoryPalette) {
      expect(
        _contrast(readableCategoryColor(color), AppColors.surface),
        greaterThanOrEqualTo(3.0),
        reason: '$color',
      );
    }
  });

  test('leaves colours that are already readable unchanged', () {
    const purple = Color(0xFF8E24AA);
    expect(readableCategoryColor(purple), purple);
  });
}
