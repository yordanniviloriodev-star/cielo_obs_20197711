import 'package:flutter/material.dart';

import '../theme.dart';

/// Mapa básico y 100% OFFLINE de República Dominicana.
///
/// En vez de descargar mapas de internet, dibujamos el contorno del país con
/// coordenadas reales (aproximadas) y ubicamos el punto GPS sobre él.
/// Conversión: longitud -> eje X, latitud -> eje Y (proyección simple).
class MapaRD extends StatelessWidget {
  final double lat;
  final double lng;
  const MapaRD({super.key, required this.lat, required this.lng});

  static const minLng = -72.2, maxLng = -68.1, minLat = 17.4, maxLat = 20.1;

  bool get dentroDelMapa => lat >= minLat && lat <= maxLat && lng >= minLng && lng <= maxLng;

  @override
  Widget build(BuildContext context) {
    final esNoche = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 1.44, // ancho/alto aproximado de la zona dibujada
            child: CustomPaint(painter: _MapaPainter(lat, lng, esNoche)),
          ),
        ),
        if (!dentroDelMapa)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('El punto está fuera de República Dominicana.',
                style: TextStyle(color: AppColores.peligro)),
          ),
      ],
    );
  }
}

class _MapaPainter extends CustomPainter {
  final double lat, lng;
  final bool esNoche;
  _MapaPainter(this.lat, this.lng, this.esNoche);

  // Contorno aproximado de RD (longitud, latitud), en sentido horario
  // desde Dajabón/Montecristi.
  static const _contorno = <List<double>>[
    [-71.75, 19.71], [-71.65, 19.88], [-71.35, 19.90], [-71.00, 19.94],
    [-70.70, 19.80], [-70.45, 19.78], [-70.15, 19.65], [-69.95, 19.68],
    [-69.88, 19.40], [-69.62, 19.32], [-69.40, 19.34], [-69.13, 19.30],
    [-69.30, 19.20], [-69.62, 19.22], [-69.75, 19.12], [-69.45, 19.05],
    [-69.05, 18.98], [-68.75, 18.95], [-68.45, 18.72], [-68.33, 18.60],
    [-68.37, 18.45], [-68.55, 18.35], [-68.85, 18.36], [-69.00, 18.42],
    [-69.30, 18.45], [-69.65, 18.44], [-69.92, 18.46], [-70.15, 18.30],
    [-70.35, 18.24], [-70.52, 18.20], [-70.62, 18.33], [-70.80, 18.33],
    [-71.05, 18.20], [-71.15, 17.95], [-71.30, 17.75], [-71.42, 17.60],
    [-71.55, 17.75], [-71.68, 17.85], [-71.75, 18.03], [-71.76, 18.30],
    [-71.98, 18.62], [-71.75, 18.78], [-71.72, 19.05], [-71.65, 19.25],
    [-71.75, 19.45],
  ];

  static const _ciudades = <String, List<double>>{
    'Santo Domingo': [-69.93, 18.48],
    'Santiago': [-70.70, 19.45],
    'Puerto Plata': [-70.69, 19.79],
    'Samaná': [-69.33, 19.21],
    'Punta Cana': [-68.42, 18.58],
    'Barahona': [-71.10, 18.21],
  };

  /// Convierte (lng, lat) a un punto en pantalla.
  Offset _aPantalla(double lng, double lat, Size s) => Offset(
        (lng - MapaRD.minLng) / (MapaRD.maxLng - MapaRD.minLng) * s.width,
        (MapaRD.maxLat - lat) / (MapaRD.maxLat - MapaRD.minLat) * s.height,
      );

  @override
  void paint(Canvas canvas, Size size) {
    // Mar
    canvas.drawRect(Offset.zero & size,
        Paint()..color = esNoche ? const Color(0xFF0F1A3D) : const Color(0xFFBFE0F7));

    // Cuadrícula cada 1 grado
    final rejilla = Paint()
      ..color = (esNoche ? Colors.white : Colors.black).withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var g = -72.0; g <= -68.0; g += 1) {
      final x = _aPantalla(g, 0, size).dx;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), rejilla);
    }
    for (var g = 18.0; g <= 20.0; g += 1) {
      final y = _aPantalla(0, g, size).dy;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rejilla);
    }

    // Tierra
    final camino = Path();
    for (var i = 0; i < _contorno.length; i++) {
      final pt = _aPantalla(_contorno[i][0], _contorno[i][1], size);
      i == 0 ? camino.moveTo(pt.dx, pt.dy) : camino.lineTo(pt.dx, pt.dy);
    }
    camino.close();
    canvas.drawPath(camino,
        Paint()..color = esNoche ? const Color(0xFF26335F) : const Color(0xFF9CCB8F));
    canvas.drawPath(
        camino,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = esNoche ? AppColores.lunaAzul.withValues(alpha: 0.6) : const Color(0xFF4E7A45));

    // Ciudades de referencia
    final colorTexto = esNoche ? Colors.white70 : Colors.black87;
    _ciudades.forEach((nombre, c) {
      final pt = _aPantalla(c[0], c[1], size);
      canvas.drawCircle(pt, 2.5, Paint()..color = colorTexto);
      _texto(canvas, nombre, pt + const Offset(4, -6), colorTexto, 9);
    });

    // Punto de la observación (con un halo para que se vea fácil)
    final punto = _aPantalla(lng, lat, size);
    canvas.drawCircle(punto, 13, Paint()..color = AppColores.estrella.withValues(alpha: 0.3));
    canvas.drawCircle(punto, 6, Paint()..color = AppColores.estrella);
    canvas.drawCircle(
        punto,
        6,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = AppColores.noche);

    _texto(canvas, 'Mapa esquemático offline', Offset(8, size.height - 16), colorTexto, 9);
  }

  void _texto(Canvas canvas, String t, Offset pos, Color color, double tam) {
    final tp = TextPainter(
      text: TextSpan(text: t, style: TextStyle(color: color, fontSize: tam)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, pos);
  }

  @override
  bool shouldRepaint(covariant _MapaPainter old) =>
      old.lat != lat || old.lng != lng || old.esNoche != esNoche;
}
