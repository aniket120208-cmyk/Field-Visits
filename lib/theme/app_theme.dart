import 'package:flutter/material.dart';

abstract final class AppColors {
  static const ink = Color(0xFF1D2A23);
  static const inkSoft = Color(0xFF5C6760);
  static const inkFaint = Color(0xFF8B938D);
  static const forest = Color(0xFF1F5C45);
  static const forestDark = Color(0xFF153F30);
  static const forestTint = Color(0xFFE3EFE8);
  static const moss = Color(0xFF89A896);
  static const paper = Color(0xFFF6F2E9);
  static const paperDeep = Color(0xFFEDE6D9);
  static const card = Color(0xFFFFFDF8);
  static const line = Color(0xFFE7E0D3);
  static const lineStrong = Color(0xFFD6CEBE);
  static const amber = Color(0xFFA8650D);
  static const amberBg = Color(0xFFFBEFD8);
  static const amberLine = Color(0xFFEFD9AD);
  static const rust = Color(0xFFB4573B);
  static const rustBg = Color(0xFFF9E9E1);
  static const rustLine = Color(0xFFEFCDBD);
  static const green = Color(0xFF21694B);
  static const greenBg = Color(0xFFE2F0E7);
  static const blue = Color(0xFF2C5E7A);
  static const blueBg = Color(0xFFE4EEF4);
  static const slate = Color(0xFF5B6470);
  static const slateBg = Color(0xFFECEDEF);
  static const terracotta = Color(0xFFD46A46);
  static const gold = Color(0xFFE2B45A);
  static const deskTop = Color(0xFFEAE3D6);
  static const deskBottom = Color(0xFFDED5C5);
}

ThemeData buildAppTheme() {
  final colorScheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.forest,
        brightness: Brightness.light,
      ).copyWith(
        primary: AppColors.forest,
        onPrimary: Colors.white,
        secondary: AppColors.terracotta,
        onSecondary: Colors.white,
        surface: AppColors.paper,
        onSurface: AppColors.ink,
        error: AppColors.rust,
        onError: Colors.white,
        outline: AppColors.lineStrong,
        outlineVariant: AppColors.line,
        surfaceContainerLowest: AppColors.card,
        surfaceContainerLow: AppColors.card,
        surfaceContainer: AppColors.paper,
        surfaceContainerHigh: AppColors.paperDeep,
        surfaceContainerHighest: AppColors.paperDeep,
      );

  const bodyTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: 'InstrumentSerif',
      fontSize: 54,
      height: 1.02,
      color: AppColors.ink,
    ),
    displayMedium: TextStyle(
      fontFamily: 'InstrumentSerif',
      fontSize: 44,
      height: 1.04,
      color: AppColors.ink,
    ),
    headlineSmall: TextStyle(
      fontSize: 22,
      height: 1.25,
      fontWeight: FontWeight.w800,
      color: AppColors.ink,
      letterSpacing: -0.4,
    ),
    titleLarge: TextStyle(
      fontSize: 18,
      height: 1.3,
      fontWeight: FontWeight.w800,
      color: AppColors.ink,
      letterSpacing: -0.25,
    ),
    titleMedium: TextStyle(
      fontSize: 15.5,
      height: 1.35,
      fontWeight: FontWeight.w800,
      color: AppColors.ink,
      letterSpacing: -0.1,
    ),
    bodyLarge: TextStyle(
      fontSize: 15,
      height: 1.5,
      fontWeight: FontWeight.w500,
      color: AppColors.ink,
    ),
    bodyMedium: TextStyle(
      fontSize: 13.5,
      height: 1.5,
      fontWeight: FontWeight.w500,
      color: AppColors.inkSoft,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      height: 1.45,
      fontWeight: FontWeight.w600,
      color: AppColors.inkSoft,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      height: 1.2,
      fontWeight: FontWeight.w800,
      color: AppColors.ink,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      height: 1.2,
      fontWeight: FontWeight.w700,
      color: AppColors.inkSoft,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.paper,
    fontFamily: 'Manrope',
    textTheme: bodyTheme,
    splashFactory: InkRipple.splashFactory,
    highlightColor: AppColors.forest.withValues(alpha: 0.06),
    splashColor: AppColors.forest.withValues(alpha: 0.08),
    dividerColor: AppColors.line,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: AppColors.ink,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColors.forest,
      selectionColor: AppColors.forest.withValues(alpha: 0.18),
      selectionHandleColor: AppColors.forest,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      hintStyle: TextStyle(
        color: AppColors.inkFaint.withValues(alpha: 0.85),
        fontWeight: FontWeight.w500,
        fontSize: 14.5,
      ),
      errorStyle: const TextStyle(
        color: AppColors.rust,
        fontWeight: FontWeight.w600,
        fontSize: 12,
        height: 1.4,
      ),
      border: _inputBorder(AppColors.line),
      enabledBorder: _inputBorder(AppColors.line),
      focusedBorder: _inputBorder(AppColors.forest, width: 1.6),
      errorBorder: _inputBorder(AppColors.rustLine, width: 1.3),
      focusedErrorBorder: _inputBorder(AppColors.rust, width: 1.6),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.forest,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.forest.withValues(alpha: 0.45),
        disabledForegroundColor: Colors.white.withValues(alpha: 0.85),
        minimumSize: const Size.fromHeight(56),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontSize: 15.5,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.1,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.forest,
        minimumSize: const Size(44, 40),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: AppColors.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      elevation: 0,
      insetPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentTextStyle: const TextStyle(
        fontFamily: 'Manrope',
        color: Colors.white,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.card,
      modalBackgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.forest,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(10),
      ),
      textStyle: const TextStyle(
        fontFamily: 'Manrope',
        color: Colors.white,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      waitDuration: const Duration(milliseconds: 500),
    ),
  );
}

OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: BorderSide(color: color, width: width),
  );
}
