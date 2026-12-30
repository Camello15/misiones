import 'package:material_ui/material_ui.dart';

import '../juego/avatar.dart';

/// Pinta un dibujo de píxeles encuadrado en [marco] (en píxeles del dibujo).
class _PintorPixel extends CustomPainter {
  _PintorPixel(this.pixeles, this.marco, {this.paisaje = false});

  final Pixeles pixeles;
  final Rect marco;
  final bool paisaje;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final lado = (size.width / marco.width) < (size.height / marco.height)
        ? size.width / marco.width
        : size.height / marco.height;
    final origen = Offset(
      (size.width - marco.width * lado) / 2 - marco.left * lado,
      (size.height - marco.height * lado) / 2 - marco.top * lado,
    );
    final pincel = Paint()..isAntiAlias = false;
    void celda(num x, num y, num ancho, num alto, int color) {
      pincel.color = Color(color);
      canvas.drawRect(
        Rect.fromLTWH(
          origen.dx + x * lado,
          origen.dy + y * lado,
          ancho * lado,
          alto * lado,
        ),
        pincel,
      );
    }

    if (paisaje) _paisaje(celda, size, origen, lado);
    for (final MapEntry(key: (x, y), value: color) in pixeles.entries) {
      celda(x, y, 1, 1, color);
    }
  }

  /// Cielo por bandas, colinas, pasto y tierra, hasta los bordes del lienzo.
  void _paisaje(
    void Function(num, num, num, num, int) celda,
    Size size,
    Offset origen,
    double lado,
  ) {
    final izq = (-origen.dx / lado).floor() - 1;
    final der = ((size.width - origen.dx) / lado).ceil() + 1;
    final arriba = (-origen.dy / lado).floor() - 1;
    final abajo = ((size.height - origen.dy) / lado).ceil() + 1;
    const suelo = 27;
    const cielo = [0xFF4C86D6, 0xFF5F9AE2, 0xFF77AFEA, 0xFF94C5F1];
    celda(izq, arriba, der - izq, suelo - arriba, cielo.first);
    for (var i = 1; i < cielo.length; i++) {
      celda(izq, i * 6 - 4, der - izq, suelo - (i * 6 - 4), cielo[i]);
    }
    for (final (x, y) in const [(-9, 2), (21, -1), (36, 5), (-24, 6)]) {
      celda(x, y, 8, 2, 0xFFF4F8FF);
      celda(x + 2, y - 1, 4, 1, 0xFFF4F8FF);
    }
    for (var x = izq; x < der; x++) {
      final lejos = 21 - (((x + 100) % 26) - 13).abs() ~/ 2;
      celda(x, lejos, 1, suelo - lejos, 0xFF6BAF86);
      final cerca = 26 - (((x + 107) % 18) - 9).abs() ~/ 3;
      celda(x, cerca, 1, suelo - cerca, 0xFF4B9465);
    }
    celda(izq, suelo, der - izq, abajo - suelo, 0xFF7A5235);
    celda(izq, suelo, der - izq, 1, 0xFF5CC255);
    for (var x = izq; x < der; x++) {
      if ((x * 7 + 100) % 5 < 2) celda(x, suelo + 1, 1, 1, 0xFF3F9A41);
      if ((x * 11 + 100) % 9 < 2) celda(x, suelo + 3, 1, 1, 0xFF5E3D27);
    }
  }

  @override
  bool shouldRepaint(_PintorPixel otro) => true;
}

/// El personaje completo dentro de su paisaje.
class EscenaAvatar extends StatelessWidget {
  const EscenaAvatar(this.aspecto, {super.key, this.probando, this.alto = 240});

  final Aspecto aspecto;
  final Cosmetico? probando;
  final double alto;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: probando == null
        ? 'Tu personaje'
        : 'Tu personaje probándose ${probando!.nombre}',
    child: ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: CustomPaint(
        size: Size(double.infinity, alto),
        painter: _PintorPixel(
          dibujarAvatar(aspecto, probando: probando),
          const Rect.fromLTWH(-4, -6, 34, 37),
          paisaje: true,
        ),
      ),
    ),
  );
}

/// Retrato de la cabeza, para la cabecera.
class RetratoAvatar extends StatelessWidget {
  const RetratoAvatar(this.aspecto, {super.key, this.lado = 72});

  final Aspecto aspecto;
  final double lado;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(6),
    child: ColoredBox(
      color: const Color(0xFF5F9AE2),
      child: CustomPaint(
        size: Size.square(lado),
        painter: _PintorPixel(
          dibujarAvatar(aspecto),
          const Rect.fromLTWH(0, -2, 20, 20),
        ),
      ),
    ),
  );
}

/// Un cosmético suelto, encuadrado a su tamaño.
class DibujoCosmetico extends StatelessWidget {
  const DibujoCosmetico(this.cosmetico, {super.key});

  final Cosmetico cosmetico;

  @override
  Widget build(BuildContext context) {
    final capa = cosmetico.capa;
    final ancho = capa.filas.fold(0, (m, f) => f.length > m ? f.length : m);
    // Un mínimo de 12 evita que las piezas pequeñas se vean gigantes.
    final marco = Rect.fromCenter(
      center: Offset(capa.x + ancho / 2, capa.y + capa.filas.length / 2),
      width: (ancho + 2).clamp(12, 40).toDouble(),
      height: (capa.filas.length + 2).clamp(12, 40).toDouble(),
    );
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.infinite,
        painter: _PintorPixel(dibujarCosmetico(cosmetico), marco),
      ),
    );
  }
}
