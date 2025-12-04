import 'package:flutter/material.dart';

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

class AppTheme {
  // світла тема
  static final lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF4CAF50),
      primary: const Color(0xFF4CAF50),
      background: const Color(0xFFF6F9F6),
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: const Color(0xFFF6F9F6),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: Color(0xFF2E3E2F)),
      titleTextStyle: TextStyle(color: Color(0xFF2E3E2F), fontSize: 22, fontWeight: FontWeight.bold),
    ),
  );
// темна тема
  static final darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark, 
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF4CAF50),
      primary: const Color(0xFF4CAF50),
      brightness: Brightness.dark,
      surface: const Color(0xFF1E1E1E), 
      background: const Color(0xFF121212),
    ),
    scaffoldBackgroundColor: const Color(0xFF121212),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
    ),

  );
}