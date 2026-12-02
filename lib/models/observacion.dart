/// Modelo de una observación del cielo.
///
/// Un "modelo" es una clase que representa una fila de la tabla `observacion`.
/// - [toMap] convierte el objeto en un Map para guardarlo en SQLite.
/// - [Observacion.fromMap] hace lo contrario: de una fila de SQLite a objeto.
class Observacion {
  final int? id; // null mientras no se ha guardado (SQLite lo genera)
  final String titulo;
  final DateTime fechaHora;
  final double? lat;
  final double? lng;
  final String? ubicacionTexto;
  final int? duracionSeg;
  final String categoria;
  final String condicionesCielo;
  final String? direccion; // N, NE, E... (dónde se vio en el cielo)
  final String? altura; // qué tan alto sobre el horizonte
  final String descripcion;
  final String? fotoPath;
  final String? audioPath;
  final DateTime creadoEn;

  const Observacion({
    this.id,
    required this.titulo,
    required this.fechaHora,
    this.lat,
    this.lng,
    this.ubicacionTexto,
    this.duracionSeg,
    required this.categoria,
    required this.condicionesCielo,
    this.direccion,
    this.altura,
    this.descripcion = '',
    this.fotoPath,
    this.audioPath,
    required this.creadoEn,
  });

  bool get tieneGps => lat != null && lng != null;

  /// Texto de ubicación para mostrar: el escrito, o las coordenadas, o nada.
  String get ubicacionLegible {
    if (ubicacionTexto != null && ubicacionTexto!.trim().isNotEmpty) return ubicacionTexto!;
    if (tieneGps) return '${lat!.toStringAsFixed(5)}, ${lng!.toStringAsFixed(5)}';
    return 'Sin ubicación';
  }

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'titulo': titulo,
        // ISO-8601 (2026-11-27T20:30:00.000): se ordena bien como texto
        'fecha_hora': fechaHora.toIso8601String(),
        'lat': lat,
        'lng': lng,
        'ubicacion_texto': ubicacionTexto,
        'duracion_seg': duracionSeg,
        'categoria': categoria,
        'condiciones_cielo': condicionesCielo,
        'direccion': direccion,
        'altura': altura,
        'descripcion': descripcion,
        'foto_path': fotoPath,
        'audio_path': audioPath,
        'creado_en': creadoEn.toIso8601String(),
      };

  factory Observacion.fromMap(Map<String, Object?> m) => Observacion(
        id: m['id'] as int?,
        titulo: m['titulo'] as String,
        fechaHora: DateTime.parse(m['fecha_hora'] as String),
        lat: (m['lat'] as num?)?.toDouble(),
        lng: (m['lng'] as num?)?.toDouble(),
        ubicacionTexto: m['ubicacion_texto'] as String?,
        duracionSeg: m['duracion_seg'] as int?,
        categoria: m['categoria'] as String,
        condicionesCielo: m['condiciones_cielo'] as String,
        direccion: m['direccion'] as String?,
        altura: m['altura'] as String?,
        descripcion: (m['descripcion'] as String?) ?? '',
        fotoPath: m['foto_path'] as String?,
        audioPath: m['audio_path'] as String?,
        creadoEn: DateTime.parse(m['creado_en'] as String),
      );

  /// Versión para exportar/compartir: sin rutas internas del teléfono.
  Map<String, Object?> toJsonExportable() {
    final mapa = toMap()
      ..remove('foto_path')
      ..remove('audio_path');
    mapa['tiene_foto'] = fotoPath != null;
    mapa['tiene_nota_voz'] = audioPath != null;
    return mapa;
  }
}
