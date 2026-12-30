import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:misiones/juego/avatar.dart';
import 'package:misiones/juego/partida.dart';
import 'package:misiones/main.dart';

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
    await tester.ensureVisible(find.text('Camiseta roja'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Camiseta roja'));
    await tester.pumpAndSettle();
    expect(p.aspecto.puesto[Ranura.camiseta], isNull);
  });
}
