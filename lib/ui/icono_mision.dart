import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

/// Icono redondo de una misión: su foto, su emoji o una bandera si no tiene.
class IconoMision extends StatelessWidget {
  const IconoMision({super.key, this.emoji, this.foto, this.tamano = 44});

  final String? emoji;
  final Uint8List? foto;
  final double tamano;

  @override
  Widget build(BuildContext context) => Container(
    width: tamano,
    height: tamano,
    alignment: Alignment.center,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
    ),
    child: foto != null
        ? Image.memory(
            foto!,
            width: tamano,
            height: tamano,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
          )
        : emoji != null
        ? Text(emoji!, style: TextStyle(fontSize: tamano * 0.5))
        : Icon(Icons.flag, size: tamano * 0.5),
  );
}
