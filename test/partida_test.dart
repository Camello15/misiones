import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:misiones/atajos.dart';
import 'package:misiones/juego/avatar.dart';
import 'package:misiones/juego/modelos.dart';
import 'package:misiones/juego/partida.dart';

const todos = {1, 2, 3, 4, 5, 6, 7};

void main() {
  late DateTime ahora;
  late Partida p;

  setUp(() {
    ahora = DateTime(2026, 12, 29, 10); // martes
    p = Partida(reloj: () => ahora);
  });

  void pasarDias(int n) {
    ahora = DateTime(ahora.year, ahora.month, ahora.day + n, 10);
    p.cerrarDiasPasados();
  }

  Mision crear([Dificultad d = Dificultad.media, Set<int> dias = todos]) {
    p.crearMision('Estudiar', d, dias);
    return p.misiones.last;
  }

  test('completar da XP y monedas una sola vez', () {
    final m = crear();
    p.completar(m);
    p.completar(m);
    expect((p.xpTotal, p.monedas), (25, 12));
  });

  test('desmarcar devuelve lo ganado, salvo que ya se haya gastado', () {
    final m = crear();
    p.completar(m);
    expect(p.desmarcar(m), isTrue);
    expect((p.xpTotal, p.monedas), (0, 0));
    p.completar(m);
    p.monedas = 0;
    expect(p.desmarcar(m), isFalse);
    expect(p.estaHecha(m), isTrue);
  });

  test('los niveles cuestan 100, 200, 300...', () {
    p.xpTotal = 99;
    expect(p.nivel, 1);
    p.xpTotal = 100;
    expect((p.nivel, p.xpEnNivel, p.xpParaSubir), (2, 0, 200));
    p.xpTotal = 300;
    expect(p.nivel, 3);
  });

  test('día perfecto: racha, monedas extra y misión lista de nuevo', () {
    final m = crear();
    p.completar(m);
    pasarDias(1);
    expect((p.racha, p.monedas, p.tiendaCerrada), (1, 22, false));
    expect(p.estaHecha(m), isFalse);
  });

  test('fallar quita vida, rompe la racha y cierra la tienda', () {
    crear();
    p
      ..racha = 4
      ..monedas = 500;
    pasarDias(1);
    expect((p.vida, p.racha, p.minutosPendientes), (90, 0, 120));
    expect(p.comprar(p.premios.first), isFalse);
    p.empezarCastigo();
    expect(p.castigoRestante, const Duration(hours: 2));
    ahora = ahora.add(const Duration(hours: 2, seconds: 1));
    expect(p.comprar(p.premios.first), isTrue);
    expect(p.monedas, 400);
  });

  test('un día sin misiones no premia ni castiga', () {
    crear(Dificultad.media, {5}); // solo viernes
    pasarDias(1);
    expect((p.racha, p.vida, p.minutosPendientes), (0, 100, 0));
  });

  test('tras una ausencia larga solo se cobran 7 días', () {
    crear(Dificultad.facil);
    pasarDias(30);
    expect((p.vida, p.minutosPendientes), (65, 240));
  });

  test('sin vida se pierde la mitad de las monedas y se revive', () {
    crear();
    p
      ..vida = 10
      ..monedas = 101;
    pasarDias(1);
    expect((p.vida, p.monedas), (100, 50));
  });

  test('retirar una misión antigua no evita el castigo de hoy', () {
    final m = crear();
    p.completar(m);
    pasarDias(1);
    p.retirarMision(m);
    expect(p.misionesDeHoy, [m]);
    pasarDias(1);
    expect(p.minutosPendientes, 120);
    expect(p.misiones, isEmpty);
  });

  test('una misión creada hoy por error se borra al instante', () {
    p.retirarMision(crear());
    expect(p.misiones, isEmpty);
  });

  test('atrasar el reloj no repite recompensas', () {
    final m = crear();
    p.completar(m);
    pasarDias(1);
    pasarDias(-1);
    pasarDias(1);
    expect((p.racha, p.vida), (1, 100));
  });

  test('guardar y cargar conserva la partida', () {
    final m = crear()..foto = Uint8List.fromList([1, 2, 3]);
    p.completar(m);
    p
      ..minutosPendientes = 120
      ..empezarCastigo();
    final texto = jsonEncode(p.toJson());
    final otra = Partida(reloj: () => ahora)
      ..cargar(jsonDecode(texto) as Map<String, dynamic>);
    expect(jsonEncode(otra.toJson()), texto);
    expect(otra.estaHecha(otra.misiones.single), isTrue);
    expect(otra.misiones.single.foto, [1, 2, 3]);
  });

  test('las misiones se ordenan por hora y las libres van al final', () {
    p
      ..crearMision('Libre', Dificultad.facil, todos)
      ..crearMision('Tarde', Dificultad.facil, todos, hora: '14:00')
      ..crearMision('Mañana', Dificultad.facil, todos, hora: '07:00');
    expect(p.misionesDeHoy.map((m) => m.titulo), ['Mañana', 'Tarde', 'Libre']);
  });

  test('un plan empieza mañana y conserva el progreso', () {
    final vieja = crear();
    p.completar(vieja);
    p.aplicarPlan({
      'tipo': 'plan',
      'misiones': [
        {'titulo': 'Barrer', 'dificultad': 'media', 'dias': todos.toList()},
      ],
      'premios': [
        {'nombre': 'Postre', 'precio': 80},
      ],
    });
    expect(p.misionesDeHoy, [vieja]);
    expect((p.monedas, p.premios.single.precio), (12, 80));
    pasarDias(1);
    expect(p.misionesDeHoy.single.titulo, 'Barrer');
    expect((p.vida, p.racha), (100, 1));
  });

  test('una copia dañada no cambia la partida', () {
    p.completar(crear());
    final antes = jsonEncode(p.toJson());
    final rota = jsonDecode(antes) as Map<String, dynamic>..remove('diario');
    expect(() => p.cargar(rota..['monedas'] = 9999), throwsA(anything));
    expect(jsonEncode(p.toJson()), antes);
  });

  test('el atajo recibe la hora de fin como número', () {
    expect(
      urlBloqueo(DateTime(2026, 12, 31, 23, 59, 30)).toString(),
      'shortcuts://run-shortcut?name=Castigo&input=text&text=202701010000',
    );
  });

  group('avatar', () {
    final capa = cosmeticosPorId['capa']!;

    test('comprar cobra una vez, lo pone y se guarda', () {
      p.monedas = 200;
      expect(p.comprarCosmetico(capa), isTrue);
      expect(p.comprarCosmetico(capa), isFalse);
      expect(p.monedas, 20);
      final otra = Partida(reloj: () => ahora)
        ..cargar(jsonDecode(jsonEncode(p.toJson())) as Map<String, dynamic>);
      expect(otra.tiene(capa), isTrue);
      expect(otra.aspecto.puesto[Ranura.espalda], 'capa');
    });

    test('no se compra sin monedas ni con castigo', () {
      expect(p.comprarCosmetico(capa), isFalse);
      p
        ..monedas = 500
        ..minutosPendientes = 120;
      expect(p.comprarCosmetico(capa), isFalse);
      p.alternarCosmetico(capa);
      expect(p.aspecto.puesto[Ranura.espalda], isNull);
    });

    test('una partida anterior al avatar se carga sin perder nada', () {
      p.completar(crear());
      final vieja = jsonDecode(jsonEncode(p.toJson())) as Map<String, dynamic>
        ..remove('aspecto')
        ..remove('cosmeticos');
      final otra = Partida(reloj: () => ahora)..cargar(vieja);
      expect((otra.monedas, otra.misiones.length), (12, 1));
      expect(otra.aspecto.puesto[Ranura.camiseta], 'camiseta_basica');
    });

    test('todos los dibujos son válidos y caben en la escena', () {
      expect(cosmeticosPorId.length, catalogo.length);
      for (final c in catalogo) {
        for (final (x, y) in dibujarCosmetico(c).keys) {
          expect(x >= -4 && x < 30 && y >= -6 && y < 31, isTrue, reason: c.id);
        }
        dibujarAvatar(p.aspecto, probando: c);
      }
      for (var i = 0; i < peinados.length; i++) {
        dibujarAvatar(p.aspecto..pelo = i);
      }
    });
  });
}
