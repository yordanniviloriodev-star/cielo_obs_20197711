import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/filtros.dart';
import '../models/observacion.dart';
import '../models/perfil.dart';
import '../services/media_service.dart';

/// Único punto de acceso a la base de datos SQLite.
///
/// Usa el patrón *Singleton*: solo existe una instancia ([instance]),
/// así no abrimos la base de datos varias veces.
class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();

  static const _nombreDb = 'cielo_obs.db';
  static const _version = 1;

  Database? _db;

  /// Devuelve la base abierta; si aún no lo está, la abre (o la crea).
  Future<Database> get db async => _db ??= await _abrir();

  Future<String> _ruta() async => p.join(await getDatabasesPath(), _nombreDb);

  Future<Database> _abrir() async {
    return openDatabase(await _ruta(), version: _version, onCreate: _crearTablas);
  }

  /// Se ejecuta UNA sola vez: cuando el archivo .db no existe todavía.
  Future<void> _crearTablas(Database db, int version) async {
    await db.execute('''
      CREATE TABLE observacion (
        id                INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo            TEXT NOT NULL,
        fecha_hora        TEXT NOT NULL,
        lat               REAL,
        lng               REAL,
        ubicacion_texto   TEXT,
        duracion_seg      INTEGER,
        categoria         TEXT NOT NULL,
        condiciones_cielo TEXT NOT NULL,
        direccion         TEXT,
        altura            TEXT,
        descripcion       TEXT NOT NULL DEFAULT '',
        foto_path         TEXT,
        audio_path        TEXT,
        creado_en         TEXT NOT NULL
      )
    ''');
    // Índices: hacen más rápidos los filtros por fecha y categoría.
    await db.execute('CREATE INDEX idx_obs_fecha ON observacion(fecha_hora)');
    await db.execute('CREATE INDEX idx_obs_categoria ON observacion(categoria)');

    await db.execute('''
      CREATE TABLE perfil (
        id        INTEGER PRIMARY KEY,
        nombre    TEXT NOT NULL,
        apellido  TEXT NOT NULL,
        matricula TEXT NOT NULL,
        foto_path TEXT,
        frase     TEXT NOT NULL
      )
    ''');
    await db.insert('perfil', Perfil.porDefecto().toMap());
  }

  // ---------------------------------------------------------------- CRUD

  Future<int> insertar(Observacion o) async => (await db).insert('observacion', o.toMap());

  Future<int> actualizar(Observacion o) async =>
      (await db).update('observacion', o.toMap(), where: 'id = ?', whereArgs: [o.id]);

  Future<int> eliminar(int id) async =>
      (await db).delete('observacion', where: 'id = ?', whereArgs: [id]);

  Future<Observacion?> obtener(int id) async {
    final filas = await (await db).query('observacion', where: 'id = ?', whereArgs: [id]);
    return filas.isEmpty ? null : Observacion.fromMap(filas.first);
  }

  /// Lista con filtros. Se arma el WHERE solo con los filtros que vienen.
  /// Los valores van en [whereArgs] (los `?`), nunca pegados al SQL:
  /// eso evita errores e inyección SQL.
  Future<List<Observacion>> listar({Filtros filtros = const Filtros(), String texto = ''}) async {
    final condiciones = <String>[];
    final args = <Object?>[];

    if (filtros.desde != null) {
      final d = filtros.desde!;
      condiciones.add('fecha_hora >= ?');
      args.add(DateTime(d.year, d.month, d.day).toIso8601String());
    }
    if (filtros.hasta != null) {
      final h = filtros.hasta!;
      condiciones.add('fecha_hora < ?'); // hasta el final de ese día
      args.add(DateTime(h.year, h.month, h.day + 1).toIso8601String());
    }
    if (filtros.categoria != null) {
      condiciones.add('categoria = ?');
      args.add(filtros.categoria);
    }
    if (filtros.lugar.trim().isNotEmpty) {
      condiciones.add('ubicacion_texto LIKE ?');
      args.add('%${filtros.lugar.trim()}%');
    }
    if (texto.trim().isNotEmpty) {
      condiciones.add('(titulo LIKE ? OR descripcion LIKE ?)');
      args.addAll(['%${texto.trim()}%', '%${texto.trim()}%']);
    }

    final filas = await (await db).query(
      'observacion',
      where: condiciones.isEmpty ? null : condiciones.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'fecha_hora DESC',
    );
    return filas.map(Observacion.fromMap).toList();
  }

  // -------------------------------------------------------------- Perfil

  Future<Perfil> obtenerPerfil() async {
    final filas = await (await db).query('perfil', where: 'id = 1');
    return filas.isEmpty ? Perfil.porDefecto() : Perfil.fromMap(filas.first);
  }

  Future<void> guardarPerfil(Perfil perfil) async {
    await (await db).insert('perfil', perfil.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // ------------------------------------------------------- Borrar todo

  /// Seguridad: cierra y BORRA el archivo de la base de datos,
  /// y elimina todas las fotos, audios y archivos temporales.
  /// La próxima vez que se use [db] se crea una base nueva y vacía.
  Future<void> borrarTodo() async {
    await _db?.close();
    _db = null;
    await deleteDatabase(await _ruta());
    await MediaService.borrarTodo();
  }
}
