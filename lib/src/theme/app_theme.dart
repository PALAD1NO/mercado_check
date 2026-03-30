import 'package:flutter/material.dart';

ThemeData buildAppTheme({required Brightness brightness}) {
  const seed = Color(0xFF1F7A31);
  final isDark = brightness == Brightness.dark;
  final colorScheme = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: brightness,
    surface: isDark ? const Color(0xFF151A15) : const Color(0xFFFDFDFC),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    brightness: brightness,
    scaffoldBackgroundColor:
        isDark ? const Color(0xFF101410) : const Color(0xFFF5F6EE),
    fontFamily: 'Trebuchet MS',
    textTheme: TextTheme(
      headlineMedium: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        color: isDark ? const Color(0xFFF4F7F0) : const Color(0xFF1A241B),
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: isDark ? const Color(0xFFF4F7F0) : const Color(0xFF1A241B),
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: isDark ? const Color(0xFFB8C2B6) : const Color(0xFF5F695F),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark ? const Color(0xFF1A201A) : const Color(0xFFFCFCF8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(
          color: isDark ? const Color(0xFF2A342A) : const Color(0xFFE2E8D8),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(
          color: isDark ? const Color(0xFF2A342A) : const Color(0xFFE2E8D8),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: seed, width: 1.6),
      ),
      labelStyle: TextStyle(
        color: isDark ? const Color(0xFF8C9A8C) : const Color(0xFF687268),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        foregroundColor: Colors.white,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        backgroundColor: seed,
        elevation: 0,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: seed,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: isDark ? const Color(0xFF1A201A) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: isDark ? const Color(0xFF151A15) : const Color(0xFFFDFDFB),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: isDark ? const Color(0xFF1A201A) : const Color(0xFF1F7A31),
      contentTextStyle: TextStyle(
        color: isDark ? const Color(0xFFF4F7F0) : Colors.white,
        fontWeight: FontWeight.w600,
      ),
    ),
    dividerColor: isDark ? const Color(0xFF283128) : const Color(0xFFE8EBDD),
  );
}
