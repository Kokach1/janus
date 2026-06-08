import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Core
  static const Color background = Color(0xFF141218);
  static const Color surface = Color(0xFF141218);
  static const Color surfaceDim = Color(0xFF141218);
  static const Color surfaceContainerLowest = Color(0xFF0F0D13);
  static const Color surfaceContainerLow = Color(0xFF1D1B20);
  static const Color surfaceContainer = Color(0xFF211F24);
  static const Color surfaceContainerHigh = Color(0xFF2B292F);
  static const Color surfaceContainerHighest = Color(0xFF36343A);
  static const Color surfaceVariant = Color(0xFF36343A);
  static const Color surfaceBright = Color(0xFF3B383E);

  // Primary system
  static const Color primary = Color(0xFFCFBCFF);
  static const Color primaryContainer = Color(0xFF6750A4);
  static const Color onPrimary = Color(0xFF381E72);
  static const Color onPrimaryContainer = Color(0xFFE0D2FF);
  static const Color inversePrimary = Color(0xFF6750A4);

  // Secondary system
  static const Color secondary = Color(0xFFCDC0E9);
  static const Color secondaryContainer = Color(0xFF4D4465);
  static const Color onSecondary = Color(0xFF342B4B);
  static const Color onSecondaryContainer = Color(0xFFBFB2DA);

  // Tertiary system
  static const Color tertiary = Color(0xFFE7C365);
  static const Color tertiaryContainer = Color(0xFFC9A74D);
  static const Color onTertiary = Color(0xFF3E2E00);

  // Error system
  static const Color error = Color(0xFFFFB4AB);
  static const Color errorContainer = Color(0xFF93000A);
  static const Color onError = Color(0xFF690005);
  static const Color onErrorContainer = Color(0xFFFFDAD6);

  // On-surface
  static const Color onSurface = Color(0xFFE6E0E9);
  static const Color onBackground = Color(0xFFE6E0E9);
  static const Color onSurfaceVariant = Color(0xFFCBC4D2);
  static const Color outline = Color(0xFF948E9C);
  static const Color outlineVariant = Color(0xFF494551);

  // Custom accent colors
  static const Color violetCore = Color(0xFFCE3FFF);
  static const Color mintCore = Color(0xFF00FFA3);

  // Inverse
  static const Color inverseSurface = Color(0xFFE6E0E9);
  static const Color inverseOnSurface = Color(0xFF322F35);
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        primaryContainer: AppColors.primaryContainer,
        onPrimary: AppColors.onPrimary,
        onPrimaryContainer: AppColors.onPrimaryContainer,
        secondary: AppColors.secondary,
        secondaryContainer: AppColors.secondaryContainer,
        onSecondary: AppColors.onSecondary,
        onSecondaryContainer: AppColors.onSecondaryContainer,
        tertiary: AppColors.tertiary,
        tertiaryContainer: AppColors.tertiaryContainer,
        onTertiary: AppColors.onTertiary,
        error: AppColors.error,
        errorContainer: AppColors.errorContainer,
        onError: AppColors.onError,
        onErrorContainer: AppColors.onErrorContainer,
        surface: AppColors.surface,
        onSurface: AppColors.onSurface,
        onSurfaceVariant: AppColors.onSurfaceVariant,
        outline: AppColors.outline,
        outlineVariant: AppColors.outlineVariant,
        inverseSurface: AppColors.inverseSurface,
        inversePrimary: AppColors.inversePrimary,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.spaceGrotesk(
          fontSize: 48,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.96,
          height: 1.1,
          color: AppColors.onSurface,
        ),
        displayMedium: GoogleFonts.spaceGrotesk(
          fontSize: 32,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.32,
          height: 1.2,
          color: AppColors.onSurface,
        ),
        displaySmall: GoogleFonts.spaceGrotesk(
          fontSize: 24,
          fontWeight: FontWeight.w500,
          letterSpacing: 0,
          height: 1.3,
          color: AppColors.onSurface,
        ),
        headlineMedium: GoogleFonts.spaceGrotesk(
          fontSize: 20,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.4,
          height: 1.0,
          color: AppColors.onSurface,
        ),
        labelSmall: GoogleFonts.spaceGrotesk(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.6,
          height: 1.0,
          color: AppColors.onSurfaceVariant,
        ),
        bodyLarge: GoogleFonts.manrope(
          fontSize: 18,
          fontWeight: FontWeight.w400,
          height: 1.6,
          color: AppColors.onSurface,
        ),
        bodyMedium: GoogleFonts.manrope(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          height: 1.6,
          color: AppColors.onSurface,
        ),
        bodySmall: GoogleFonts.manrope(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.5,
          color: AppColors.onSurfaceVariant,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.spaceGrotesk(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.violetCore,
          letterSpacing: 1.5,
        ),
        iconTheme: const IconThemeData(color: AppColors.violetCore),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        selectedItemColor: AppColors.violetCore,
        unselectedItemColor: AppColors.outline,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.violetCore,
        foregroundColor: Colors.white,
        elevation: 8,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceContainer,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
      ),
    );
  }
}
