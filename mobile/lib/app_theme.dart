import "package:flutter/material.dart";
import "theme.dart";

class AppThemes {
  static const _cream = Color(0xFFF4F7F0);
  static const _darkBg = Color(0xFF101713);
  static const _darkCard = Color(0xFF1A241E);
  static const _darkPrimary = Color(0xFF6DBB93);

  static ThemeData light() {
    final s = ColorScheme.fromSeed(
      seedColor: AppColors.forest,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.forest,
      onPrimary: Colors.white,
      secondary: AppColors.mandarin,
      surface: Colors.white,
      onSurface: AppColors.ink,
      outline: AppColors.sage,
    );
    return _base(s, _cream, AppColors.forest);
  }

  static ThemeData dark() {
    final s = ColorScheme.fromSeed(
      seedColor: AppColors.forest,
      brightness: Brightness.dark,
    ).copyWith(
      primary: _darkPrimary,
      onPrimary: const Color(0xFF08140D),
      secondary: AppColors.mandarin,
      surface: _darkCard,
      onSurface: const Color(0xFFE6ECE7),
      outline: AppColors.sage,
    );
    return _base(s, _darkBg, const Color(0xFF16201A));
  }

  static ThemeData _base(ColorScheme s, Color bg, Color appBar) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: s,
      scaffoldBackgroundColor: bg,
      appBarTheme: AppBarTheme(
        backgroundColor: appBar,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      drawerTheme: DrawerThemeData(backgroundColor: s.surface),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: s.surface,
        selectedItemColor: s.primary,
        unselectedItemColor: s.onSurface.withValues(alpha: 0.5),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: s.primary,
          foregroundColor: s.onPrimary,
        ),
      ),
    );
  }
}