import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_custom_colors.dart';

/// Central Material 3 light theme configuration for the Budget Tracker app.
///
/// Text roles: displaySmall for the one big amount on a screen, titleLarge for
/// screen titles, titleMedium for sections, titleSmall for emphasised body
/// text, bodyMedium for body text, bodySmall and labelMedium for small text,
/// labelSmall for the navigation bar.
abstract final class AppTheme {
  static const String fontFamily = 'PlusJakartaSans';

  static const double fieldRadius = 14;

  static TextStyle _text(
    double size,
    double lineHeight, {
    FontWeight weight = FontWeight.w400,
    double spacing = 0,
  }) =>
      TextStyle(
        fontFamily: fontFamily,
        fontSize: size,
        height: lineHeight / size,
        fontWeight: weight,
        letterSpacing: spacing,
        color: AppColors.ink,
      );

  static final TextTheme _textTheme = TextTheme(
    displaySmall: _text(40, 48, weight: FontWeight.w700, spacing: -0.8),
    titleLarge: _text(22, 28, weight: FontWeight.w600, spacing: -0.22),
    titleMedium: _text(17, 24, weight: FontWeight.w600),
    titleSmall: _text(15, 22, weight: FontWeight.w600),
    bodyLarge: _text(15, 22),
    bodyMedium: _text(15, 22),
    bodySmall: _text(13, 18),
    labelLarge: _text(15, 22, weight: FontWeight.w600),
    labelMedium: _text(13, 18, weight: FontWeight.w600),
    labelSmall: _text(11, 14, weight: FontWeight.w500),
  );

  static InputBorder _fieldBorder([BorderSide side = BorderSide.none]) =>
      _FilledFieldBorder(
        borderRadius: BorderRadius.circular(fieldRadius),
        borderSide: side,
      );

  static final ThemeData lightTheme = () {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primarySeed,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.primarySeed,
      onPrimary: Colors.white,
      primaryContainer: AppColors.brandSoft,
      onPrimaryContainer: AppColors.ink,
      secondaryContainer: AppColors.brandSoft,
      onSecondaryContainer: AppColors.ink,
      surface: AppColors.background,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.muted,
      surfaceContainerLowest: AppColors.background,
      surfaceContainerLow: AppColors.surface,
      surfaceContainer: AppColors.surface,
      surfaceContainerHigh: AppColors.background,
      surfaceContainerHighest: AppColors.line,
      outlineVariant: AppColors.line,
      error: AppColors.budgetDanger,
      onError: Colors.white,
      inverseSurface: AppColors.ink,
      onInverseSurface: Colors.white,
      inversePrimary: const Color(0xFF8FD8BA),
    );

    final buttonShape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    const buttonSize = Size(48, 52);
    const buttonPadding = EdgeInsets.symmetric(horizontal: 20, vertical: 14);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      textTheme: _textTheme,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        titleSpacing: 4,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.ink,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: _textTheme.titleMedium,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: EdgeInsets.zero,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: AppColors.ink,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: AppColors.primarySeed,
          textStyle: _textTheme.labelLarge,
          shape: buttonShape,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          textStyle: _textTheme.labelLarge,
          shape: buttonShape,
          padding: buttonPadding,
        ),
      ),
      // The secondary button: a quiet surface instead of an outline.
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.ink,
          side: BorderSide.none,
          textStyle: _textTheme.labelLarge,
          shape: buttonShape,
          padding: buttonPadding,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        // Floating labels are drawn at 75%, so 17 is shown as 13.
        labelStyle: _textTheme.bodySmall?.copyWith(
          fontSize: 17,
          color: AppColors.muted,
        ),
        hintStyle: _textTheme.bodyMedium?.copyWith(color: AppColors.muted),
        errorStyle: _textTheme.bodySmall?.copyWith(
          color: AppColors.budgetDanger,
        ),
        errorMaxLines: 3,
        border: _fieldBorder(),
        enabledBorder: _fieldBorder(),
        focusedBorder: _fieldBorder(
          const BorderSide(color: AppColors.primarySeed, width: 2),
        ),
        errorBorder: _fieldBorder(
          const BorderSide(color: AppColors.budgetDanger, width: 1.5),
        ),
        focusedErrorBorder: _fieldBorder(
          const BorderSide(color: AppColors.budgetDanger, width: 2),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.primarySeed
              : const Color(0xFF7F8B84),
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: _textTheme.titleLarge,
        contentTextStyle:
            _textTheme.bodyMedium?.copyWith(color: AppColors.muted),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: _textTheme.bodyMedium?.copyWith(color: Colors.white),
        actionTextColor: colorScheme.inversePrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        horizontalTitleGap: 14,
        minVerticalPadding: 11,
        minLeadingWidth: 24,
        iconColor: AppColors.ink,
        titleTextStyle: _textTheme.titleSmall,
        subtitleTextStyle:
            _textTheme.bodySmall?.copyWith(color: AppColors.muted),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.line,
        thickness: 1,
        space: 1,
      ),
      extensions: const <ThemeExtension<dynamic>>[
        AppCustomColors(
          income: AppColors.income,
          expense: AppColors.expense,
          budgetSafe: AppColors.budgetSafe,
          budgetWarning: AppColors.budgetWarning,
          budgetDanger: AppColors.budgetDanger,
        ),
      ],
    );
  }();
}

/// Rounded border that keeps the label inside the filled field. A regular
/// [OutlineInputBorder] places the label on top of the border line.
class _FilledFieldBorder extends OutlineInputBorder {
  const _FilledFieldBorder({super.borderSide, super.borderRadius});

  @override
  bool get isOutline => false;

  @override
  _FilledFieldBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
  }) =>
      _FilledFieldBorder(
        borderSide: borderSide ?? this.borderSide,
        borderRadius: borderRadius ?? this.borderRadius,
      );
}
