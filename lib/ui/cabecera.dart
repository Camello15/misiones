import 'package:material_ui/material_ui.dart';

import '../juego/partida.dart';
import 'avatar_pixel.dart';
import 'panel_hoy.dart';
import 'tema.dart';

/// Perfil del jugador: avatar, nivel, vida, XP y resumen de hoy.
class Cabecera extends StatelessWidget {
  const Cabecera(
    this.p, {
    super.key,
    required this.xpHoy,
    required this.hechas,
    required this.total,
  });

  final Partida p;
  final int xpHoy;
  final int hechas;
  final int total;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            RetratoAvatar(p.aspecto, lado: 76),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Aventurero',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Insignia('Nivel ${p.nivel}', Tono.xp),
                    ],
                  ),
                  const SizedBox(height: 4),
                  _Barra('HP', p.vida, Partida.vidaMaxima, Tono.vida),
                  const SizedBox(height: 4),
                  _Barra('XP', p.xpEnNivel, p.xpParaSubir, Tono.acento),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            Insignia('${p.monedas}', Tono.oro, icono: Icons.monetization_on),
            Insignia(
              p.racha == 1 ? '1 día' : '${p.racha} días',
              Tono.racha,
              icono: Icons.local_fire_department,
            ),
            Insignia('Hoy: +$xpHoy XP', Tono.xp),
            Insignia('$hechas/$total misiones', Tono.meta, icono: Icons.flag),
          ],
        ),
      ],
    ),
  );
}

class _Barra extends StatelessWidget {
  const _Barra(this.nombre, this.valor, this.maximo, this.color);

  final String nombre;
  final int valor;
  final int maximo;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: MediaQuery.textScalerOf(context).scale(24),
        child: Text(
          nombre,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
      Expanded(
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: valor / maximo),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 400),
          curve: Curves.easeOut,
          builder: (_, v, _) => LinearProgressIndicator(
            value: v,
            color: color,
            backgroundColor: Tono.borde,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
      const SizedBox(width: 8),
      Text(
        '$valor/$maximo',
        style: const TextStyle(fontSize: 12, color: Tono.tenue),
      ),
    ],
  );
}
