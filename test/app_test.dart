import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:misiones/juego/avatar.dart';
import 'package:misiones/juego/modelos.dart';
import 'package:misiones/juego/partida.dart';
import 'package:misiones/main.dart';
import 'package:misiones/ui/editor_mision.dart';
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
    await tester.ensureVisible(find.text('Listo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Listo'));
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
    testWidgets('panel de hoy a $ancho px con letra x$letra', (tester) async {
      tester.view.physicalSize = Size(ancho, 760);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = letra;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      const dias = {1, 2, 3, 4, 5, 6, 7};
      final p = Partida()
        ..crearMision(
          'Ir a entrenar',
          Dificultad.dificil,
          dias,
          categoria: Categoria.gym,
          obligatoria: true,
          vecesSemana: 3,
          hora: '18:00',
        )
        ..crearMision(
          'Tomar agua',
          Dificultad.facil,
          dias,
          categoria: Categoria.comida,
        );
      Future<void> ver(Finder f, [double paso = 150]) async {
        await tester.scrollUntilVisible(
          f,
          paso,
          scrollable: find
              .descendant(
                of: find.byType(PanelHoy),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
      }

      await tester.pumpWidget(MisionesApp(partida: p));
      expect(find.text('-20 HP si fallas'), findsOneWidget);
      expect(find.textContaining('0 de 3 esta semana'), findsOneWidget);

      final comida = find.byKey(const ValueKey('categoria-comida'));
      await tester.ensureVisible(comida);
      await tester.tap(comida);
      await tester.pumpAndSettle();
      expect(find.text('Ir a entrenar'), findsNothing);
      await ver(find.text('Listo'));
      await tester.tap(find.text('Listo'));
      await tester.pumpAndSettle();
      expect(p.monedas, 5);
      expect(find.text('Hoy: +10 XP'), findsOneWidget);

      await ver(find.text('Objetivos'));
      await tester.tap(find.text('Objetivos'));
      await tester.pumpAndSettle();
      expect(find.text('0 de 3 esta semana'), findsOneWidget);
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Malos hábitos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Añadir mal hábito'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Trasnochar');
      await tester.pump();
      await tester.tap(find.text('Crear'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Caí'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sí, caí'));
      await tester.pumpAndSettle();
      expect((p.monedas, p.minutosPendientes), (0, 60));
    });
  }

  testWidgets('crear una misión semanal que baja vida', (tester) async {
    tester.view.physicalSize = const Size(390, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final p = Partida();
    await tester.pumpWidget(MisionesApp(partida: p));
    await tester.tap(find.text('Misión'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Entrenar');
    await tester.pump();
    await tester.tap(find.text('💪 Gym').last);
    for (final f in [
      find.byType(SwitchListTile),
      find.text('Veces por semana'),
      find.text('4'),
    ]) {
      await tester.scrollUntilVisible(
        f,
        150,
        scrollable: find
            .descendant(
              of: find.byType(EditorMision),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Crear'));
    await tester.pumpAndSettle();
    final m = p.misiones.single;
    expect(
      (m.categoria, m.obligatoria, m.vecesSemana),
      (Categoria.gym, true, 4),
    );
  });
}
