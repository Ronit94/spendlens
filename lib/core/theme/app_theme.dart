import 'package:flutter/material.dart';

class AppColors {
  // Primary brand palette (Deep Teal & Mint)
  static const Color background = Color(0xFF09221F);
  static const Color backgroundSecondary = Color(0xFF061816);
  static const Color cardBackground = Color(0xFF0C3833);
  static const Color cardSurface = Color(0xFF0F443E);
  
  // Accents
  static const Color mintAccent = Color(0xFF5FE3A1);
  static const Color mintButton = Color(0xFF9DF2C8);
  static const Color mintButtonHover = Color(0xFFB5F6D6);
  static const Color darkGreenText = Color(0xFF062E25);
  
  // Typography
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF93B9B4);
  static const Color textMuted = Color(0xFF6E918C);
  
  // UI Elements
  static const Color dotInactive = Color(0x38FFFFFF);
  static const Color divider = Color(0x1A5FE3A1);
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.mintAccent,
        secondary: AppColors.mintButton,
        surface: AppColors.cardBackground,
      ),
      fontFamily: 'Inter',
      useMaterial3: true,
    );
  }
}
