import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static ThemeData light({AppColors palette = AppColors.defaultPalette}) =>
      _build(palette, Brightness.light);

  static ThemeData dark({AppColors palette = AppColors.defaultPalette}) =>
      _build(palette, Brightness.dark);

  static Color _ink(Color background) =>
      background.computeLuminance() > .179 ? Colors.black : Colors.white;

  static ThemeData _build(AppColors palette, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final gymzas = palette.primary == AppColors.defaultPalette.primary;
    final seed = ColorScheme.fromSeed(
      seedColor: palette.primary,
      secondary: dark ? null : palette.secondary,
      brightness: brightness,
    );
    final primary = dark
        ? (gymzas ? const Color(0xFFC9F73A) : seed.primary)
        : palette.primary;
    final background = dark ? const Color(0xFF0A0F0B) : palette.background;
    final surface = dark ? const Color(0xFF121A14) : palette.surface;
    final ink = dark ? const Color(0xFFF2F6EC) : palette.textPrimary;
    final muted = dark ? const Color(0xFFACBDAE) : palette.textSecondary;
    final border = dark ? const Color(0xFF344237) : palette.border;
    final colorScheme = seed.copyWith(
      primary: primary,
      onPrimary: _ink(primary),
      primaryFixed: gymzas ? const Color(0xFFC9F73A) : seed.primaryFixed,
      onPrimaryFixed: gymzas ? const Color(0xFF131A05) : seed.onPrimaryFixed,
      primaryContainer: gymzas
          ? (dark ? const Color(0xFF334420) : const Color(0xFFE0F4AD))
          : seed.primaryContainer,
      onPrimaryContainer: gymzas
          ? (dark ? const Color(0xFFDAF4AE) : const Color(0xFF25370A))
          : seed.onPrimaryContainer,
      secondaryContainer: gymzas
          ? (dark ? const Color(0xFF203B29) : const Color(0xFFE0EEDB))
          : seed.secondaryContainer,
      onSecondaryContainer: gymzas
          ? (dark ? const Color(0xFFEDF7E7) : const Color(0xFF152B19))
          : seed.onSecondaryContainer,
      onSecondary: _ink(seed.secondary),
      tertiary: dark ? seed.tertiary : palette.success,
      onTertiary: _ink(dark ? seed.tertiary : palette.success),
      error: dark ? seed.error : palette.error,
      onError: _ink(dark ? seed.error : palette.error),
      surface: surface,
      onSurface: ink,
      onSurfaceVariant: muted,
      surfaceContainerHighest: dark
          ? const Color(0xFF223026)
          : Color.alphaBlend(primary.withValues(alpha: .06), surface),
      outlineVariant: border,
    );

    final typography = Typography.material2021(colorScheme: colorScheme);
    final text = dark ? typography.white : typography.black;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: ink,
        centerTitle: false,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleLarge?.copyWith(
          color: ink,
          fontSize: 21,
          fontWeight: FontWeight.w800,
          letterSpacing: -.5,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: muted,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
        elevation: 0,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: colorScheme.primaryFixed,
          selectedForegroundColor: colorScheme.onPrimaryFixed,
          backgroundColor: surface,
          foregroundColor: ink,
          side: BorderSide(color: border),
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: TextStyle(color: muted),
        labelStyle: TextStyle(color: ink),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 22,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: primary, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.error),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          minimumSize: const Size.fromHeight(60),
          backgroundColor: primary,
          foregroundColor: colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: text.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          color: ink,
          height: 1.1,
        ),
        headlineSmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: ink,
        ),
        bodyLarge: TextStyle(fontSize: 16, color: ink),
        bodyMedium: TextStyle(fontSize: 13, color: muted, height: 1.4),
      ),
    );
  }
}
