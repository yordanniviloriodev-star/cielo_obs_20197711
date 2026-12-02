import 'package:cielo_obs_20197711/widgets/mapa_rd.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('El mapa offline dibuja un punto dentro de RD', (tester) async {
    const mapa = MapaRD(lat: 18.48, lng: -69.93); // Santo Domingo
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: mapa)));

    expect(find.byType(MapaRD), findsOneWidget);
    expect(mapa.dentroDelMapa, isTrue);
    expect(find.textContaining('fuera de República Dominicana'), findsNothing);
  });
}
