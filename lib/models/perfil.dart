/// Perfil del observador (tabla `perfil`, siempre un solo registro con id = 1).
class Perfil {
  final int id;
  final String nombre;
  final String apellido;
  final String matricula;
  final String? fotoPath;
  final String frase;

  const Perfil({
    this.id = 1,
    required this.nombre,
    required this.apellido,
    required this.matricula,
    this.fotoPath,
    required this.frase,
  });

  /// Datos iniciales que se crean junto con la base de datos.
  factory Perfil.porDefecto() => const Perfil(
        nombre: 'Yordanni',
        apellido: 'Vilorio Jiminian',
        matricula: '2019-7711',
        frase: 'La ciencia empieza cuando alguien se detiene a mirar el cielo '
            'y se pregunta "¿por qué?". Observa, anota y nunca pierdas la curiosidad.',
      );

  String get nombreCompleto => '$nombre $apellido';

  Map<String, Object?> toMap() => {
        'id': id,
        'nombre': nombre,
        'apellido': apellido,
        'matricula': matricula,
        'foto_path': fotoPath,
        'frase': frase,
      };

  factory Perfil.fromMap(Map<String, Object?> m) => Perfil(
        id: m['id'] as int,
        nombre: m['nombre'] as String,
        apellido: m['apellido'] as String,
        matricula: m['matricula'] as String,
        fotoPath: m['foto_path'] as String?,
        frase: m['frase'] as String,
      );
}
