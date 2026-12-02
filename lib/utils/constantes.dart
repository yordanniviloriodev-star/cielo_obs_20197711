import 'package:flutter/material.dart';

/// Una categoría de observación con su ícono y color para la interfaz.
class Categoria {
  final String nombre;
  final IconData icono;
  final Color color;
  const Categoria(this.nombre, this.icono, this.color);
}

const List<Categoria> categorias = [
  Categoria('Fenómeno atmosférico', Icons.cloud, Color(0xFF64B5F6)),
  Categoria('Astronomía', Icons.nightlight_round, Color(0xFFF5C542)),
  Categoria('Aves', Icons.flutter_dash, Color(0xFF81C784)),
  Categoria('Aeronave/Objeto artificial', Icons.satellite_alt, Color(0xFFBA68C8)),
  Categoria('Otro', Icons.auto_awesome, Color(0xFF90A4AE)),
];

/// Busca la categoría por nombre; si no existe devuelve "Otro".
Categoria categoriaPorNombre(String nombre) => categorias.firstWhere(
      (c) => c.nombre == nombre,
      orElse: () => categorias.last,
    );

const List<String> condicionesCielo = [
  'Despejado',
  'Parcialmente nublado',
  'Nublado',
  'Bruma',
  'Lluvia ligera',
];

const List<String> direcciones = ['N', 'NE', 'E', 'SE', 'S', 'SO', 'O', 'NO', 'Cenit'];

const List<String> alturas = [
  'Horizonte (0–15°)',
  'Baja (15–45°)',
  'Media (45–70°)',
  'Alta (70–90°)',
];

/// Atajos de "registro rápido": un toque llena título y categoría.
class Sugerencia {
  final String titulo;
  final String categoria;
  const Sugerencia(this.titulo, this.categoria);
}

const List<Sugerencia> sugerencias = [
  Sugerencia('Halo solar', 'Fenómeno atmosférico'),
  Sugerencia('Nube lenticular', 'Fenómeno atmosférico'),
  Sugerencia('Arcoíris', 'Fenómeno atmosférico'),
  Sugerencia('Luna llena', 'Astronomía'),
  Sugerencia('Lluvia de meteoros', 'Astronomía'),
  Sugerencia('Alineación planetaria', 'Astronomía'),
  Sugerencia('Satélite Starlink', 'Aeronave/Objeto artificial'),
  Sugerencia('Aves migratorias', 'Aves'),
];
