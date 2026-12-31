import 'package:material_ui/material_ui.dart';

import '../juego/modelos.dart';
import '../juego/partida.dart';
import 'icono_mision.dart';
import 'tema.dart';
import 'vida_rpg.dart';

Color colorDe(Categoria c) => switch (c) {
  Categoria.gym => const Color(0xFFFF9F6B),
  Categoria.comida => const Color(0xFF6FDC9A),
  Categoria.casa => const Color(0xFFFF9CC6),
  Categoria.general => const Color(0xFF7CC7FF),
};

/// Etiqueta pequeña de color.
class Insignia extends StatelessWidget {
  const Insignia(this.texto, this.color, {super.key, this.icono});

  final String texto;
  final Color color;
  final IconData? icono;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.13),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text.rich(
      TextSpan(
        children: [
          if (icono != null)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Icon(icono, size: 14, color: color),
              ),
            ),
          TextSpan(text: texto),
        ],
      ),
      style: TextStyle(
        fontSize: 12,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    ),
  );
}

/// Pestaña Hoy: categorías, misiones, accesos rápidos y actividad.
class PanelHoy extends StatefulWidget {
  const PanelHoy(
    this.p, {
    super.key,
    required this.alAlternar,
    required this.alCrear,
  });

  final Partida p;
  final VoidCallback alCrear;
  final void Function(Mision) alAlternar;

  @override
  State<PanelHoy> createState() => _PanelHoyState();
}

class _PanelHoyState extends State<PanelHoy> {
  Categoria? _categoria;
  bool _hechas = false;

  Partida get p => widget.p;

  @override
  Widget build(BuildContext context) {
    final lista = p.misionesDeHoy
        .where((m) => _categoria == null || m.categoria == _categoria)
        .toList();
    final visibles = lista.where((m) => p.estaHecha(m) == _hechas).toList();
    final pendientes = lista.where((m) => !p.estaHecha(m)).length;
    final titulos = Theme.of(context).textTheme.titleLarge;
    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 24),
      children: [
        _Categorias(
          elegida: _categoria,
          alElegir: (c) => setState(() => _categoria = c),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: Text('Misiones de hoy', style: titulos)),
                  FilledButton.icon(
                    onPressed: widget.alCrear,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Misión'),
                  ),
                ],
              ),
              Wrap(
                children: [
                  _Vista(
                    'Pendientes',
                    pendientes,
                    activa: !_hechas,
                    alTocar: () => setState(() => _hechas = false),
                  ),
                  _Vista(
                    'Completadas',
                    lista.length - pendientes,
                    activa: _hechas,
                    alTocar: () => setState(() => _hechas = true),
                  ),
                ],
              ),
              const Divider(height: 1, color: Tono.borde),
              const SizedBox(height: 12),
              AnimatedSize(
                duration: _duracion(context),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: AnimatedSwitcher(
                  duration: _duracion(context),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  layoutBuilder: (actual, previos) => Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      // Lo que sale no empuja la altura de lo que entra.
                      for (final w in previos)
                        Positioned(top: 0, left: 0, right: 0, child: w),
                      ?actual,
                    ],
                  ),
                  transitionBuilder: (hijo, a) => FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0.06, 0),
                        end: Offset.zero,
                      ).animate(a),
                      child: hijo,
                    ),
                  ),
                  child: KeyedSubtree(
                    key: ValueKey((_categoria, _hechas)),
                    child: visibles.isEmpty
                        ? _Vacio(hechas: _hechas, hayMisiones: lista.isNotEmpty)
                        : _Cuadricula(p, visibles, widget.alAlternar),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('Tu vida RPG', style: titulos),
              const SizedBox(height: 8),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [
                    _TarjetaBloque(
                      'Buenos hábitos',
                      'Growth',
                      '🌱',
                      const Color(0xFF5BD18B),
                      () => abrirBuenosHabitos(context, p),
                    ),
                    _TarjetaBloque(
                      'Malos hábitos',
                      'Fight',
                      '⚔️',
                      Tono.vida,
                      () => abrirMalosHabitos(context, p),
                    ),
                    _TarjetaBloque(
                      'Objetivos',
                      'Goals',
                      '🎯',
                      Tono.oro,
                      () => abrirObjetivos(context, p),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text('Actividad reciente', style: titulos),
              const SizedBox(height: 8),
              _Actividad(p.diario.take(5).toList()),
            ],
          ),
        ),
      ],
    );
  }
}

/// Respeta "Reducir movimiento" del iPhone.
Duration _duracion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : const Duration(milliseconds: 260);

class _Categorias extends StatelessWidget {
  const _Categorias({required this.elegida, required this.alElegir});

