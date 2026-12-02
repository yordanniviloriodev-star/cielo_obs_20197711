import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:record/record.dart';

import '../services/media_service.dart';
import '../utils/fechas.dart';

/// Grabadora de notas de voz para el formulario.
/// Avisa al padre con [onCambio] la ruta nueva (o null si se elimina).
class GrabadoraVoz extends StatefulWidget {
  final String? ruta;
  final ValueChanged<String?> onCambio;
  const GrabadoraVoz({super.key, required this.ruta, required this.onCambio});

  @override
  State<GrabadoraVoz> createState() => _GrabadoraVozState();
}

class _GrabadoraVozState extends State<GrabadoraVoz> {
  final _grabadora = AudioRecorder();
  bool _grabando = false;
  int _segundos = 0;
  Timer? _reloj;

  Future<void> _iniciar() async {
    // hasPermission() también muestra la ventana de permiso del micrófono.
    if (!await _grabadora.hasPermission()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Se necesita permiso del micrófono.')));
      return;
    }
    final ruta = await MediaService.nuevaRuta('voz', 'm4a');
    await _grabadora.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: ruta);
    if (!mounted) return;
    setState(() {
      _grabando = true;
      _segundos = 0;
    });
    _reloj = Timer.periodic(const Duration(seconds: 1), (_) => setState(() => _segundos++));
  }

  Future<void> _detener() async {
    _reloj?.cancel();
    final ruta = await _grabadora.stop();
    if (!mounted) return;
    setState(() => _grabando = false);
    widget.onCambio(ruta);
  }

  @override
  void dispose() {
    _reloj?.cancel();
    _grabadora.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rojo = Theme.of(context).colorScheme.error;

    if (_grabando) {
      return Row(children: [
        Icon(Icons.fiber_manual_record, color: rojo),
        const SizedBox(width: 8),
        Text('Grabando… ${formatearDuracion(_segundos)}'),
        const Spacer(),
        FilledButton.icon(
          onPressed: _detener,
          style: FilledButton.styleFrom(backgroundColor: rojo),
          icon: const Icon(Icons.stop),
          label: const Text('Detener'),
        ),
      ]);
    }

    if (widget.ruta == null) {
      return OutlinedButton.icon(
        onPressed: _iniciar,
        icon: const Icon(Icons.mic),
        label: const Text('Grabar nota de voz'),
      );
    }

    return Column(children: [
      // La key hace que el reproductor se cree de nuevo si cambia el audio.
      ReproductorAudio(key: ValueKey(widget.ruta), ruta: widget.ruta!),
      Row(mainAxisAlignment: MainAxisAlignment.end, children: [
        TextButton.icon(onPressed: _iniciar, icon: const Icon(Icons.mic), label: const Text('Regrabar')),
        TextButton.icon(
          onPressed: () => widget.onCambio(null),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Quitar'),
        ),
      ]),
    ]);
  }
}

/// Reproductor sencillo: play/pausa + barra de progreso.
class ReproductorAudio extends StatefulWidget {
  final String ruta;
  const ReproductorAudio({super.key, required this.ruta});

  @override
  State<ReproductorAudio> createState() => _ReproductorAudioState();
}

class _ReproductorAudioState extends State<ReproductorAudio> {
  final _player = AudioPlayer();
  final _subs = <StreamSubscription>[];
  bool _reproduciendo = false;
  Duration _posicion = Duration.zero;
  Duration _duracion = Duration.zero;

  @override
  void initState() {
    super.initState();
    // Los "streams" son flujos de eventos: el reproductor nos avisa cambios.
    _subs.add(_player.onPlayerStateChanged
        .listen((s) => setState(() => _reproduciendo = s == PlayerState.playing)));
    _subs.add(_player.onPositionChanged.listen((p) => setState(() => _posicion = p)));
    _subs.add(_player.onDurationChanged.listen((d) => setState(() => _duracion = d)));
    _subs.add(_player.onPlayerComplete.listen((_) => setState(() {
          _reproduciendo = false;
          _posicion = Duration.zero;
        })));
  }

  Future<void> _alternar() async {
    if (_reproduciendo) {
      await _player.pause();
    } else {
      await _player.play(DeviceFileSource(widget.ruta));
    }
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxMs = _duracion.inMilliseconds.toDouble();
    final valor = _posicion.inMilliseconds.toDouble().clamp(0.0, maxMs > 0 ? maxMs : 1.0);
    return Row(children: [
      IconButton.filledTonal(
        iconSize: 30,
        onPressed: _alternar,
        icon: Icon(_reproduciendo ? Icons.pause : Icons.play_arrow),
      ),
      Expanded(
        child: Slider(
          value: valor,
          max: maxMs > 0 ? maxMs : 1.0,
          onChanged: maxMs > 0 ? (v) => _player.seek(Duration(milliseconds: v.toInt())) : null,
        ),
      ),
      Text('${formatearDuracion(_posicion.inSeconds)} / ${formatearDuracion(_duracion.inSeconds)}',
          style: Theme.of(context).textTheme.bodySmall),
    ]);
  }
}
