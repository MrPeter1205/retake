import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color primaryGoldLight = Color(0xFFFFD700);
  static const Color backgroundDark = Color(0xFF0A0A0A);
  static const Color cardDark = Color(0xFF1A1A1A);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textGrey = Color(0xFFB0B0B0);
  static const Color dangerRed = Color(0xFFE74C3C);
  static const Color successGreen = Color(0xFF2ECC71);

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: primaryGold,
    scaffoldBackgroundColor: backgroundDark,
    colorScheme: const ColorScheme.dark(
      primary: primaryGold,
      secondary: primaryGoldLight,
      surface: cardDark,
      error: dangerRed,
    ),
    textTheme: GoogleFonts.poppinsTextTheme().copyWith(
      headlineLarge: const TextStyle(
        color: textWhite,
        fontWeight: FontWeight.bold,
        fontSize: 28,
      ),
      headlineMedium: const TextStyle(
        color: textWhite,
        fontWeight: FontWeight.w600,
        fontSize: 22,
      ),
      bodyLarge: const TextStyle(
        color: textWhite,
        fontSize: 16,
      ),
      bodyMedium: const TextStyle(
        color: textGrey,
        fontSize: 14,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: backgroundDark,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: primaryGold),
      titleTextStyle: TextStyle(
        color: primaryGold,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    // PERBAIKAN: CardTheme diganti dengan CardThemeData
    cardTheme: const CardThemeData(
      color: cardDark,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      shadowColor: Color(0x1AD4AF37), // primaryGold dengan opacity 0.1
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: cardDark,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: Colors.grey.shade800),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: primaryGold, width: 2),
      ),
      hintStyle: const TextStyle(color: textGrey),
      labelStyle: const TextStyle(color: textGrey),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryGold,
        foregroundColor: backgroundDark,
        minimumSize: const Size(double.infinity, 55),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: cardDark,
      selectedItemColor: primaryGold,
      unselectedItemColor: textGrey,
      type: BottomNavigationBarType.fixed,
      elevation: 10,
    ),
  );
}