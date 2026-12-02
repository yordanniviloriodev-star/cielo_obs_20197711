import 'package:flutter/material.dart';

/// Estado global muy simple de la app.
///
/// [ValueNotifier] guarda un valor y avisa a quien lo escuche cuando cambia.
/// Así no necesitamos librerías de estado (Provider, Bloc...) para algo pequeño.

/// Tema actual: noche (oscuro) o día (claro).
final temaModo = ValueNotifier<ThemeMode>(ThemeMode.dark);

/// Contador que sube cada vez que cambian los datos (guardar, editar, borrar).
/// Las pantallas lo escuchan para recargar su información.
final datosCambiados = ValueNotifier<int>(0);

void notificarCambio() => datosCambiados.value++;
