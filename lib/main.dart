import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'demo/datos.dart';
import 'juego/partida.dart';
import 'ui/inicio.dart';
import 'ui/tema.dart';

const _clave = 'partida';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Vista previa con datos inventados: no lee ni guarda la partida real.
  if (Uri.base.queryParameters.containsKey('demo')) {
    final demo = Demo();
    runApp(MisionesApp(partida: demo.partida, demo: demo));
    return;
  }
  final prefs = await SharedPreferences.getInstance();
  final partida = Partida();
  final guardada = prefs.getString(_clave);
  if (guardada != null) {
    partida.cargar(jsonDecode(guardada) as Map<String, dynamic>);
  }
  partida.addListener(
    () => prefs.setString(_clave, jsonEncode(partida.toJson())),
  );
  partida.cerrarDiasPasados();
  runApp(MisionesApp(partida: partida));
}

class MisionesApp extends StatelessWidget {
  const MisionesApp({super.key, required this.partida, this.demo});

  final Partida partida;
  final Demo? demo;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Misiones',
    debugShowCheckedModeBanner: false,
    theme: temaJuego(),
    home: Inicio(partida: partida, demo: demo),
  );
}
