import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:misiones/demo/datos.dart';
import 'package:misiones/juego/avatar.dart';
import 'package:misiones/juego/partida.dart';
import 'package:misiones/main.dart';
import 'package:misiones/ui/panel_hoy.dart';

void main() {
  testWidgets('crear una misión, cumplirla y ganar monedas', (tester) async {
    tester.view.physicalSize = const Size(360, 740); // celular pequeño
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final p = Partida();
    await tester.pumpWidget(MisionesApp(partida: p));
    await tester.tap(find.text('Misión'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Leer 20 páginas');
    await tester.pump();
    await tester.tap(find.text('📚'));
    await tester.pump();
    await tester.tap(find.text('Crear'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(p.monedas, 12);
    expect(p.misiones.single.icono, '📚');

    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leer 20 páginas'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '🦖x');
    await tester.pump();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(p.misiones.single.icono, '🦖');

    p
      ..minutosPendientes = 120
      ..empezarCastigo();
    for (final pestana in ['Plan', 'Avatar', 'Tienda', 'Diario', 'Hoy']) {
      await tester.tap(find.text(pestana));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('Sin redes'), findsOneWidget);
  });

  testWidgets('probar, comprar y quitarse un cosmético', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    // Letra grande del celular: nada debe desbordarse.
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    final p = Partida()..monedas = 35;
    await tester.pumpWidget(MisionesApp(partida: p));
    await tester.tap(find.text('Tienda'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Camiseta roja'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comprar por 30 monedas'));
    await tester.pumpAndSettle();
    expect(p.monedas, 5);
    expect(p.aspecto.puesto[Ranura.camiseta], 'camiseta_roja');

    await tester.tap(find.text('Avatar'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Camiseta roja'), 100);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Camiseta roja'));
    await tester.pumpAndSettle();
    expect(p.aspecto.puesto[Ranura.camiseta], isNull);
  });

  for (final (ancho, letra) in [(390.0, 1.0), (360.0, 1.3)]) {
    testWidgets('panel nuevo a $ancho px con letra x$letra', (tester) async {
      tester.view.physicalSize = Size(ancho, 760);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = letra;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      final demo = Demo();
      await tester.pumpWidget(MisionesApp(partida: demo.partida, demo: demo));
      expect(find.text('Entrenamiento de fuerza'), findsOneWidget);
      expect(find.text('Hoy: +50 XP'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey('categoria-comida')),
      );
      await tester.tap(find.byKey(const ValueKey('categoria-comida')));
      await tester.pumpAndSettle();
      expect(find.text('Entrenamiento de fuerza'), findsNothing);
      await tester.ensureVisible(find.text('Listo').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Listo').first);
      await tester.pumpAndSettle();
      expect(demo.partida.monedas, 125);
      expect(find.text('Comer 3 porciones de fruta'), findsNothing);
      expect(find.text('Hoy: +70 XP'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Malos hábitos'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(PanelHoy),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(find.text('Malos hábitos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Malos hábitos'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Comida chatarra'), findsOneWidget);
    });
  }
}
