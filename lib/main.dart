import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'juego/partida.dart';
import 'ui/inicio.dart';

const _clave = 'partida';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
  const MisionesApp({super.key, required this.partida});

  final Partida partida;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Misiones',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFFFB300),
        brightness: Brightness.dark,
      ),
    ),
    home: Inicio(partida: partida),
  );
}
