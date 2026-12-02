import 'package:flutter/material.dart';

import '../models/filtros.dart';
import '../utils/constantes.dart';
import '../utils/fechas.dart';

/// Hoja inferior para elegir filtros. Devuelve un [Filtros] con Navigator.pop.
class FiltroSheet extends StatefulWidget {
  final Filtros inicial;
  const FiltroSheet({super.key, required this.inicial});

  @override
  State<FiltroSheet> createState() => _FiltroSheetState();
}

class _FiltroSheetState extends State<FiltroSheet> {
  late DateTime? _desde = widget.inicial.desde;
  late DateTime? _hasta = widget.inicial.hasta;
  late String? _categoria = widget.inicial.categoria;
  late final _lugar = TextEditingController(text: widget.inicial.lugar);

  @override
  void dispose() {
    _lugar.dispose();
    super.dispose();
  }

  Future<DateTime?> _elegirFecha(DateTime? actual) => showDatePicker(
        context: context,
        initialDate: actual ?? DateTime.now(),
        firstDate: DateTime(2000),
        lastDate: DateTime.now().add(const Duration(days: 1)),
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Sube la hoja cuando aparece el teclado
      padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Filtrar observaciones', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          const Text('Fecha'),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.event),
                label: Text(_desde == null ? 'Desde' : formatearFecha(_desde!)),
                onPressed: () async {
                  final f = await _elegirFecha(_desde);
                  if (f != null) setState(() => _desde = f);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.event),
                label: Text(_hasta == null ? 'Hasta' : formatearFecha(_hasta!)),
                onPressed: () async {
                  final f = await _elegirFecha(_hasta);
                  if (f != null) setState(() => _hasta = f);
                },
              ),
            ),
          ]),
          const SizedBox(height: 16),
          const Text('Categoría'),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 4, children: [
            ChoiceChip(
              label: const Text('Todas'),
              selected: _categoria == null,
              onSelected: (_) => setState(() => _categoria = null),
            ),
            for (final c in categorias)
              ChoiceChip(
                avatar: Icon(c.icono, size: 18, color: c.color),
                label: Text(c.nombre),
                selected: _categoria == c.nombre,
                onSelected: (_) => setState(() => _categoria = c.nombre),
              ),
          ]),
          const SizedBox(height: 16),
          TextField(
            controller: _lugar,
            decoration: const InputDecoration(
              labelText: 'Lugar (sector, municipio o provincia)',
              prefixIcon: Icon(Icons.place_outlined),
            ),
          ),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context, const Filtros()),
                child: const Text('Limpiar'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () => Navigator.pop(
                  context,
                  Filtros(desde: _desde, hasta: _hasta, categoria: _categoria, lugar: _lugar.text),
                ),
                child: const Text('Aplicar'),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}
