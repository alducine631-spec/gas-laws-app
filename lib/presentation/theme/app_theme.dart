import 'package:material_ui/material_ui.dart';

/// Identidad visual científica y termodinámica basada en Material 3.
abstract final class AppTheme {
  static const Color primaryNavy = Color(0xFF0F3D5E);
  static const Color secondaryTeal = Color(0xFF0D8A9E);
  static const Color thermalAmber = Color(0xFFD97706);
  static const Color surfaceIce = Color(0xFFF4F7FA);
  static const Color cardBorder = Color(0xFFD8E2EC);
  static const Color successGreen = Color(0xFF15803D);
  static const Color successSurface = Color(0xFFECFDF3);
  static const Color warningSurface = Color(0xFFFFFBEB);
  static const Color warningBorder = Color(0xFFF59E0B);
  static const Color errorRed = Color(0xFFB91C1C);
  static const Color errorSurface = Color(0xFFFEF2F2);
  static const Color inkPrimary = Color(0xFF102A43);
  static const Color inkSecondary = Color(0xFF486581);

  static const List<String> mathFontFallback = <String>[
    'MathFallback',
    'Noto Sans',
    'sans-serif',
  ];

  static ThemeData light() {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: primaryNavy,
      primary: primaryNavy,
      secondary: secondaryTeal,
      tertiary: thermalAmber,
      error: errorRed,
      surface: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      fontFamilyFallback: mathFontFallback,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: surfaceIce,
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Roboto',
          fontFamilyFallback: mathFontFallback,
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.15,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: cardBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: secondaryTeal, width: 1.8),
        ),
        labelStyle: const TextStyle(color: inkSecondary),
        hintStyle: const TextStyle(color: Color(0xFF829AB1), fontSize: 13.5),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryNavy,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Roboto',
            fontFamilyFallback: mathFontFallback,
            fontSize: 15.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryNavy,
          side: const BorderSide(color: primaryNavy),
          minimumSize: const Size(0, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Roboto',
            fontFamilyFallback: mathFontFallback,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: inkPrimary,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleLarge: TextStyle(
          color: inkPrimary,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: inkPrimary,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: TextStyle(
          color: inkPrimary,
          height: 1.4,
        ),
        bodySmall: TextStyle(
          color: inkSecondary,
          height: 1.35,
        ),
      ),
    );
  }
}
