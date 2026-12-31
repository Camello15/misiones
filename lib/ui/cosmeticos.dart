import 'package:material_ui/material_ui.dart';

import '../juego/avatar.dart';
import '../juego/partida.dart';
import 'avatar_pixel.dart';
import 'tema.dart';

/// Cuadrícula de cosméticos con filtro por tipo. Sirve para el armario y para
/// la tienda: solo cambian los artículos, el pie y lo que pasa al tocarlos.
class _Cuadricula extends StatelessWidget {
  const _Cuadricula({
    required this.articulos,
    required this.pie,
    required this.alTocar,
    this.marcado,
  });

  final List<Cosmetico> articulos;
  final Widget Function(Cosmetico) pie;
  final void Function(Cosmetico) alTocar;
  final bool Function(Cosmetico)? marcado;

  @override
  Widget build(BuildContext context) => GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 130,
      // Crece con el tamaño de letra del celular para que no se corte.
      mainAxisExtent: 84 + MediaQuery.textScalerOf(context).scale(64),
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
    ),
    itemCount: articulos.length,
    itemBuilder: (context, i) {
      final c = articulos[i];
      final si = marcado?.call(c) ?? false;
      return Semantics(
        button: true,
        selected: si,
        child: Card(
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: si ? Tono.oro : Tono.borde,
              width: si ? 2 : 1,
            ),
          ),
          child: InkWell(
            onTap: () => alTocar(c),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  Expanded(child: DibujoCosmetico(c)),
                  const SizedBox(height: 6),
                  Text(
                    c.nombre,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, height: 1.2),
                  ),
                  const SizedBox(height: 2),
                  pie(c),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class Precio extends StatelessWidget {
  const Precio(this.monedas, {super.key, this.alcanza = true});

  final int monedas;
  final bool alcanza;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        alcanza ? Icons.monetization_on : Icons.lock_outline,
        size: 16,
        color: alcanza ? Tono.oro : Tono.tenue,
      ),
      const SizedBox(width: 4),
      Text(
        '$monedas',
        semanticsLabel: '$monedas monedas${alcanza ? '' : ', no te alcanza'}',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: alcanza ? Tono.oro : Tono.tenue,
        ),
      ),
    ],
  );
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 8),
    child: Text(texto, style: Theme.of(context).textTheme.titleLarge),
  );
}

/// Pestaña Avatar: el personaje, su cuerpo (gratis) y la ropa comprada.
class PestanaAvatar extends StatelessWidget {
  const PestanaAvatar(this.p, {super.key, required this.irATienda});

  final Partida p;
  final VoidCallback irATienda;

  @override
  Widget build(BuildContext context) {
    final a = p.aspecto;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        EscenaAvatar(a),
        const _Titulo('Tu armario'),
        _Cuadricula(
          articulos: catalogo.where(p.tiene).toList(),
          marcado: (c) => a.puesto[c.ranura] == c.id,
          alTocar: p.alternarCosmetico,
          pie: (c) {
            final si = a.puesto[c.ranura] == c.id;
            return Text(
              si ? 'Puesto' : 'Ponerse',
              style: TextStyle(
                fontSize: 13,
                color: si ? Tono.oro : Tono.tenue,
                fontWeight: FontWeight.bold,
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: irATienda,
          icon: const Icon(Icons.storefront),
          label: const Text('Conseguir más ropa'),
        ),
        const _Titulo('Peinado'),
        Wrap(
          spacing: 8,
          children: [
            for (final (i, peinado) in peinados.indexed)
              ChoiceChip(
                label: Text(peinado.$1),
                selected: a.pelo == i,
                onSelected: (_) => p.cambiarCuerpo((a) => a.pelo = i),
              ),
          ],
        ),
        const _Titulo('Color de pelo'),
        _Colores(
          'Pelo',
          [for (final c in coloresPelo) c.$1],
          a.colorPelo,
          (i) => p.cambiarCuerpo((a) => a.colorPelo = i),
        ),
        const _Titulo('Piel'),
        _Colores(
          'Piel',
          [for (final c in tonosPiel) c.$1],
          a.piel,
          (i) => p.cambiarCuerpo((a) => a.piel = i),
        ),
        const _Titulo('Ojos'),
        _Colores(
          'Ojos',
          coloresOjos,
          a.ojos,
          (i) => p.cambiarCuerpo((a) => a.ojos = i),
        ),
      ],
    );
  }
}

class _Colores extends StatelessWidget {
  const _Colores(this.nombre, this.colores, this.elegido, this.alElegir);

  final String nombre;
  final List<int> colores;
  final int elegido;
  final void Function(int) alElegir;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final (i, color) in colores.indexed)
        Semantics(
          button: true,
          selected: i == elegido,
          label: '$nombre, color ${i + 1}',
          child: InkWell(
            onTap: () => alElegir(i),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Color(color),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: i == elegido ? Tono.oro : Tono.borde,
                  width: i == elegido ? 4 : 2,
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

/// Sección de cosméticos de la tienda.
class TiendaCosmeticos extends StatefulWidget {
  const TiendaCosmeticos(this.p, {super.key});

  final Partida p;

  @override
  State<TiendaCosmeticos> createState() => _TiendaCosmeticosState();
}

class _TiendaCosmeticosState extends State<TiendaCosmeticos> {
  Ranura? _filtro;

  Partida get p => widget.p;

  Future<void> _probar(Cosmetico c) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (hoja) {
      final falta = c.precio - p.monedas;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EscenaAvatar(p.aspecto, probando: c, alto: 220),
              const SizedBox(height: 12),
              Text(c.nombre, style: Theme.of(hoja).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                p.tiendaCerrada
                    ? 'La tienda está cerrada hasta que cumplas el castigo.'
                    : falta > 0
                    ? 'Te faltan $falta monedas. ¡Cumple misiones!'
                    : 'Te quedarían ${-falta} monedas.',
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: p.tiendaCerrada || falta > 0
                    ? null
                    : () {
                        final comprado = p.comprarCosmetico(c);
                        Navigator.pop(hoja);
                        if (comprado) {
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text('${c.nombre}: comprado y puesto'),
                              ),
                            );
                        }
                      },
                child: Text('Comprar por ${c.precio} monedas'),
              ),
            ],
          ),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final enVenta =
        catalogo
            .where(
              (c) => !p.tiene(c) && (_filtro == null || c.ranura == _filtro),
            )
            .toList()
          ..sort((a, b) => a.precio.compareTo(b.precio));
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 8,
            children: [
              for (final r in [null, ...Ranura.values])
                ChoiceChip(
                  label: Text(r?.nombre ?? 'Todo'),
                  selected: _filtro == r,
                  onSelected: (_) => setState(() => _filtro = r),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (enVenta.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Text(
              '¡Ya tienes todo lo de esta sección!',
              textAlign: TextAlign.center,
            ),
          )
        else
          _Cuadricula(
            articulos: enVenta,
            alTocar: _probar,
            pie: (c) => Precio(c.precio, alcanza: p.monedas >= c.precio),
          ),
      ],
    );
  }
}
