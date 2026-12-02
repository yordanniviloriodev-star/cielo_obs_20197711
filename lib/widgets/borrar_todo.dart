import 'package:flutter/material.dart';

import '../data/db_helper.dart';
import '../estado.dart';

/// Muestra una confirmación doble y, si el usuario escribe BORRAR,
/// elimina toda la información del dispositivo.
///
/// Por qué escribir la palabra: es una acción irreversible; así se evita
/// borrar todo por un toque accidental en el campo.
Future<void> confirmarYBorrarTodo(BuildContext context) async {
  final controlador = TextEditingController();

  final confirmado = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setStateDialogo) => AlertDialog(
        icon: Icon(Icons.warning_amber_rounded, color: Theme.of(ctx).colorScheme.error, size: 40),
        title: const Text('¿Borrar todo?'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text(
            'Se eliminarán TODAS las observaciones, fotos, notas de voz y el perfil '
            'de este dispositivo. Esta acción no se puede deshacer.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: controlador,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(labelText: 'Escribe BORRAR para confirmar'),
            onChanged: (_) => setStateDialogo(() {}),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: controlador.text.trim().toUpperCase() == 'BORRAR'
                ? () => Navigator.pop(ctx, true)
                : null,
            child: const Text('Borrar todo'),
          ),
        ],
      ),
    ),
  );
  // Nota: no llamamos controlador.dispose() aquí porque el diálogo aún
  // se está cerrando (animación) y podría seguir usándolo.

  if (confirmado != true) return;
  await DbHelper.instance.borrarTodo();
  notificarCambio(); // todas las pantallas recargan (ya vacías)

  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Listo: el dispositivo quedó limpio.')),
  );
}
