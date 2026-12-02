import 'package:geolocator/geolocator.dart';

/// Resultado de pedir el GPS: coordenadas o un mensaje de error.
class ResultadoGps {
  final double? lat;
  final double? lng;
  final String? error;

  const ResultadoGps(this.lat, this.lng) : error = null;
  const ResultadoGps.fallo(this.error)
      : lat = null,
        lng = null;

  bool get ok => error == null;
}

/// El GPS usa satélites, NO internet. Por eso funciona en el campo sin datos.
class LocationService {
  static Future<ResultadoGps> obtenerUbicacion() async {
    // 1. ¿Está encendido el GPS?
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const ResultadoGps.fallo(
          'El GPS está apagado. Enciéndelo o escribe la ubicación como texto.');
    }

    // 2. ¿Tenemos permiso? Si no, lo pedimos.
    var permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }
    if (permiso == LocationPermission.denied) {
      return const ResultadoGps.fallo('Permiso de ubicación denegado.');
    }
    if (permiso == LocationPermission.deniedForever) {
      return const ResultadoGps.fallo(
          'El permiso está bloqueado. Actívalo en Ajustes > Apps > cielo_obs.');
    }

    // 3. Pedimos la posición con un límite de tiempo.
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 25),
        ),
      );
      return ResultadoGps(pos.latitude, pos.longitude);
    } catch (_) {
      // Si no hay señal (bajo techo, por ejemplo), usamos la última conocida.
      final ultima = await Geolocator.getLastKnownPosition();
      if (ultima != null) return ResultadoGps(ultima.latitude, ultima.longitude);
      return const ResultadoGps.fallo(
          'No hubo señal GPS. Escribe el sector, municipio o provincia.');
    }
  }
}
