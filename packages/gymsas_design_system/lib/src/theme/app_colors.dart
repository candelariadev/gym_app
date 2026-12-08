import 'package:flutter/material.dart';

class AppColors {
  const AppColors({
    required this.primary,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.error,
    required this.success,
  });

  final Color primary;
  final Color secondary;
  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color error;
  final Color success;

  static const defaultPalette = AppColors(
    primary: Color(0xFF456216),
    secondary: Color(0xFF346345),
    background: Color(0xFFF5F7F0),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF152118),
    textSecondary: Color(0xFF4C6151),
    border: Color(0xFFD5DFD3),
    error: Color(0xFFA02F35),
    success: Color(0xFF2E7D5B),
  );
}
