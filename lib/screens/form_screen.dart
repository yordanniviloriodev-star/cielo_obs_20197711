import 'dart:io';

import 'package:flutter/material.dart';

import '../data/db_helper.dart';
import '../models/observacion.dart';
import '../services/location_service.dart';
import '../services/media_service.dart';
import '../utils/constantes.dart';
import '../utils/fechas.dart';
import '../widgets/nota_voz.dart';

/// Formulario para crear (o editar, si recibe [observacion]) un registro.
/// Pensado para el campo: solo el título es obligatorio; lo demás es opcional.
class FormScreen extends StatefulWidget {
  final Observacion? observacion;
  const FormScreen({super.key, this.observacion});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final Observacion? _orig = widget.observacion;

  late final _titulo = TextEditingController(text: _orig?.titulo ?? '');
  late final _ubicacion = TextEditingController(text: _orig?.ubicacionTexto ?? '');
  late final _descripcion = TextEditingController(text: _orig?.descripcion ?? '');
  late final _duracion = TextEditingController();

  late DateTime _fechaHora = _orig?.fechaHora ?? DateTime.now();
  late String _categoria = _orig?.categoria ?? categorias.first.nombre;
  late String _condiciones = _orig?.condicionesCielo ?? condicionesCielo.first;
  late String? _direccion = _orig?.direccion;
  late String? _altura = _orig?.altura;
  late double? _lat = _orig?.lat;
  late double? _lng = _orig?.lng;
  late String? _fotoPath = _orig?.fotoPath;
  late String? _audioPath = _orig?.audioPath;

  bool _enMinutos = false;
  bool _buscandoGps = false;
  String? _errorGps;
  bool _guardado = false;

  bool get _editando => _orig != null;

  @override
  void initState() {
    super.initState();
    // Mostrar la duración guardada en minutos si es exacta, si no en segundos.
    final seg = _orig?.duracionSeg;
    if (seg != null) {
      _enMinutos = seg >= 60 && seg % 60 == 0;
      _duracion.text = (_enMinutos ? seg ~/ 60 : seg).toString();
    }
  }

  @override
  void dispose() {
    // Si el usuario salió SIN guardar, borramos los archivos nuevos que creó.
    if (!_guardado) {
      if (_fotoPath != _orig?.fotoPath) MediaService.borrarArchivo(_fotoPath);
      if (_audioPath != _orig?.audioPath) MediaService.borrarArchivo(_audioPath);
    }
    _titulo.dispose();
    _ubicacion.dispose();
    _descripcion.dispose();
    _duracion.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------- acciones

  Future<void> _capturarGps() async {
    setState(() {
      _buscandoGps = true;
      _errorGps = null;
    });
    final r = await LocationService.obtenerUbicacion();
    if (!mounted) return;
    setState(() {
      _buscandoGps = false;
      if (r.ok) {
        _lat = r.lat;
        _lng = r.lng;
      } else {
        _errorGps = r.error;
      }
    });
  }

  Future<void> _elegirFecha() async {
    final f = await showDatePicker(
      context: context,
      initialDate: _fechaHora,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (f == null || !mounted) return;
    final h = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_fechaHora));
    if (!mounted) return;
    setState(() {
      _fechaHora = DateTime(f.year, f.month, f.day, h?.hour ?? _fechaHora.hour, h?.minute ?? _fechaHora.minute);
    });
  }

  Future<void> _foto(bool camara) async {
    try {
      final ruta = await MediaService.elegirFoto(desdeCamara: camara);
      if (ruta == null) return;
      _reemplazarFoto(ruta);
    } catch (e) {
      _aviso('No se pudo obtener la foto: $e');
    }
  }

  /// Cambia la foto y borra la anterior si era una foto nueva no guardada.
  void _reemplazarFoto(String? nueva) {
    if (_fotoPath != null && _fotoPath != _orig?.fotoPath) MediaService.borrarArchivo(_fotoPath);
    setState(() => _fotoPath = nueva);
  }

  void _reemplazarAudio(String? nuevo) {
    if (_audioPath != null && _audioPath != _orig?.audioPath) MediaService.borrarArchivo(_audioPath);
    setState(() => _audioPath = nuevo);
  }

