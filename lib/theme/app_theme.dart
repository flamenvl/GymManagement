import 'package:flutter/material.dart';

class AppTheme {
  static const background = Color(0xFF101210);
  static const surface = Color(0xFF1A1E1A);
  static const surfaceLight = Color(0xFF252B24);
  static const accent = Color(0xFFC6F36A);
  static const muted = Color(0xFF9AA397);

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: accent,
          brightness: Brightness.dark,
          surface: surface,
        ).copyWith(primary: accent, secondary: accent),
        appBarTheme:
            const AppBarTheme(backgroundColor: background, elevation: 0),
        cardTheme: CardThemeData(
          color: surface,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: surface,
          indicatorColor: accent.withValues(alpha: .16),
        ),
      );
}
