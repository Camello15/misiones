import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../atajos.dart';
import '../juego/modelos.dart';
import '../juego/partida.dart';
import 'avatar_pixel.dart';
import 'cosmeticos.dart';
import 'dialogos.dart';
import 'editor_mision.dart';
import 'icono_mision.dart';
import 'tema.dart';

class Inicio extends StatefulWidget {
  const Inicio({super.key, required this.partida});

  final Partida partida;

  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> with WidgetsBindingObserver {
  int _pestana = 0;
  bool _verPremios = false;
  late final Timer _reloj;

  Partida get p => widget.partida;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Actualiza la cuenta atrás y detecta la medianoche con la app abierta.
    _reloj = Timer.periodic(const Duration(seconds: 1), (_) {
      p.cerrarDiasPasados();
      if (p.castigoHasta != null) setState(() {});
    });
  }

  @override
  void dispose() {
    _reloj.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) p.cerrarDiasPasados();
  }

  void _aviso(String texto) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(texto)));

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: p,
    builder: (context, _) => Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _Estado(p),
            if (p.tiendaCerrada) _Castigo(p),
            Expanded(
              child: switch (_pestana) {
                0 => _hoy(),
                1 => _plan(),
                2 => PestanaAvatar(
                  p,
                  irATienda: () => setState(() {
                    _verPremios = false;
                    _pestana = 3;
                  }),
                ),
                3 => _tienda(),
                _ => _diario(),
              },
            ),
          ],
        ),
      ),
      floatingActionButton: switch (_pestana) {
        0 || 1 => FloatingActionButton.extended(
          icon: const Icon(Icons.add),
          label: const Text('Misión'),
          onPressed: () => abrirEditorMision(context, p),
        ),
        3 when _verPremios => FloatingActionButton.extended(
          icon: const Icon(Icons.add),
          label: const Text('Premio'),
          onPressed: () => mostrarNuevoPremio(context, p),
        ),
        4 => FloatingActionButton.extended(
          icon: const Icon(Icons.save),
          label: const Text('Copia y plan'),
          onPressed: () => mostrarCopia(context, p),
        ),
        _ => null,
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _pestana,
        onDestinationSelected: (i) => setState(() => _pestana = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.flag), label: 'Hoy'),
          NavigationDestination(
            icon: Icon(Icons.calendar_month),
            label: 'Plan',
          ),
          NavigationDestination(icon: Icon(Icons.face), label: 'Avatar'),
          NavigationDestination(icon: Icon(Icons.storefront), label: 'Tienda'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'Diario'),
        ],
      ),
    ),
  );

  Widget _lista(List<Widget> hijos, String vacio) => hijos.isEmpty
      ? Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(vacio, textAlign: TextAlign.center),
          ),
        )
      : ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
          children: hijos,
        );

  Widget _hoy() {
    final hoy = p.misionesDeHoy;
    final hechas = hoy.where(p.estaHecha).length;
    return _lista([
      if (hoy.isNotEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Misiones de hoy',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                hechas == hoy.length
                    ? '¡Todas cumplidas!'
                    : '$hechas de ${hoy.length}',
                style: const TextStyle(color: Tono.tenue),
              ),
            ],
          ),
        ),
      for (final m in hoy)
        Card(
          child: CheckboxListTile(
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
            value: p.estaHecha(m),
            secondary: IconoMision(emoji: m.icono, foto: m.foto),
            title: Text(
              m.titulo,
              style: p.estaHecha(m)
                  ? const TextStyle(
                      decoration: TextDecoration.lineThrough,
                      color: Tono.tenue,
                    )
                  : null,
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Wrap(
                spacing: 12,
                runSpacing: 2,
                children: [
                  if (m.hora != null)
                    _Dato(Icons.schedule, Tono.tenue, m.hora!),
                  _Dato(Icons.star, Tono.xp, '+${m.dificultad.xp} XP'),
                  _Dato(
                    Icons.monetization_on,
                    Tono.oro,
                    '+${m.dificultad.monedas}',
                    significado: '${m.dificultad.monedas} monedas',
                  ),
                  if (!p.estaHecha(m))
                    _Dato(
                      Icons.heart_broken,
                      Tono.vida,
                      '-${m.dificultad.dano}',
                      significado:
                          'si fallas pierdes ${m.dificultad.dano} de vida',
                    ),
                ],
              ),
            ),
            onChanged: (marcar) {
              if (marcar!) {
                p.completar(m);
                _aviso(
                  '¡Cumplida! +${m.dificultad.xp} XP y '
                  '+${m.dificultad.monedas} monedas',
                );
              } else if (!p.desmarcar(m)) {
                _aviso('Ya gastaste esas monedas: no se puede deshacer.');
              }
            },
          ),
        ),
    ], 'No hay misiones para hoy.\nCrea la primera con el botón de abajo.');
  }

  Widget _plan() => _lista([
    for (final m in p.misionesActivas)
      Card(
        child: ListTile(
          leading: IconoMision(emoji: m.icono, foto: m.foto),
          onTap: () => abrirEditorMision(context, p, m),
          title: Text(m.titulo),
          subtitle: Text(
            '${m.hora == null ? '' : '${m.hora} · '}'
            '${m.dificultad.nombre} · ${resumenDias(m.dias)}',
          ),
          trailing: IconButton(
            tooltip: 'Retirar misión',
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              p.retirarMision(m);
              if (m.retiradaDesde != null) {
                _aviso('Retirada desde mañana; hoy todavía cuenta.');
              }
            },
          ),
        ),
      ),
  ], 'Aquí organizas qué misiones tocan cada día de la semana.');

  Widget _tienda() => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: SizedBox(
          width: double.infinity,
          child: SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: false,
                icon: Icon(Icons.checkroom),
                label: Text('Cosméticos'),
              ),
              ButtonSegment(
                value: true,
                icon: Icon(Icons.redeem),
                label: Text('Vida real'),
              ),
            ],
            selected: {_verPremios},
            onSelectionChanged: (s) => setState(() => _verPremios = s.first),
          ),
        ),
      ),
      Expanded(child: _verPremios ? _premios() : TiendaCosmeticos(p)),
    ],
  );

  Widget _premios() => _lista([
    for (final premio in p.premios)
      Card(
        child: ListTile(
          title: Text(premio.nombre),
          subtitle: Align(
            alignment: Alignment.centerLeft,
            child: Precio(premio.precio, alcanza: p.monedas >= premio.precio),
          ),
          leading: IconButton(
            tooltip: 'Quitar premio',
            icon: const Icon(Icons.close),
            onPressed: () => p.quitarPremio(premio),
          ),
          trailing: FilledButton(
            onPressed: p.tiendaCerrada || p.monedas < premio.precio
                ? null
                : () {
                    if (p.comprar(premio)) {
                      _aviso('¡Te lo ganaste! Disfruta: ${premio.nombre}');
                    }
                  },
            child: const Text('Canjear'),
          ),
        ),
      ),
  ], 'Agrega los gustos que quieras ganarte.');

  Widget _diario() => _lista([
    for (final e in p.diario)
      ListTile(
        dense: true,
        title: Text(e.texto),
        subtitle: Text(
          '${claveDia(e.fecha)} ${e.fecha.hour.toString().padLeft(2, '0')}:'
          '${e.fecha.minute.toString().padLeft(2, '0')}',
        ),
      ),
  ], 'Aquí quedará la historia de tu partida.');
}

