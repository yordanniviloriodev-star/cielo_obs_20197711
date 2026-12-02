import 'dart:math';

import 'package:flutter/material.dart';

import '../theme.dart';

/// Encabezado decorativo con degradado de cielo y estrellas dibujadas a mano.
/// `CustomPaint` nos deja dibujar directamente sobre un lienzo (Canvas).
class CieloEstrellado extends StatelessWidget {
  final Widget child;
  final double altura;
  const CieloEstrellado({super.key, required this.child, this.altura = 150});

  @override
  Widget build(BuildContext context) {
    final esNoche = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: altura,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: esNoche
              ? const [Color(0xFF1B2459), Color(0xFF0B1026)]
              : const [Color(0xFF2F6FB3), Color(0xFF8EC5F2)],
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: CustomPaint(
          painter: _EstrellasPainter(esNoche),
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );
  }
}

class _EstrellasPainter extends CustomPainter {
  final bool esNoche;
  _EstrellasPainter(this.esNoche);

  @override
  void paint(Canvas canvas, Size size) {
    // Semilla fija: las estrellas salen siempre en el mismo lugar.
    final azar = Random(42);
    final pincel = Paint()..color = Colors.white.withValues(alpha: esNoche ? 0.8 : 0.35);
    for (var i = 0; i < 45; i++) {
      final x = azar.nextDouble() * size.width;
      final y = azar.nextDouble() * size.height;
      canvas.drawCircle(Offset(x, y), azar.nextDouble() * 1.4 + 0.3, pincel);
    }
    // Luna creciente: un círculo dorado tapado por otro del color del cielo.
    final centro = Offset(size.width - 42, 38);
    canvas.drawCircle(centro, 18,
        Paint()..color = esNoche ? AppColores.estrella : Colors.white.withValues(alpha: 0.9));
    canvas.drawCircle(centro + const Offset(8, -5), 16,
        Paint()..color = esNoche ? const Color(0xFF1B2459) : const Color(0xFF3A7DC0));
  }

  @override
  bool shouldRepaint(covariant _EstrellasPainter old) => old.esNoche != esNoche;
}
