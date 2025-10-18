// This is a basic Flutter widget test.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// 🛑 CAMBIO 1: El archivo main.dart contiene la clase CineLibrePlusApp
import 'package:cinelibre_plus/main.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // 🛑 CAMBIO 2: Usar el nombre de la clase raíz de tu app.
    await tester.pumpWidget(const CineLibrePlusApp());

    // Verify that our counter starts at 0.
    // NOTE: Si tu app no usa un contador, estas pruebas fallarán o serán irrelevantes.
    // Pero la corrección del error de clase ya está hecha.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap the '+' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify that our counter has incremented.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
