import 'dart:io';

import 'package:flutter/material.dart';

import '../data/db_helper.dart';
import '../estado.dart';
import '../models/filtros.dart';
import '../models/observacion.dart';
import '../utils/constantes.dart';
import '../utils/fechas.dart';
import '../widgets/cielo_estrellado.dart';
import '../widgets/filtro_sheet.dart';
import 'detalle_screen.dart';

/// Listado de observaciones con búsqueda y filtros (fecha, categoría, lugar).
class ListaScreen extends StatefulWidget {
  const ListaScreen({super.key});

  @override
  State<ListaScreen> createState() => _ListaScreenState();
}

class _ListaScreenState extends State<ListaScreen> {
  List<Observacion> _items = [];
  bool _cargando = true;
  Filtros _filtros = const Filtros();
  String _texto = '';

  @override
  void initState() {
    super.initState();
    datosCambiados.addListener(_cargar); // recarga si se guarda/borra algo
    _cargar();
  }

  @override
  void dispose() {
    datosCambiados.removeListener(_cargar);
    super.dispose();
  }

  Future<void> _cargar() async {
    final datos = await DbHelper.instance.listar(filtros: _filtros, texto: _texto);
    if (!mounted) return;
    setState(() {
      _items = datos;
      _cargando = false;
    });
  }

  Future<void> _abrirFiltros() async {
    final nuevos = await showModalBottomSheet<Filtros>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => FiltroSheet(inicial: _filtros),
    );
    if (nuevos != null) {
      _filtros = nuevos;
      _cargar();
    }
  }

  /// Chips que muestran qué filtros están activos (con X para quitarlos).
  List<Widget> _chipsActivos() {
    final f = _filtros;
    return [
      if (f.desde != null)
        InputChip(
          label: Text('Desde ${formatearFecha(f.desde!)}'),
          onDeleted: () => _quitar(Filtros(hasta: f.hasta, categoria: f.categoria, lugar: f.lugar)),
        ),
      if (f.hasta != null)
        InputChip(
          label: Text('Hasta ${formatearFecha(f.hasta!)}'),
          onDeleted: () => _quitar(Filtros(desde: f.desde, categoria: f.categoria, lugar: f.lugar)),
        ),
      if (f.categoria != null)
        InputChip(
          label: Text(f.categoria!),
          onDeleted: () => _quitar(Filtros(desde: f.desde, hasta: f.hasta, lugar: f.lugar)),
        ),
      if (f.lugar.trim().isNotEmpty)
        InputChip(
          label: Text('Lugar: ${f.lugar}'),
          onDeleted: () => _quitar(Filtros(desde: f.desde, hasta: f.hasta, categoria: f.categoria)),
        ),
    ];
  }

  void _quitar(Filtros f) {
    _filtros = f;
    _cargar();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          CieloEstrellado(
            altura: 120,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('${_items.length} observacion${_items.length == 1 ? '' : 'es'}',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                Text('Hoy: ${formatearFecha(DateTime.now())} · funciona sin internet',
                    style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Buscar por título o descripción',
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                ),
                onChanged: (t) {
                  _texto = t;
                  _cargar();
                },
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: 'Filtros',
              onPressed: _abrirFiltros,
              icon: Badge(
                isLabelVisible: _filtros.hayActivos,
                child: const Icon(Icons.tune),
              ),
            ),
          ]),
          if (_filtros.hayActivos) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 4, children: _chipsActivos()),
          ],
          const SizedBox(height: 12),
          if (_cargando)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_items.isEmpty)
            _Vacio(hayFiltros: _filtros.hayActivos || _texto.isNotEmpty)
          else
            for (final o in _items) _TarjetaObservacion(o),
        ],
      ),
    );
  }
}

class _TarjetaObservacion extends StatelessWidget {
  final Observacion o;
  const _TarjetaObservacion(this.o);

  @override
  Widget build(BuildContext context) {
    final cat = categoriaPorNombre(o.categoria);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetalleScreen(id: o.id!)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            // Miniatura: la foto si existe, si no el ícono de la categoría
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 60,
                height: 60,
                child: o.fotoPath != null
                    ? Image.file(File(o.fotoPath!),
                        fit: BoxFit.cover,
                        cacheWidth: 180, // decodifica pequeño: ahorra memoria
                        errorBuilder: (_, __, ___) => _IconoCategoria(cat))
                    : _IconoCategoria(cat),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(o.titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(formatearFechaHora(o.fechaHora), style: Theme.of(context).textTheme.bodySmall),
                Text(o.ubicacionLegible,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
            Column(children: [
              if (o.tieneGps) const Icon(Icons.gps_fixed, size: 16),
              if (o.audioPath != null) const Icon(Icons.mic, size: 16),
            ]),
            const Icon(Icons.chevron_right),
          ]),
        ),
      ),
    );
  }
}

class _IconoCategoria extends StatelessWidget {
  final Categoria cat;
  const _IconoCategoria(this.cat);

  @override
  Widget build(BuildContext context) => Container(
        color: cat.color.withValues(alpha: 0.18),
        child: Icon(cat.icono, color: cat.color, size: 30),
      );
}

class _Vacio extends StatelessWidget {
  final bool hayFiltros;
  const _Vacio({required this.hayFiltros});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(children: [
          Icon(hayFiltros ? Icons.search_off : Icons.nightlight_round,
              size: 64, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 12),
          Text(
            hayFiltros
                ? 'Ninguna observación coincide con los filtros.'
                : 'Aún no hay observaciones.\n¡Mira al cielo y registra la primera!',
            textAlign: TextAlign.center,
          ),
        ]),
      );
}
