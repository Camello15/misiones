import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// El bloqueo de apps usa la app Atajos, que solo existe en Apple.
bool get hayAtajos => defaultTargetPlatform == TargetPlatform.iOS;

/// Dirección que ejecuta el atajo "Castigo" y le pasa la hora de fin como
/// número `aaaaMMddHHmm`, fácil de comparar dentro de Atajos.
Uri urlBloqueo(DateTime hasta) {
  // Redondea hacia arriba para no soltar el bloqueo antes de tiempo.
  final f = hasta.add(const Duration(minutes: 1));
  String dos(int n) => n.toString().padLeft(2, '0');
  final numero =
      '${f.year}${dos(f.month)}${dos(f.day)}${dos(f.hour)}${dos(f.minute)}';
  return Uri.parse(
    'shortcuts://run-shortcut?name=Castigo&input=text&text=$numero',
  );
}

Future<void> activarBloqueo(DateTime hasta) =>
    launchUrl(urlBloqueo(hasta), webOnlyWindowName: '_self');
