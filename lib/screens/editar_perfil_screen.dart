import 'dart:io';

import 'package:flutter/material.dart';

import '../data/db_helper.dart';
import '../models/perfil.dart';
import '../services/media_service.dart';

/// Edita los datos del observador que aparecen en "Acerca de".
class EditarPerfilScreen extends StatefulWidget {
  final Perfil perfil;
  const EditarPerfilScreen({super.key, required this.perfil});

  @override
  State<EditarPerfilScreen> createState() => _EditarPerfilScreenState();
}

class _EditarPerfilScreenState extends State<EditarPerfilScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.perfil.nombre);
  late final _apellido = TextEditingController(text: widget.perfil.apellido);
  late final _matricula = TextEditingController(text: widget.perfil.matricula);
  late final _frase = TextEditingController(text: widget.perfil.frase);
  late String? _foto = widget.perfil.fotoPath;
  bool _guardado = false;

  @override
  void dispose() {
    // Foto nueva elegida pero sin guardar -> se borra para no dejar basura.
    if (!_guardado && _foto != widget.perfil.fotoPath) MediaService.borrarArchivo(_foto);
    _nombre.dispose();
    _apellido.dispose();
    _matricula.dispose();
    _frase.dispose();
    super.dispose();
  }

  Future<void> _elegirFoto(bool camara) async {
    final ruta = await MediaService.elegirFoto(desdeCamara: camara);
    if (ruta == null) return;
    if (_foto != widget.perfil.fotoPath) MediaService.borrarArchivo(_foto);
    setState(() => _foto = ruta);
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    await DbHelper.instance.guardarPerfil(Perfil(
      nombre: _nombre.text.trim(),
      apellido: _apellido.text.trim(),
      matricula: _matricula.text.trim(),
      frase: _frase.text.trim(),
      fotoPath: _foto,
    ));
    if (_foto != widget.perfil.fotoPath) await MediaService.borrarArchivo(widget.perfil.fotoPath);
    _guardado = true;
    if (mounted) Navigator.pop(context, true);
  }

  String? _requerido(String? v) => (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar perfil')),
      body: Form(
        key: _formKey,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Center(
            child: CircleAvatar(
              radius: 56,
              backgroundImage: _foto != null ? FileImage(File(_foto!)) : null,
              child: _foto == null ? const Icon(Icons.person, size: 56) : null,
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            TextButton.icon(
                onPressed: () => _elegirFoto(true), icon: const Icon(Icons.photo_camera), label: const Text('Cámara')),
            TextButton.icon(
                onPressed: () => _elegirFoto(false), icon: const Icon(Icons.photo_library), label: const Text('Galería')),
          ]),
          const SizedBox(height: 8),
          TextFormField(controller: _nombre, decoration: const InputDecoration(labelText: 'Nombre'), validator: _requerido),
          const SizedBox(height: 12),
          TextFormField(controller: _apellido, decoration: const InputDecoration(labelText: 'Apellido'), validator: _requerido),
          const SizedBox(height: 12),
          TextFormField(controller: _matricula, decoration: const InputDecoration(labelText: 'Matrícula'), validator: _requerido),
          const SizedBox(height: 12),
          TextFormField(
            controller: _frase,
            minLines: 2,
            maxLines: 5,
            decoration: const InputDecoration(labelText: 'Frase motivadora'),
            validator: _requerido,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(onPressed: _guardar, icon: const Icon(Icons.save), label: const Text('Guardar')),
        ]),
      ),
    );
  }
}
