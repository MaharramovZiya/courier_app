import 'package:flutter/material.dart';

/// Centralized Material 3 light/dark design system for the courier app.
abstract final class AppTheme {
  static const Color _lightBackground = Color(0xFFF6F7FB);
  static const Color _lightSurface = Color(0xFFFFFFFF);
  static const Color _lightSurfaceLow = Color(0xFFF1F3F8);
  static const Color _lightSurfaceHigh = Color(0xFFE7EAF2);
  static const Color _lightInk = Color(0xFF141722);
  static const Color _lightMuted = Color(0xFF667085);
  static const Color _lightOutline = Color(0xFFE4E7EC);
  static const Color _lightViolet = Color(0xFF7C5CFC);
  static const Color _lightRose = Color(0xFFF04D79);

  static const Color _darkBackground = Color(0xFF0E1117);
  static const Color _darkSurface = Color(0xFF171B24);
  static const Color _darkSurfaceLow = Color(0xFF1D222E);
  static const Color _darkSurfaceHigh = Color(0xFF272E3D);
  static const Color _darkText = Color(0xFFF3F5F9);
  static const Color _darkMuted = Color(0xFF98A2B3);
  static const Color _darkOutline = Color(0xFF2A3142);
  static const Color _darkViolet = Color(0xFF9A84FF);
  static const Color _darkRose = Color(0xFFF46B92);

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: _lightInk,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFECE9FF),
      onPrimaryContainer: Color(0xFF2A1C6B),
      secondary: _lightViolet,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFF1EDFF),
      onSecondaryContainer: Color(0xFF34228A),
      tertiary: _lightRose,
      onTertiary: Colors.white,
      tertiaryContainer: Color(0xFFFFE9F0),
      onTertiaryContainer: Color(0xFF7A1233),
      error: Color(0xFFD92D20),
      onError: Colors.white,
      errorContainer: Color(0xFFFEE4E2),
      onErrorContainer: Color(0xFF7A271A),
      surface: _lightBackground,
      onSurface: _lightInk,
      onSurfaceVariant: _lightMuted,
      outline: Color(0xFFD0D5DD),
      outlineVariant: _lightOutline,
      shadow: Color(0x14141722),
      scrim: Colors.black54,
      inverseSurface: _lightInk,
      onInverseSurface: Colors.white,
      inversePrimary: _darkViolet,
      surfaceContainerLowest: _lightSurface,
      surfaceContainerLow: _lightSurfaceLow,
      surfaceContainer: _lightSurfaceLow,
      surfaceContainerHigh: _lightSurfaceHigh,
      surfaceContainerHighest: _lightSurfaceHigh,
    );

    return _buildTheme(scheme, isDark: false);
  }

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: _darkViolet,
      onPrimary: Color(0xFF0E1117),
      primaryContainer: Color(0xFF272047),
      onPrimaryContainer: Color(0xFFE7E0FF),
      secondary: _darkRose,
      onSecondary: Color(0xFF0E1117),
      secondaryContainer: Color(0xFF3A1C29),
      onSecondaryContainer: Color(0xFFFFD9E4),
      tertiary: Color(0xFF34D399),
      onTertiary: Color(0xFF07251B),
      tertiaryContainer: Color(0xFF132E25),
      onTertiaryContainer: Color(0xFFA7F3D0),
      error: Color(0xFFF97066),
      onError: Color(0xFF2C0B0E),
      errorContainer: Color(0xFF3F1518),
      onErrorContainer: Color(0xFFFECDCA),
      surface: _darkBackground,
      onSurface: _darkText,
      onSurfaceVariant: _darkMuted,
      outline: Color(0xFF3B4459),
      outlineVariant: _darkOutline,
      shadow: Colors.black,
      scrim: Colors.black87,
      inverseSurface: _darkText,
      onInverseSurface: _darkBackground,
      inversePrimary: _lightViolet,
      surfaceContainerLowest: _darkSurface,
      surfaceContainerLow: _darkSurfaceLow,
      surfaceContainer: _darkSurfaceLow,
      surfaceContainerHigh: _darkSurfaceHigh,
      surfaceContainerHighest: _darkSurfaceHigh,
    );

    return _buildTheme(scheme, isDark: true);
  }

  static ThemeData _buildTheme(ColorScheme scheme, {required bool isDark}) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: scheme.brightness,
      scaffoldBackgroundColor: scheme.surface,
    );

    final textTheme = base.textTheme.copyWith(
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleSmall: base.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: isDark ? 4 : 6,
        highlightElevation: 8,
        shape: const StadiumBorder(),
        extendedTextStyle: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.1,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outlineVariant),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: scheme.surfaceContainerLowest,
        selectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
        showCheckmark: false,
        side: BorderSide(color: scheme.outlineVariant),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        labelStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: scheme.onSurfaceVariant,
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: scheme.onPrimary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.secondary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.7),
        thickness: 1,
        space: 1,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        dragHandleColor: scheme.outline,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? scheme.surfaceContainerHigh : _lightInk,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