/// Icono con un dato corto al lado.
class _Dato extends StatelessWidget {
  const _Dato(this.icono, this.color, this.texto, {this.significado});

  final IconData icono;
  final Color color;
  final String texto;

  /// Lo que lee VoiceOver cuando el icono es el que explica la cifra.
  final String? significado;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icono, size: 16, color: color),
      const SizedBox(width: 4),
      Text(texto, semanticsLabel: significado),
    ],
  );
}

class _Estado extends StatelessWidget {
  const _Estado(this.p);

  final Partida p;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
    child: Row(
      children: [
        RetratoAvatar(p.aspecto),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                children: [
                  Text(
                    'Nivel ${p.nivel}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  _Dato(
                    Icons.monetization_on,
                    Tono.oro,
                    '${p.monedas}',
                    significado: '${p.monedas} monedas',
                  ),
                  _Dato(
                    Icons.local_fire_department,
                    Tono.racha,
                    '${p.racha}',
                    significado: 'racha de ${p.racha} días',
                  ),
                ],
              ),
              const SizedBox(height: 4),
              _barra(context, 'Vida', p.vida, Partida.vidaMaxima, Tono.vida),
              const SizedBox(height: 4),
              _barra(context, 'XP', p.xpEnNivel, p.xpParaSubir, Tono.xp),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _barra(
    BuildContext context,
    String nombre,
    int valor,
    int maximo,
    Color color,
  ) => Row(
    children: [
      SizedBox(
        width: 36,
        child: Text(nombre, style: const TextStyle(fontSize: 13)),
      ),
      Expanded(
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: valor / maximo),
          // Respeta "Reducir movimiento" del iPhone.
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 400),
          curve: Curves.easeOut,
          builder: (_, v, _) => LinearProgressIndicator(
            value: v,
            color: color,
            backgroundColor: Tono.borde,
            minHeight: 10,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
      const SizedBox(width: 8),
      Text('$valor/$maximo', style: const TextStyle(fontSize: 13)),
    ],
  );
}

class _Castigo extends StatelessWidget {
  const _Castigo(this.p);

  final Partida p;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final r = p.castigoRestante;
    String dos(int n) => n.toString().padLeft(2, '0');
    return Card(
      color: colores.errorContainer,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: const Icon(Icons.lock),
        title: Text(
          p.castigoEnCurso
              ? 'Sin redes: ${r.inHours}:${dos(r.inMinutes % 60)}:${dos(r.inSeconds % 60)}'
              : 'Castigo: ${p.minutosPendientes} min sin redes',
        ),
        subtitle: const Text(
          'Sin YouTube, TikTok ni Facebook. La tienda está cerrada hasta que lo cumplas.',
        ),
        trailing: p.castigoEnCurso
            ? (hayAtajos
                  ? FilledButton(
                      onPressed: () => activarBloqueo(p.castigoHasta!),
                      child: const Text('Bloquear'),
                    )
                  : null)
            : FilledButton(
                onPressed: p.empezarCastigo,
                child: const Text('Empezar'),
              ),
      ),
    );
  }
}
