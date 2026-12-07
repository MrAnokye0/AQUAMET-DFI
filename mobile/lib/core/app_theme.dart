import 'package:flutter/material.dart';

class AppTheme {
  static const navy = Color(0xFF0B4666);
  static const ocean = Color(0xFF146B99);
  static const sea = Color(0xFF86BF41);
  static const amber = Color(0xFFD9921C);
  static const danger = Color(0xFFD64545);
  static const sand = Color(0xFFF6F3EC);

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: ocean,
      primary: ocean,
      secondary: sea,
      error: danger,
      surface: Colors.white,
    );
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    const label = TextStyle(fontSize: 18, fontWeight: FontWeight.w700);
    OutlineInputBorder border(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c, width: 2),
        );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',
      colorScheme: scheme,
      scaffoldBackgroundColor: sand,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: shape,
          textStyle: label,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: shape,
          textStyle: label,
          foregroundColor: navy,
          side: const BorderSide(color: Color(0xFFD5DDE2), width: 2),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        border: border(const Color(0xFFD5DDE2)),
        enabledBorder: border(const Color(0xFFD5DDE2)),
        focusedBorder: border(ocean),
        errorBorder: border(danger),
        focusedErrorBorder: border(danger),
      ),
    );
  }
}
