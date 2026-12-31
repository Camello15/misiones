import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../atajos.dart';
import '../juego/modelos.dart';
import '../juego/partida.dart';
import 'cabecera.dart';
import 'cosmeticos.dart';
import 'dialogos.dart';
import 'editor_mision.dart';
import 'icono_mision.dart';
import 'panel_hoy.dart';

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
            _cabecera(),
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
        // Hoy lleva el botón junto al título, sin tapar tarjetas.
        1 => FloatingActionButton.extended(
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

  Widget _cabecera() {
    final hoy = p.misionesDeHoy;
    final hechas = hoy.where(p.estaHecha);
    return Cabecera(
      p,
      xpHoy: hechas.fold(0, (s, m) => s + m.dificultad.xp),
      hechas: hechas.length,
      total: hoy.length,
    );
  }

  Widget _hoy() => PanelHoy(
    p,
    alCrear: () => abrirEditorMision(context, p),
    alAlternar: (m) {
      if (!p.estaHecha(m)) {
        p.completar(m);
        _aviso(
          '¡Cumplida! +${m.dificultad.xp} XP y +${m.dificultad.monedas} monedas',
        );
      } else if (p.desmarcar(m)) {
        _aviso('Misión pendiente otra vez');
      } else {
        _aviso('Ya gastaste esas monedas: no se puede deshacer.');
      }
    },
  );

  Widget _plan() => _lista([
    for (final m in p.misionesActivas)
      Card(
        child: ListTile(
          leading: IconoMision(emoji: m.icono, foto: m.foto),
          onTap: () => abrirEditorMision(context, p, m),
          title: Text(m.titulo),
          subtitle: Text(
            '${m.hora == null ? '' : '${m.hora} · '}'
            '${m.categoria.nombre} · ${resumenFrecuencia(m)}'
            '${m.obligatoria ? ' · baja vida' : ''}',
          ),
          trailing: IconButton(
            tooltip: 'Retirar misión',
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              p.retirarMision(m);
              if (m.retiradaDesde != null) {
                _aviso(
                  m.vecesSemana == null
                      ? 'Retirada desde mañana; hoy todavía cuenta.'
                      : 'Retirada desde el lunes; esta semana aún cuenta.',
                );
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
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.castigoEnCurso
                      ? '🔒 Sin redes: ${r.inHours}:${dos(r.inMinutes % 60)}:${dos(r.inSeconds % 60)}'
                      : '🔒 Castigo: ${p.minutosPendientes} min',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  p.castigoEnCurso && p.minutosPendientes > 0
                      ? 'Luego, ${p.minutosPendientes} min más'
                      : 'Sin TikTok, YouTube ni\nFacebook. Tienda cerrada.',
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
            if (!p.castigoEnCurso)
              FilledButton(
                onPressed: p.empezarCastigo,
                child: const Text('Empezar'),
              )
            else if (hayAtajos)
              FilledButton(
                onPressed: () => activarBloqueo(p.castigoHasta!),
                child: const Text('Bloquear'),
              ),
          ],
        ),
      ),
    );
  }
}
