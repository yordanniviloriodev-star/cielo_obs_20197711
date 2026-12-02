import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/db_helper.dart';
import '../estado.dart';
import '../models/observacion.dart';
import '../services/media_service.dart';
import '../utils/constantes.dart';
import '../utils/fechas.dart';
import '../widgets/mapa_rd.dart';
import '../widgets/nota_voz.dart';
import 'form_screen.dart';

/// Detalle completo de una observación: datos, foto, audio y mapa.
class DetalleScreen extends StatefulWidget {
  final int id;
  const DetalleScreen({super.key, required this.id});

  @override
  State<DetalleScreen> createState() => _DetalleScreenState();
}

class _DetalleScreenState extends State<DetalleScreen> {
  Observacion? _obs;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final o = await DbHelper.instance.obtener(widget.id);
    if (!mounted) return;
    setState(() {
      _obs = o;
      _cargando = false;
    });
  }

  Future<void> _editar() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FormScreen(observacion: _obs)),
    );
    if (ok == true) {
      notificarCambio();
      _cargar();
    }
  }

  Future<void> _eliminar() async {
    final si = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Eliminar esta observación?'),
        content: const Text('También se borrarán su foto y su nota de voz.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (si != true) return;
    final o = _obs!;
    await MediaService.borrarArchivo(o.fotoPath);
    await MediaService.borrarArchivo(o.audioPath);
    await DbHelper.instance.eliminar(o.id!);
    notificarCambio();
    if (mounted) Navigator.pop(context);
  }

  /// Opcional: exporta la observación a JSON (y su foto) para compartirla.
  /// Usa la hoja de compartir de Android; no es necesaria para usar la app.
  Future<void> _compartir() async {
    final o = _obs!;
    try {
      final tmp = await getTemporaryDirectory();
      final json = File(p.join(tmp.path, 'observacion_${o.id}.json'));
      await json.writeAsString(const JsonEncoder.withIndent('  ').convert(o.toJsonExportable()));
      await SharePlus.instance.share(ShareParams(
        text: '🌠 ${o.titulo} — ${formatearFechaHora(o.fechaHora)} (${o.ubicacionLegible})',
        files: [XFile(json.path), if (o.fotoPath != null) XFile(o.fotoPath!)],
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('No se pudo compartir: $e')));
    }
  }

  void _verFoto(String ruta) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
          // InteractiveViewer permite hacer zoom con los dedos
          body: Center(child: InteractiveViewer(child: Image.file(File(ruta)))),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final o = _obs;
    if (o == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('La observación ya no existe.')));
    }

    final cat = categoriaPorNombre(o.categoria);
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle'),
        actions: [
          IconButton(tooltip: 'Compartir (JSON)', onPressed: _compartir, icon: const Icon(Icons.share)),
          IconButton(tooltip: 'Editar', onPressed: _editar, icon: const Icon(Icons.edit)),
          IconButton(tooltip: 'Eliminar', onPressed: _eliminar, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (o.fotoPath != null)
            GestureDetector(
              onTap: () => _verFoto(o.fotoPath!),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.file(
                  File(o.fotoPath!),
                  height: 240,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox(
                      height: 80, child: Center(child: Text('Imagen no disponible'))),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text(o.titulo, style: tema.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            Chip(avatar: Icon(cat.icono, color: cat.color, size: 18), label: Text(o.categoria)),
            Chip(avatar: const Icon(Icons.wb_cloudy_outlined, size: 18), label: Text(o.condicionesCielo)),
          ]),
          const SizedBox(height: 8),
          Card(
            child: Column(children: [
              _Dato(Icons.schedule, 'Fecha y hora', formatearFechaHora(o.fechaHora)),
              _Dato(Icons.timer_outlined, 'Duración estimada', formatearDuracion(o.duracionSeg)),
              _Dato(Icons.explore_outlined, 'Dirección en el cielo', o.direccion ?? '—'),
              _Dato(Icons.height, 'Altura estimada', o.altura ?? '—'),
              _Dato(Icons.place_outlined, 'Ubicación', o.ubicacionTexto ?? '—'),
              if (o.tieneGps)
                _Dato(Icons.gps_fixed, 'Coordenadas GPS',
                    '${o.lat!.toStringAsFixed(5)}, ${o.lng!.toStringAsFixed(5)}'),
            ]),
          ),
          if (o.descripcion.isNotEmpty) ...[
            const _Seccion('Descripción'),
            Text(o.descripcion, style: tema.textTheme.bodyLarge),
          ],
          if (o.audioPath != null) ...[
            const _Seccion('Nota de voz'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: ReproductorAudio(ruta: o.audioPath!),
              ),
            ),
          ],
          const _Seccion('Mapa'),
          if (o.tieneGps)
            MapaRD(lat: o.lat!, lng: o.lng!)
          else
            Card(
              child: ListTile(
                leading: const Icon(Icons.location_off_outlined),
                title: Text(o.ubicacionTexto ?? 'Sin ubicación registrada'),
                subtitle: const Text('No se capturó GPS en esta observación'),
              ),
            ),
          const SizedBox(height: 16),
          Text('Registrado el ${formatearFechaHora(o.creadoEn)}',
              textAlign: TextAlign.center, style: tema.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  final IconData icono;
  final String etiqueta;
  final String valor;
  const _Dato(this.icono, this.etiqueta, this.valor);

  @override
  Widget build(BuildContext context) => ListTile(
        dense: true,
        leading: Icon(icono),
        title: Text(etiqueta, style: Theme.of(context).textTheme.bodySmall),
        subtitle: Text(valor, style: Theme.of(context).textTheme.bodyLarge),
      );
}

class _Seccion extends StatelessWidget {
  final String texto;
  const _Seccion(this.texto);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Text(texto, style: Theme.of(context).textTheme.titleMedium),
      );
}
