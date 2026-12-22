
import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // F!en Brand Colors
  static const Color institutionalBlue = Color(0xFF123B5D);
  static const Color egyptianTeal = Color(0xFF187A83);
  static const Color discoveryAccent = Color(0xFF40B4A4);

  // Light Theme
  static const Color lightBackground = Color(0xFFF6F8FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightElevated = Color(0xFFEFF4F7);
  static const Color lightText = Color(0xFF142D42);
  static const Color lightSecondaryText = Color(0xFF526579);
  static const Color lightBorder = Color(0xFFCCD6E0);

  // Dark Theme
  static const Color darkBackground = Color(0xFF0B1422);
  static const Color darkSurface = Color(0xFF142235);
  static const Color darkElevated = Color(0xFF1D3047);
  static const Color darkText = Color(0xFFF1F5F9);
  static const Color darkSecondaryText = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF30445C);

  static const Color success = Color(0xFF21865B);
  static const Color warning = Color(0xFFE6A23C);
  static const Color error = Color(0xFFC83E4D);
  static const Color information = Color(0xFF367DB5);

  // Font families
  static const String englishFont = 'IBMPlexSans';
  static const String arabicFont = 'IBMPlexSansArabic';

  static ThemeData get lightTheme {
    return _buildTheme(
      brightness: Brightness.light,
      background: lightBackground,
      surface: lightSurface,
      elevated: lightElevated,
      text: lightText,
      secondaryText: lightSecondaryText,
      border: lightBorder,
      fontFamily: englishFont,
    );
  }

  static ThemeData get darkTheme {
    return _buildTheme(
      brightness: Brightness.dark,
      background: darkBackground,
      surface: darkSurface,
      elevated: darkElevated,
      text: darkText,
      secondaryText: darkSecondaryText,
      border: darkBorder,
      fontFamily: englishFont,
    );
  }

  // Select the appropriate font based on the current locale.
  static ThemeData themeForLocale({
    required Brightness brightness,
    required Locale locale,
  }) {
    final isDark = brightness == Brightness.dark;

    return _buildTheme(
      brightness: brightness,
      background: isDark ? darkBackground : lightBackground,
      surface: isDark ? darkSurface : lightSurface,
      elevated: isDark ? darkElevated : lightElevated,
      text: isDark ? darkText : lightText,
      secondaryText:
          isDark ? darkSecondaryText : lightSecondaryText,
      border: isDark ? darkBorder : lightBorder,
      fontFamily:
          locale.languageCode == 'ar' ? arabicFont : englishFont,
    );
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color elevated,
    required Color text,
    required Color secondaryText,
    required Color border,
    required String fontFamily,
  }) {
    final isDark = brightness == Brightness.dark;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: discoveryAccent,
      onPrimary: const Color(0xFF071923),
      secondary: egyptianTeal,
      onSecondary: Colors.white,
      tertiary: institutionalBlue,
      onTertiary: Colors.white,
      error: error,
      onError: Colors.white,
      surface: surface,
      onSurface: text,
      outline: border,
      outlineVariant: border,
      surfaceContainerHighest: elevated,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      dividerColor: border,
      fontFamily: fontFamily,

      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: text,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: text,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),

      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? surface : lightSurface,
        hintStyle: TextStyle(
          fontFamily: fontFamily,
          color: secondaryText,
        ),
        labelStyle: TextStyle(
          fontFamily: fontFamily,
          color: secondaryText,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: discoveryAccent,
            width: 1.5,
          ),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: discoveryAccent,
          foregroundColor: const Color(0xFF071923),
          minimumSize: const Size.fromHeight(48),
          elevation: 0,
          textStyle: TextStyle(fontFamily: fontFamily),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: discoveryAccent,
          minimumSize: const Size.fromHeight(48),
          side: BorderSide(color: border),
          textStyle: TextStyle(fontFamily: fontFamily),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      textTheme: TextTheme(
        bodyLarge: TextStyle(
          fontFamily: fontFamily,
          color: text,
          fontSize: 16,
        ),
        bodyMedium: TextStyle(
          fontFamily: fontFamily,
          color: text,
          fontSize: 14,
        ),
        bodySmall: TextStyle(
          fontFamily: fontFamily,
          color: secondaryText,
          fontSize: 12,
        ),
        titleLarge: TextStyle(
          fontFamily: fontFamily,
          color: text,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        titleMedium: TextStyle(
          fontFamily: fontFamily,
          color: text,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
