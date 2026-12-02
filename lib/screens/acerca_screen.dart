import 'dart:io';

import 'package:flutter/material.dart';

import '../data/db_helper.dart';
import '../estado.dart';
import '../models/perfil.dart';
import '../theme.dart';
import '../widgets/borrar_todo.dart';
import '../widgets/cielo_estrellado.dart';
import 'editar_perfil_screen.dart';

/// "Acerca de": datos del observador + zona de seguridad (Borrar Todo).
class AcercaScreen extends StatefulWidget {
  const AcercaScreen({super.key});

  @override
  State<AcercaScreen> createState() => _AcercaScreenState();
}

class _AcercaScreenState extends State<AcercaScreen> {
  Perfil? _perfil;

  @override
  void initState() {
    super.initState();
    datosCambiados.addListener(_cargar);
    _cargar();
  }

  @override
  void dispose() {
    datosCambiados.removeListener(_cargar);
    super.dispose();
  }

  Future<void> _cargar() async {
    final p = await DbHelper.instance.obtenerPerfil();
    if (mounted) setState(() => _perfil = p);
  }

  Future<void> _editar() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EditarPerfilScreen(perfil: _perfil!)),
    );
    if (ok == true) notificarCambio();
  }

  @override
  Widget build(BuildContext context) {
    final p = _perfil;
    if (p == null) return const Center(child: CircularProgressIndicator());
    final tema = Theme.of(context);
    final tieneFoto = p.fotoPath != null && File(p.fotoPath!).existsSync();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        CieloEstrellado(
          altura: 230,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            CircleAvatar(
              radius: 52,
              backgroundColor: AppColores.estrella,
              child: CircleAvatar(
                radius: 49,
                backgroundColor: AppColores.nocheSuperficie,
                backgroundImage: tieneFoto ? FileImage(File(p.fotoPath!)) : null,
                child: tieneFoto ? null : const Icon(Icons.person, size: 52, color: Colors.white70),
              ),
            ),
            const SizedBox(height: 12),
            Text(p.nombreCompleto,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('Matrícula ${p.matricula}', style: const TextStyle(color: Colors.white)),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              Icon(Icons.format_quote, color: tema.colorScheme.primary, size: 32),
              Text(p.frase,
                  textAlign: TextAlign.center,
                  style: tema.textTheme.titleMedium?.copyWith(fontStyle: FontStyle.italic)),
            ]),
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _editar,
          icon: const Icon(Icons.edit),
          label: const Text('Editar perfil'),
        ),
        const SizedBox(height: 16),
        const Card(
          child: Column(children: [
            ListTile(
              leading: Icon(Icons.apps),
              title: Text('cielo_obs_20197711'),
              subtitle: Text('Versión 1.0.0 · Bitácora de observaciones del cielo de RD'),
            ),
            ListTile(
              leading: Icon(Icons.wifi_off),
              title: Text('Funciona 100% sin internet'),
              subtitle: Text('Datos en SQLite y archivos en el almacenamiento interno del teléfono'),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        // Zona de peligro
        Card(
          color: AppColores.peligro.withValues(alpha: 0.12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Row(children: [
                Icon(Icons.shield_outlined, color: AppColores.peligro),
                SizedBox(width: 8),
                Text('Seguridad y privacidad', style: TextStyle(fontWeight: FontWeight.bold)),
              ]),
              const SizedBox(height: 8),
              const Text('Al terminar la jornada, borra toda la información para dejar el equipo limpio.'),
              const SizedBox(height: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: AppColores.peligro),
                onPressed: () => confirmarYBorrarTodo(context),
                icon: const Icon(Icons.delete_forever),
                label: const Text('Borrar Todo'),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}
