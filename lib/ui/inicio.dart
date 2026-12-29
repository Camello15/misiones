import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../atajos.dart';
import '../juego/modelos.dart';
import '../juego/partida.dart';
import 'dialogos.dart';
import 'editor_mision.dart';
import 'icono_mision.dart';

class Inicio extends StatefulWidget {
  const Inicio({super.key, required this.partida});

  final Partida partida;

  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> with WidgetsBindingObserver {
  int _pestana = 0;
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
                2 => _tienda(),
                _ => _diario(),
              },
            ),
          ],
        ),
      ),
      floatingActionButton: _pestana == 3
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.save),
              label: const Text('Copia y plan'),
              onPressed: () => mostrarCopia(context, p),
            )
          : FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: Text(_pestana == 2 ? 'Premio' : 'Misión'),
              onPressed: () => _pestana == 2
                  ? mostrarNuevoPremio(context, p)
                  : abrirEditorMision(context, p),
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _pestana,
        onDestinationSelected: (i) => setState(() => _pestana = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.flag), label: 'Hoy'),
          NavigationDestination(
            icon: Icon(Icons.calendar_month),
            label: 'Plan',
          ),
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
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 88),
          children: hijos,
        );

  Widget _hoy() => _lista([
    for (final m in p.misionesDeHoy)
      Card(
        child: CheckboxListTile(
          controlAffinity: ListTileControlAffinity.leading,
          value: p.estaHecha(m),
          secondary: IconoMision(emoji: m.icono, foto: m.foto),
          title: Text(
            m.titulo,
            style: p.estaHecha(m)
                ? const TextStyle(decoration: TextDecoration.lineThrough)
                : null,
          ),
          subtitle: Text(
            '${m.hora == null ? '' : '${m.hora} · '}'
            '${m.dificultad.nombre} · +${m.dificultad.xp} XP · '
            '+${m.dificultad.monedas} monedas · '
            'si fallas, -${m.dificultad.dano} vida',
          ),
          onChanged: (marcar) {
            if (marcar!) {
              p.completar(m);
            } else if (!p.desmarcar(m)) {
              _aviso('Ya gastaste esas monedas: no se puede deshacer.');
            }
          },
        ),
      ),
  ], 'No hay misiones para hoy.\nCrea la primera con el botón de abajo.');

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

  Widget _tienda() => _lista([
    for (final premio in p.premios)
      Card(
        child: ListTile(
          title: Text(premio.nombre),
          subtitle: Text('${premio.precio} monedas'),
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

class _Estado extends StatelessWidget {
  const _Estado(this.p);

  final Partida p;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 20,
          children: [
            Text(
              'Nivel ${p.nivel}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            _dato(Icons.monetization_on, Colors.amber, '${p.monedas}'),
            _dato(Icons.local_fire_department, Colors.orange, '${p.racha}'),
          ],
        ),
        const SizedBox(height: 12),
        _barra('Vida', p.vida, Partida.vidaMaxima, Colors.redAccent),
        const SizedBox(height: 8),
        _barra('XP', p.xpEnNivel, p.xpParaSubir, Colors.lightBlueAccent),
      ],
    ),
  );

  Widget _dato(IconData icono, Color color, String texto) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icono, color: color),
      const SizedBox(width: 4),
      Text(texto, style: const TextStyle(fontSize: 18)),
    ],
  );

  Widget _barra(String nombre, int valor, int maximo, Color color) => Row(
    children: [
      SizedBox(width: 44, child: Text(nombre)),
      Expanded(
        child: LinearProgressIndicator(
          value: valor / maximo,
          color: color,
          minHeight: 10,
          borderRadius: BorderRadius.circular(5),
        ),
      ),
      SizedBox(
        width: 76,
        child: Text('$valor/$maximo', textAlign: TextAlign.end),
      ),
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
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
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
