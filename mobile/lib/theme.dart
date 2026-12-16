import "package:flutter/material.dart";
import "package:google_fonts/google_fonts.dart";

class AppColors {
  static const forest = Color(0xFF1E3A2B);
  static const cream = Color(0xFFF4F7F0);
  static const mandarin = Color(0xFFE8823D);
  static const sage = Color(0xFF8B9D83);
  static const ink = Color(0xFF2B2B26);
}

ThemeData buildAppTheme() {
  return ThemeData(
    scaffoldBackgroundColor: AppColors.cream,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.forest,
      primary: AppColors.forest,
      secondary: AppColors.mandarin,
    ),
    textTheme: GoogleFonts.interTextTheme().copyWith(
      headlineMedium: GoogleFonts.fraunces(
        fontSize: 26,
        fontWeight: FontWeight.w600,
        color: AppColors.forest,
      ),
      headlineSmall: GoogleFonts.fraunces(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.forest,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.forest,
      foregroundColor: AppColors.cream,
      titleTextStyle: GoogleFonts.fraunces(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.cream,
      ),
    ),
    useMaterial3: true,
  );
}
