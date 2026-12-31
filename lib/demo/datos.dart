import '../juego/modelos.dart';
import '../juego/partida.dart';
import '../ui/panel_hoy.dart';

/// Datos inventados para ver el diseño lleno (`?demo` en la dirección).
/// Viven solo en memoria: nunca tocan la partida guardada.
class Demo {
  Demo() {
    for (final t in tarjetas) {
      partida.crearMision(t.titulo, Dificultad.media, {
        1,
        2,
        3,
        4,
        5,
        6,
        7,
      }, icono: t.icono);
    }
    final hoy = DateTime.now();
    DateTime hora(int dias, int h, int m) =>
        DateTime(hoy.year, hoy.month, hoy.day - dias, h, m);
    partida
      ..xpTotal = 40
      ..monedas = 120
      ..racha = 4
      ..diario.addAll([
        Evento(hora(0, 10, 45), 'Ganaste +50 XP y +10 monedas por Gym'),
        Evento(hora(1, 21, 10), 'Día perfecto: +10 monedas'),
        Evento(hora(1, 19, 30), 'Ganaste +30 XP y +8 monedas por General'),
        Evento(hora(1, 13, 5), 'Canjeaste "Un postre" por 80 monedas'),
      ]);
  }

  final partida = Partida();

  final tarjetas = [
    TarjetaMision('Entrenamiento de fuerza', '🏋️', Categoria.gym, racha: 4),
    TarjetaMision(
      'Comer 3 porciones de fruta',
      '🍓',
      Categoria.comida,
      xp: 20,
      monedas: 5,
      racha: 7,
    ),
    TarjetaMision('Avanzar proyecto 1h', '💻', Categoria.general, racha: 2),
    TarjetaMision(
      'Caminar 8.000 pasos',
      '👟',
      Categoria.gym,
      xp: 30,
      monedas: 8,
      racha: 12,
    ),
    TarjetaMision(
      'Tomar 2 litros de agua',
      '💧',
      Categoria.comida,
      xp: 20,
      monedas: 5,
      racha: 9,
    ),
    TarjetaMision(
      'Ordenar la casa',
      '🧹',
      Categoria.general,
      xp: 30,
      monedas: 8,
      racha: 1,
    ),
    TarjetaMision(
      'Proteína en cada comida',
      '🍗',
      Categoria.comida,
      xp: 30,
      monedas: 8,
      racha: 3,
    ),
    TarjetaMision(
      '20 min de cardio',
      '🏃',
      Categoria.gym,
      racha: 5,
      hecha: true,
    ),
  ];

  static const bloques = [
    Bloque('Buenos hábitos', 'Growth', '🌱', 0xFF5BD18B, [
      '📚 Leer 20 minutos · 6 días',
      '😴 Dormir antes de las 23:00 · 3 días',
      '🧘 Estirar al despertar · 4 días',
    ]),
    Bloque('Malos hábitos', 'Fight', '⚔️', 0xFFFF6B6B, [
      '📱 Redes en la cama · 2 días sin caer',
      '🍟 Comida chatarra · 5 días sin caer',
      '⏰ Posponer la alarma · 1 día sin caer',
    ]),
    Bloque('Objetivos', 'Goals', '🎯', 0xFFF7C948, [
      '💪 12 entrenamientos este mes · 7 de 12',
      '💻 Terminar el proyecto · 60 %',
      '📚 Leer 2 libros · 1 de 2',
    ]),
  ];

  /// Marca o desmarca una tarjeta y mueve XP, monedas y registro.
  void alternar(TarjetaMision t) {
    t.hecha = !t.hecha;
    final signo = t.hecha ? 1 : -1;
    partida
      ..xpTotal += signo * t.xp
      ..monedas += signo * t.monedas;
    partida.diario.insert(
      0,
      Evento(
        DateTime.now(),
        t.hecha
            ? 'Ganaste +${t.xp} XP y +${t.monedas} monedas por '
                  '${t.categoria.nombre}'
            : 'Deshiciste "${t.titulo}"',
      ),
    );
  }

  /// Muestra también lo que se cree con el botón "+ Misión".
  void recogerNuevas() {
    final conocidas = {for (final t in tarjetas) t.titulo};
    for (final m in partida.misiones) {
      if (conocidas.add(m.titulo)) {
        tarjetas.insert(
          0,
          TarjetaMision(
            m.titulo,
            m.icono ?? '🚩',
            Categoria.general,
            xp: m.dificultad.xp,
            monedas: m.dificultad.monedas,
            foto: m.foto,
          ),
        );
      }
    }
  }
}
