import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'estado.dart';
import 'screens/home_screen.dart';
import 'theme.dart';

void main() {
  // Necesario antes de usar plugins (SQLite, cámara, GPS...) al iniciar.
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CieloObsApp());
}

class CieloObsApp extends StatelessWidget {
  const CieloObsApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Se reconstruye cuando cambia el tema (noche/día).
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: temaModo,
      builder: (context, modo, _) => MaterialApp(
        title: 'cielo_obs_20197711',
        debugShowCheckedModeBanner: false,
        theme: temaDia(),
        darkTheme: temaNoche(),
        themeMode: modo,
        // Calendario y reloj en español
        locale: const Locale('es'),
        supportedLocales: const [Locale('es'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const HomeScreen(),
      ),
    );
  }
}
