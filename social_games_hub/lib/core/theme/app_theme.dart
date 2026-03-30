import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color _primaryColor = Color(0xFF6C63FF); // Vibrant Purple
  static const Color _secondaryColor = Color(0xFFFF6584); // Vibrant Pink

  // Light Theme Colors (Vibrant) -> Now Liquid Glass Kit
  static const Color _lightBackgroundColor = Color(0xFFE5E2E7); // Warm grey from kit
  static const Color _lightSurfaceColor = Colors.white;
  static const Color _lightTextColor = Color(0xFF2C3E50);

  // Dark Theme Colors (Deep & Vibrant)
  static const Color _darkBackgroundColor = Color(0xFF1E1C24); // Darker warm tint
  static const Color _darkSurfaceColor = Color(0xFF2D2A33);
  static const Color _darkTextColor = Color(0xFFF8FAFC);

  static TextTheme _buildFredokaCairoTextTheme(Color textColor) {
    return GoogleFonts.cairoTextTheme(
      TextTheme(
        displayLarge: GoogleFonts.fredoka(
          color: textColor,
          fontSize: 32,
          fontWeight: FontWeight.w600,
        ),
        displayMedium: GoogleFonts.fredoka(
          color: textColor,
          fontSize: 28,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
        bodyMedium: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: _primaryColor,
      scaffoldBackgroundColor: _lightBackgroundColor,
      colorScheme: const ColorScheme.light(
        primary: _primaryColor,
        secondary: _secondaryColor,
        surface: _lightSurfaceColor,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: _lightTextColor,
        elevation: 0,
      ),
      textTheme: _buildFredokaCairoTextTheme(_lightTextColor),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          elevation: 8,
          shadowColor: _primaryColor.withAlpha(100),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
          textStyle: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: _lightSurfaceColor.withAlpha(230),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        elevation: 12,
        shadowColor: Colors.black.withAlpha(20),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: _primaryColor,
      scaffoldBackgroundColor: _darkBackgroundColor,
      colorScheme: const ColorScheme.dark(
        primary: _primaryColor,
        secondary: _secondaryColor,
        surface: _darkSurfaceColor,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      textTheme: _buildFredokaCairoTextTheme(_darkTextColor),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          elevation: 12,
          shadowColor: _primaryColor.withAlpha(150),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
          textStyle: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: _darkSurfaceColor.withAlpha(180),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        elevation: 16,
        shadowColor: Colors.black.withAlpha(80),
      ),
    );
  }
}
