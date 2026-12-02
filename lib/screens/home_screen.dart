import 'package:flutter/material.dart';

import '../estado.dart';
import '../theme.dart';
import '../widgets/borrar_todo.dart';
import 'acerca_screen.dart';
import 'form_screen.dart';
import 'lista_screen.dart';

/// Pantalla principal con dos pestañas: Observaciones y Acerca de.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _pestana = 0;

  Future<void> _nueva() async {
    final guardado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const FormScreen()),
    );
    if (guardado == true) notificarCambio();
  }

  @override
  Widget build(BuildContext context) {
    final esNoche = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [
          Icon(Icons.auto_awesome, color: AppColores.estrella),
          SizedBox(width: 8),
          Text('Cielo Obs RD'),
        ]),
        actions: [
          IconButton(
            tooltip: esNoche ? 'Modo día' : 'Modo noche',
            icon: Icon(esNoche ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => temaModo.value = esNoche ? ThemeMode.light : ThemeMode.dark,
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'borrar') confirmarYBorrarTodo(context);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'borrar',
                child: ListTile(
                  leading: Icon(Icons.delete_forever, color: AppColores.peligro),
                  title: Text('Borrar Todo'),
                ),
              ),
            ],
          ),
        ],
      ),
      // IndexedStack mantiene viva cada pestaña (no pierde el scroll ni filtros).
      body: IndexedStack(
        index: _pestana,
        children: const [ListaScreen(), AcercaScreen()],
      ),
      floatingActionButton: _pestana == 0
          ? FloatingActionButton.extended(
              onPressed: _nueva,
              icon: const Icon(Icons.add),
              label: const Text('Nueva observación'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _pestana,
        onDestinationSelected: (i) => setState(() => _pestana = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.nights_stay_outlined), selectedIcon: Icon(Icons.nights_stay), label: 'Observaciones'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Acerca de'),
        ],
      ),
    );
  }
}
