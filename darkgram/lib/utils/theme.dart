import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color darkBackground = Color(0xFF000000);
  static const Color cardBackground = Color(0xFF121212);
  static const Color primaryColor = Color(0xFF3897F0);
  static const Color accentColor = Color(0xFFFFFFFF);
  static const Color secondaryText = Color(0xFFA8A8A8);
  static const Color borderColor = Color(0xFF262626);

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: darkBackground,
    primaryColor: primaryColor,
    colorScheme: const ColorScheme.dark(
      primary: primaryColor,
      secondary: accentColor,
      surface: cardBackground,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: darkBackground,
      elevation: 0,
      iconTheme: IconThemeData(color: accentColor),
    ),
    textTheme: GoogleFonts.interTextTheme(
      const TextTheme(
        bodyLarge: TextStyle(color: accentColor),
        bodyMedium: TextStyle(color: accentColor),
        labelLarge: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: darkBackground,
      selectedItemColor: accentColor,
      unselectedItemColor: secondaryText,
      type: BottomNavigationBarType.fixed,
      showSelectedLabels: false,
      showUnselectedLabels: false,
    ),
    dividerTheme: const DividerThemeData(color: borderColor, thickness: 0.5),
  );
}
