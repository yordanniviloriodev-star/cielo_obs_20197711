import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Manejo de archivos (fotos y notas de voz) en el almacenamiento INTERNO de la app.
///
/// Por qué interno: otras apps no pueden leer esa carpeta y no hacen falta
/// permisos de almacenamiento. En la base de datos solo guardamos la RUTA.
class MediaService {
  /// Carpeta `<documentos de la app>/media`. La crea si no existe.
  static Future<Directory> carpetaMedia() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'media'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// Genera un nombre único usando la hora en milisegundos.
  static Future<String> nuevaRuta(String prefijo, String extension) async {
    final dir = await carpetaMedia();
    return p.join(dir.path, '${prefijo}_${DateTime.now().millisecondsSinceEpoch}.$extension');
  }

  /// Abre la cámara o la galería y copia la foto a nuestra carpeta.
  /// Devuelve la ruta final, o null si el usuario canceló.
  static Future<String?> elegirFoto({required bool desdeCamara}) async {
    final XFile? archivo = await ImagePicker().pickImage(
      source: desdeCamara ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600, // reduce el tamaño: ahorra espacio
      imageQuality: 80,
    );
    if (archivo == null) return null;

    var ext = p.extension(archivo.path).replaceFirst('.', '');
    if (ext.isEmpty) ext = 'jpg';
    final destino = await nuevaRuta('foto', ext);
    await File(archivo.path).copy(destino);
    // Borramos la copia temporal que deja image_picker en caché.
    try {
      await File(archivo.path).delete();
    } catch (_) {}
    return destino;
  }

  static Future<void> borrarArchivo(String? ruta) async {
    if (ruta == null) return;
    final f = File(ruta);
    if (await f.exists()) await f.delete();
  }

  /// Borra TODA la carpeta de medios y la caché temporal.
  static Future<void> borrarTodo() async {
    final dir = await carpetaMedia();
    if (await dir.exists()) await dir.delete(recursive: true);

    final tmp = await getTemporaryDirectory();
    if (await tmp.exists()) {
      for (final entrada in tmp.listSync()) {
        try {
          entrada.deleteSync(recursive: true);
        } catch (_) {
          // Algún archivo del sistema puede estar en uso; lo ignoramos.
        }
      }
    }
  }
}