  void _aviso(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    int? duracionSeg;
    final txt = _duracion.text.trim().replaceAll(',', '.');
    if (txt.isNotEmpty) {
      final v = double.parse(txt); // ya validado
      duracionSeg = (v * (_enMinutos ? 60 : 1)).round();
    }

    final obs = Observacion(
      id: _orig?.id,
      titulo: _titulo.text.trim(),
      fechaHora: _fechaHora,
      lat: _lat,
      lng: _lng,
      ubicacionTexto: _ubicacion.text.trim().isEmpty ? null : _ubicacion.text.trim(),
      duracionSeg: duracionSeg,
      categoria: _categoria,
      condicionesCielo: _condiciones,
      direccion: _direccion,
      altura: _altura,
      descripcion: _descripcion.text.trim(),
      fotoPath: _fotoPath,
      audioPath: _audioPath,
      creadoEn: _orig?.creadoEn ?? DateTime.now(),
    );

    final orig = _orig;
    if (orig != null) {
      await DbHelper.instance.actualizar(obs);
      // Si se reemplazó o quitó la foto/audio original, borramos el archivo viejo.
      if (orig.fotoPath != _fotoPath) await MediaService.borrarArchivo(orig.fotoPath);
      if (orig.audioPath != _audioPath) await MediaService.borrarArchivo(orig.audioPath);
    } else {
      await DbHelper.instance.insertar(obs);
    }
    _guardado = true;
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  // ----------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar observación' : 'Nueva observación'),
        actions: [IconButton(onPressed: _guardar, icon: const Icon(Icons.check), tooltip: 'Guardar')],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            if (!_editando) ...[
              _Titulo('Registro rápido', Icons.bolt),
              Wrap(spacing: 8, runSpacing: 4, children: [
                for (final s in sugerencias)
                  ActionChip(
                    avatar: Icon(categoriaPorNombre(s.categoria).icono, size: 18),
                    label: Text(s.titulo),
                    onPressed: () => setState(() {
                      _titulo.text = s.titulo;
                      _categoria = s.categoria;
                    }),
                  ),
              ]),
              const SizedBox(height: 16),
            ],
            TextFormField(
              controller: _titulo,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Título de la observación *',
                hintText: 'Ej.: Halo solar',
                prefixIcon: Icon(Icons.auto_awesome),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Escribe un título' : null,
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.schedule),
                title: Text(formatearFechaHora(_fechaHora)),
                subtitle: const Text('Fecha y hora de la observación'),
                trailing: TextButton(
                  onPressed: () => setState(() => _fechaHora = DateTime.now()),
                  child: const Text('Ahora'),
                ),
                onTap: _elegirFecha,
              ),
            ),

            _Titulo('Categoría', Icons.category_outlined),
            Wrap(spacing: 8, runSpacing: 4, children: [
              for (final c in categorias)
                ChoiceChip(
                  avatar: Icon(c.icono, size: 18, color: c.color),
                  label: Text(c.nombre),
                  selected: _categoria == c.nombre,
                  onSelected: (_) => setState(() => _categoria = c.nombre),
                ),
            ]),

            _Titulo('Ubicación', Icons.place_outlined),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (_lat != null && _lng != null)
                    Row(children: [
                      const Icon(Icons.gps_fixed, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text('${_lat!.toStringAsFixed(5)}, ${_lng!.toStringAsFixed(5)}')),
                      IconButton(
                        tooltip: 'Quitar GPS',
                        onPressed: () => setState(() {
                          _lat = null;
                          _lng = null;
                        }),
                        icon: const Icon(Icons.close),
                      ),
                    ]),
                  if (_errorGps != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(_errorGps!, style: TextStyle(color: tema.colorScheme.error)),
                    ),
                  FilledButton.tonalIcon(
                    onPressed: _buscandoGps ? null : _capturarGps,
                    icon: _buscandoGps
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.my_location),
                    label: Text(_buscandoGps ? 'Buscando satélites…' : 'Capturar GPS (opcional)'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _ubicacion,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Ubicación en texto',
                      hintText: 'Sector, municipio, provincia',
                    ),
                  ),
                ]),
              ),
            ),

            _Titulo('Duración estimada', Icons.timer_outlined),
            Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _duracion,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Duración (opcional)'),
                  validator: (v) {
                    final t = (v ?? '').trim().replaceAll(',', '.');
                    if (t.isEmpty) return null;
                    final n = double.tryParse(t);
                    if (n == null || n < 0) return 'Número no válido';
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('seg')),
                  ButtonSegment(value: true, label: Text('min')),
                ],
                selected: {_enMinutos},
                onSelectionChanged: (s) => setState(() => _enMinutos = s.first),
              ),
            ]),

            _Titulo('Condiciones del cielo', Icons.wb_cloudy_outlined),
            Wrap(spacing: 8, runSpacing: 4, children: [
              for (final c in condicionesCielo)
                ChoiceChip(
                  label: Text(c),
                  selected: _condiciones == c,
                  onSelected: (_) => setState(() => _condiciones = c),
                ),
            ]),

            _Titulo('¿Dónde en el cielo?', Icons.explore_outlined),
            Wrap(spacing: 8, runSpacing: 4, children: [
              for (final d in direcciones)
                ChoiceChip(
                  label: Text(d),
                  selected: _direccion == d,
                  // Tocar de nuevo la misma opción la desmarca
                  onSelected: (sel) => setState(() => _direccion = sel ? d : null),
                ),
            ]),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 4, children: [
              for (final a in alturas)
                ChoiceChip(
                  label: Text(a),
                  selected: _altura == a,
                  onSelected: (sel) => setState(() => _altura = sel ? a : null),
                ),
            ]),

            _Titulo('Descripción detallada', Icons.notes),
            TextFormField(
              controller: _descripcion,
              minLines: 3,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Qué se vio, forma, color, movimiento…',
                alignLabelWithHint: true,
              ),
            ),

            _Titulo('Foto (opcional)', Icons.photo_camera_outlined),
            if (_fotoPath != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.file(File(_fotoPath!), height: 200, fit: BoxFit.cover),
                ),
              ),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _foto(true),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Cámara'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _foto(false),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Galería'),
                ),
              ),
              if (_fotoPath != null)
                IconButton(
                  tooltip: 'Quitar foto',
                  onPressed: () => _reemplazarFoto(null),
                  icon: const Icon(Icons.delete_outline),
                ),
            ]),

            _Titulo('Nota de voz (opcional)', Icons.mic_none),
            GrabadoraVoz(ruta: _audioPath, onCambio: _reemplazarAudio),

            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _guardar,
              icon: const Icon(Icons.save),
              label: Text(_editando ? 'Guardar cambios' : 'Guardar observación'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Subtítulo de sección con ícono.
class _Titulo extends StatelessWidget {
  final String texto;
  final IconData icono;
  const _Titulo(this.texto, this.icono);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Row(children: [
          Icon(icono, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Text(texto, style: Theme.of(context).textTheme.titleSmall),
        ]),
      );
}
