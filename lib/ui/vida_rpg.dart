import 'package:material_ui/material_ui.dart';

import '../juego/modelos.dart';
import '../juego/partida.dart';
import 'dialogos.dart';
import 'icono_mision.dart';
import 'panel_hoy.dart';
import 'tema.dart';

/// Hoja inferior que se actualiza con la partida.
Future<void> _hoja(
  BuildContext context,
  Partida p,
  String titulo,
  String explicacion,
  List<Widget> Function(BuildContext) contenido,
) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => ListenableBuilder(
    listenable: p,
    builder: (hoja, _) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(titulo, style: Theme.of(hoja).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(explicacion, style: const TextStyle(color: Tono.tenue)),
            const SizedBox(height: 12),
            ...contenido(hoja),
          ],
        ),
      ),
    ),
  ),
);

/// Texto de la racha de una misión.
String textoRacha(Mision m, int racha) {
  final semanal = m.vecesSemana != null;
  return switch (racha) {
    0 => 'Empieza tu racha',
    1 => semanal ? '1 semana de racha 🏆' : '1 día de racha 🏆',
    _ => '$racha ${semanal ? 'semanas' : 'días'} de racha 🏆',
  };
}

Future<void> abrirBuenosHabitos(BuildContext context, Partida p) => _hoja(
  context,
  p,
  '🌱 Buenos hábitos',
  'Tus misiones, de la racha más larga a la más corta.',
  (_) {
    final lista = [for (final m in p.misionesActivas) (m, p.rachaDe(m))]
      ..sort((a, b) => b.$2.compareTo(a.$2));
    return [
      if (lista.isEmpty) const Text('Crea misiones para ver sus rachas.'),
      for (final (m, racha) in lista)
        Card(
          color: Tono.fondo,
          child: ListTile(
            leading: IconoMision(emoji: m.icono, foto: m.foto, tamano: 36),
            title: Text(m.titulo),
            subtitle: Text(textoRacha(m, racha)),
          ),
        ),
    ];
  },
);

Future<void> abrirObjetivos(BuildContext context, Partida p) => _hoja(
  context,
  p,
  '🎯 Objetivos de la semana',
  'Lo que cumples cierto número de veces, de lunes a domingo.',
  (_) {
    final semanales = p.misionesActivas
        .where((m) => m.vecesSemana != null)
        .toList();
    return [
      if (semanales.isEmpty)
        const Text(
          'Crea una misión con "Veces por semana" y aquí verás su avance.',
        ),
      for (final m in semanales)
        Card(
          color: Tono.fondo,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('${m.icono ?? '🚩'} ${m.titulo}'),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: (p.vecesEstaSemana(m) / m.vecesSemana!).clamp(0, 1),
                  minHeight: 8,
                  color: Tono.meta,
                  backgroundColor: Tono.borde,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 6),
                Text(
                  '${p.vecesEstaSemana(m)} de ${m.vecesSemana} esta semana',
                  style: const TextStyle(color: Tono.tenue, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
    ];
  },
);

Future<void> abrirMalosHabitos(BuildContext context, Partida p) => _hoja(
  context,
  p,
  '⚔️ Malos hábitos',
  'Si caes, pierdes monedas y sumas ${Partida.minutosMalHabito} minutos sin '
      'TikTok, YouTube ni Facebook.',
  (hoja) => [
    if (p.malosHabitos.isEmpty)
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Text('Añade el primero que quieras vencer.'),
      ),
    for (final h in p.malosHabitos)
      Card(
        color: Tono.fondo,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      h.nombre,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Insignia(switch (p.diasSinCaer(h)) {
                          1 => '1 día sin caer',
                          final n => '$n días sin caer',
                        }, Tono.meta),
                        Insignia('-${h.monedas} monedas', Tono.oro),
                      ],
                    ),
                  ],
                ),
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(foregroundColor: Tono.vida),
                onPressed: () => _confirmarCaida(hoja, p, h),
                child: const Text('Caí'),
              ),
              IconButton(
                tooltip: 'Quitar ${h.nombre}',
                icon: const Icon(Icons.close),
                onPressed: () => p.quitarMalHabito(h),
              ),
            ],
          ),
        ),
      ),
    const SizedBox(height: 8),
    FilledButton.icon(
      onPressed: () => mostrarNuevoMalHabito(hoja, p),
      icon: const Icon(Icons.add),
      label: const Text('Añadir mal hábito'),
    ),
  ],
);

Future<void> _confirmarCaida(BuildContext context, Partida p, MalHabito h) =>
    showDialog<void>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: Text('¿Caíste en "${h.nombre}"?'),
        content: Text(
          'Perderás ${h.monedas} monedas y tendrás '
          '${Partida.minutosMalHabito} minutos más de castigo. '
          'Ser honesto también cuenta.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              p.caerEn(h);
              Navigator.pop(dialogo);
            },
            child: const Text('Sí, caí'),
          ),
        ],
      ),
    );
