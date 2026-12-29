import 'package:flutter/material.dart';

/// Semantic and palette color constants for the Budget Tracker app.
abstract final class AppColors {
  // Brand (emerald green)
  static const Color primarySeed = Color(0xFF006C4C);
  static const Color brandSoft = Color(0xFFE1F0E9);

  // Neutrals
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF3F6F4);
  static const Color ink = Color(0xFF14201B);
  static const Color muted = Color(0xFF5A675F);
  static const Color line = Color(0xFFDDE4DF);

  // Financial semantics. Spending is the normal case, so it uses the text
  // color; red is kept for problems and deletion.
  static const Color income = primarySeed;
  static const Color expense = ink;

  // Budget status thresholds (<80% safe, 80-99% warning, >=100% danger)
  static const Color budgetSafe = primarySeed;
  static const Color budgetWarning = Color(0xFF9E5400);
  static const Color budgetDanger = Color(0xFFC62828);

  // Category Palette (16 distinct colors for user custom categories)
  static const List<Color> categoryPalette = [
    Color(0xFFE53935), // Red
    Color(0xFFD81B60), // Pink
    Color(0xFF8E24AA), // Purple
    Color(0xFF5E35B1), // Deep Purple
    Color(0xFF3949AB), // Indigo
    Color(0xFF1E88E5), // Blue
    Color(0xFF039BE5), // Light Blue
    Color(0xFF00ACC1), // Cyan
    Color(0xFF00897B), // Teal
    Color(0xFF43A047), // Green
    Color(0xFF7CB342), // Light Green
    Color(0xFFFDD835), // Yellow
    Color(0xFFFB8C00), // Orange
    Color(0xFFF4511E), // Deep Orange
    Color(0xFF6D4C41), // Brown
    Color(0xFF546E7A), // Blue Grey
  ];
}
