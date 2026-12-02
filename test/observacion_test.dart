import 'package:cielo_obs_20197711/models/observacion.dart';
import 'package:cielo_obs_20197711/utils/fechas.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Observacion se convierte a Map y vuelve igual (ida y vuelta SQLite)', () {
    final original = Observacion(
      id: 7,
      titulo: 'Halo solar',
      fechaHora: DateTime(2026, 11, 27, 10, 30),
      lat: 18.4861,
      lng: -69.9312,
      ubicacionTexto: 'Gazcue, Santo Domingo',
      duracionSeg: 120,
      categoria: 'Fenómeno atmosférico',
      condicionesCielo: 'Despejado',
      direccion: 'S',
      descripcion: 'Anillo alrededor del sol',
      creadoEn: DateTime(2026, 11, 27, 10, 35),
    );

    final copia = Observacion.fromMap(original.toMap());

    expect(copia.id, 7);
    expect(copia.titulo, 'Halo solar');
    expect(copia.fechaHora, original.fechaHora);
    expect(copia.tieneGps, isTrue);
    expect(copia.duracionSeg, 120);
  });

  test('formatearDuracion', () {
    expect(formatearDuracion(45), '45 s');
    expect(formatearDuracion(120), '2 min');
    expect(formatearDuracion(150), '2 min 30 s');
    expect(formatearDuracion(null), '—');
  });
}
