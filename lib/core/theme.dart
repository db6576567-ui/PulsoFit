import 'package:flutter/material.dart';

/// Paleta viva de PulsoFit.
class AppColors {
  static const pink = Color(0xFFFF2E88);
  static const violet = Color(0xFF7C3AED);
  static const orange = Color(0xFFFF8A00);
  static const cyan = Color(0xFF0891B2);
  static const night = Color(0xFF140C2B);

  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [violet, pink, orange],
  );
}

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.violet,
    brightness: brightness,
  ).copyWith(
    primary: dark ? const Color(0xFFFF6BAA) : const Color(0xFFD6106A),
    onPrimary: dark ? AppColors.night : Colors.white,
    surface: dark ? AppColors.night : const Color(0xFFFFF7FB),
    surfaceContainerHigh: dark ? const Color(0xFF241845) : Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    cardTheme: CardThemeData(
      elevation: dark ? 0 : 1,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHigh,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        // Botones grandes: se usan en movimiento.
        minimumSize: const Size(64, 56),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