  final Categoria? elegida;
  final void Function(Categoria?) alElegir;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      spacing: 6,
      children: [
        for (final c in [null, ...Categoria.values])
          Semantics(
            button: true,
            selected: c == elegida,
            child: GestureDetector(
              key: ValueKey('categoria-${c?.name ?? 'todas'}'),
              behavior: HitTestBehavior.opaque,
              onTap: () => alElegir(c),
              child: AnimatedContainer(
                duration: _duracion(context),
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: c == elegida ? Tono.acento : Tono.tarjeta,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: c == elegida ? Tono.acento : Tono.borde,
                  ),
                ),
                child: Center(
                  child: Text(
                    c == null ? '✨ Todas' : '${c.emoji} ${c.nombre}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: c == elegida ? Tono.sobreAcento : Tono.texto,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Pestaña pequeña subrayada, al estilo de las vistas de Notion.
class _Vista extends StatelessWidget {
  const _Vista(
    this.nombre,
    this.cuenta, {
    required this.activa,
    required this.alTocar,
  });

  final String nombre;
  final int cuenta;
  final bool activa;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: activa,
    button: true,
    child: InkWell(
      onTap: alTocar,
      child: AnimatedContainer(
        duration: _duracion(context),
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: activa ? Tono.acento : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          '$nombre  $cuenta',
          style: TextStyle(
            fontWeight: activa ? FontWeight.w600 : FontWeight.w400,
            color: activa ? Tono.texto : Tono.tenue,
          ),
        ),
      ),
    ),
  );
}

class _Vacio extends StatelessWidget {
  const _Vacio({required this.hechas, required this.hayMisiones});

  final bool hechas;
  final bool hayMisiones;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Tono.borde),
    ),
    child: Text(
      !hayMisiones
          ? 'Hoy no hay misiones aquí.\nCrea una con el botón + Misión.'
          : hechas
          ? 'Aún no completas ninguna aquí.\n¡La primera es la que más cuesta!'
          : '🎉 ¡Todo listo por aquí!',
      textAlign: TextAlign.center,
      style: const TextStyle(color: Tono.tenue),
    ),
  );
}

/// Dos columnas en iPhone; una si la letra del sistema es muy grande.
class _Cuadricula extends StatelessWidget {
  const _Cuadricula(this.p, this.tarjetas, this.alAlternar);

  final Partida p;
  final List<Mision> tarjetas;
  final void Function(Mision) alAlternar;

  @override
  Widget build(BuildContext context) {
    final columnas = MediaQuery.textScalerOf(context).scale(10) > 12.5 ? 1 : 2;
    return Column(
      spacing: 10,
      children: [
        for (var i = 0; i < tarjetas.length; i += columnas)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                for (var c = i; c < i + columnas; c++)
                  Expanded(
                    child: c < tarjetas.length
                        ? _Tarjeta(
                            p,
                            tarjetas[c],
                            () => alAlternar(tarjetas[c]),
                          )
                        : const SizedBox(),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta(this.p, this.t, this.alAlternar);

  final Partida p;
  final Mision t;
  final VoidCallback alAlternar;

  @override
  Widget build(BuildContext context) {
    final hecha = p.estaHecha(t);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconoMision(emoji: t.icono, foto: t.foto, tamano: 36),
                Insignia(t.categoria.nombre, colorDe(t.categoria)),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              t.titulo,
              style: TextStyle(
                fontSize: 15,
                height: 1.25,
                fontWeight: FontWeight.w600,
                color: hecha ? Tono.tenue : Tono.texto,
                decoration: hecha ? TextDecoration.lineThrough : null,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                Insignia('+${t.dificultad.xp} XP', Tono.xp),
                Insignia('+${t.dificultad.monedas} monedas', Tono.oro),
                if (t.obligatoria && !hecha)
                  Insignia('-${t.dificultad.dano} HP si fallas', Tono.vida),
                if (t.hora != null)
                  Insignia(t.hora!, Tono.tenue, icono: Icons.schedule),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              t.vecesSemana == null
                  ? textoRacha(t, p.rachaDe(t))
                  : '${p.vecesEstaSemana(t)} de ${t.vecesSemana} esta semana\n'
                        '${textoRacha(t, p.rachaDe(t))}',
              style: const TextStyle(fontSize: 12, color: Tono.tenue),
            ),
            const Spacer(),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: hecha
                  ? OutlinedButton(
                      onPressed: alAlternar,
                      child: const Text('Deshacer'),
                    )
                  : FilledButton.icon(
                      onPressed: alAlternar,
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Listo'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TarjetaBloque extends StatelessWidget {
  const _TarjetaBloque(
    this.nombre,
    this.lema,
    this.emoji,
    this.color,
    this.alTocar,
  );

  final String nombre;
  final String lema;
  final String emoji;
  final Color color;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      button: true,
      child: Card(
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: alTocar,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 112),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 26)),
                  const SizedBox(height: 6),
                  Text(
                    nombre,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(lema, style: TextStyle(fontSize: 12, color: color)),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Actividad extends StatelessWidget {
  const _Actividad(this.eventos);

  final List<Evento> eventos;

  static String _cuando(DateTime f) {
    final ahora = DateTime.now();
    final hora =
        '${f.hour.toString().padLeft(2, '0')}:'
        '${f.minute.toString().padLeft(2, '0')}';
    if (claveDia(f) == claveDia(ahora)) return 'Hoy $hora';
    final ayer = DateTime(ahora.year, ahora.month, ahora.day - 1);
    if (claveDia(f) == claveDia(ayer)) return 'Ayer $hora';
    return '${f.day}/${f.month} $hora';
  }

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Column(
      children: [
        if (eventos.isEmpty)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Aquí verás lo que vayas ganando y perdiendo.',
              style: TextStyle(color: Tono.tenue),
            ),
          ),
        for (final (i, e) in eventos.indexed) ...[
          if (i > 0) const Divider(height: 1, color: Tono.borde),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: MediaQuery.textScalerOf(context).scale(76),
                  child: Text(
                    _cuando(e.fecha),
                    style: const TextStyle(fontSize: 13, color: Tono.tenue),
                  ),
                ),
                Expanded(
                  child: Text(
                    e.texto,
                    style: const TextStyle(fontSize: 13, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}
