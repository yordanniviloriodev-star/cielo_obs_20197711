import 'package:flutter/material.dart';

/// Paleta inspirada en el cielo: azul noche + dorado de estrella (modo noche)
/// y azul celeste (modo día).
class AppColores {
  static const noche = Color(0xFF0B1026);
  static const nocheSuperficie = Color(0xFF161E40);
  static const nocheBorde = Color(0xFF2A3463);
  static const estrella = Color(0xFFF5C542);
  static const lunaAzul = Color(0xFF8AB4F8);
  static const cieloDia = Color(0xFF2F6FB3);
  static const peligro = Color(0xFFE5534B);
}

ThemeData temaNoche() {
  final esquema = ColorScheme.fromSeed(
    seedColor: AppColores.estrella,
    brightness: Brightness.dark,
  ).copyWith(
    primary: AppColores.estrella,
    onPrimary: AppColores.noche,
    secondary: AppColores.lunaAzul,
    surface: AppColores.noche,
    surfaceContainerLow: AppColores.nocheSuperficie,
    surfaceContainer: AppColores.nocheSuperficie,
    surfaceContainerHighest: AppColores.nocheBorde,
    error: AppColores.peligro,
  );
  return _base(esquema);
}

ThemeData temaDia() {
  final esquema = ColorScheme.fromSeed(
    seedColor: AppColores.cieloDia,
    brightness: Brightness.light,
  ).copyWith(error: AppColores.peligro);
  return _base(esquema);
}

/// Ajustes comunes: bordes redondeados y botones grandes (fáciles de tocar en campo).
ThemeData _base(ColorScheme esquema) {
  return ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    scaffoldBackgroundColor: esquema.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: esquema.surface,
      foregroundColor: esquema.onSurface,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}
