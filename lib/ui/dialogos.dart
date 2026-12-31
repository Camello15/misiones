import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../juego/modelos.dart';
import '../juego/partida.dart';

const diasCortos = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

/// Cuándo toca una misión, en pocas palabras.
String resumenFrecuencia(Mision m) {
  if (m.vecesSemana case final veces?) {
    return veces == 1 ? '1 vez por semana' : '$veces veces por semana';
  }
  if (m.dias.length == 7) return 'Todos los días';
  return (m.dias.toList()..sort()).map((d) => diasCortos[d - 1]).join(', ');
}

Future<void> mostrarNuevoPremio(BuildContext context, Partida partida) =>
    showDialog(
      context: context,
      builder: (_) => _NombreYMonedas(
        titulo: 'Nuevo premio',
        nombre: 'Gusto',
        monedas: 'Precio en monedas',
        alCrear: partida.crearPremio,
      ),
    );

Future<void> mostrarNuevoMalHabito(BuildContext context, Partida partida) =>
    showDialog(
      context: context,
      builder: (_) => _NombreYMonedas(
        titulo: 'Nuevo mal hábito',
        nombre: '¿Qué quieres dejar?',
        monedas: 'Monedas que pierdes si caes',
        inicial: 20,
        alCrear: partida.crearMalHabito,
      ),
    );

Future<void> mostrarCopia(BuildContext context, Partida partida) =>
    showDialog(context: context, builder: (_) => _Copia(partida));

/// Copiar la partida como texto, o pegar una copia o un plan.
class _Copia extends StatefulWidget {
  const _Copia(this.partida);

  final Partida partida;

  @override
  State<_Copia> createState() => _CopiaState();
}

class _CopiaState extends State<_Copia> {
  final _texto = TextEditingController();
  String? _error;
  String? _info;

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  Future<void> _copiar() async {
    await Clipboard.setData(
      ClipboardData(text: jsonEncode(widget.partida.toJson())),
    );
    if (mounted) setState(() => _info = 'Copiada. Pégala en tus Notas.');
  }

  void _cargar() {
    try {
      final j = jsonDecode(_texto.text) as Map<String, dynamic>;
      if (j['tipo'] == 'plan') {
        widget.partida.aplicarPlan(j);
      } else {
        widget.partida
          ..cargar(j)
          ..cerrarDiasPasados();
      }
      Navigator.pop(context);
    } catch (_) {
      // Texto pegado por el usuario: puede fallar de muchas formas.
      setState(() => _error = 'Ese texto no es una copia ni un plan válido.');
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Copia y plan'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OutlinedButton.icon(
            icon: const Icon(Icons.copy),
            label: const Text('Copiar mi partida'),
            onPressed: _copiar,
          ),
          if (_info != null) Text(_info!),
          const SizedBox(height: 16),
          TextField(
            controller: _texto,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: 'Pega aquí una copia o un plan',
              helperText:
                  'Una copia reemplaza tu partida. '
                  'Un plan solo cambia misiones y premios.',
              helperMaxLines: 3,
              errorText: _error,
            ),
            onChanged: (_) => setState(() => _error = null),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cerrar'),
      ),
      FilledButton(
        onPressed: _texto.text.trim().isEmpty ? null : _cargar,
        child: const Text('Cargar'),
      ),
    ],
  );
}

/// Formulario de un nombre y una cantidad de monedas.
class _NombreYMonedas extends StatefulWidget {
  const _NombreYMonedas({
    required this.titulo,
    required this.nombre,
    required this.monedas,
    required this.alCrear,
    this.inicial,
  });

  final String titulo;
  final String nombre;
  final String monedas;
  final int? inicial;
  final void Function(String nombre, int monedas) alCrear;

  @override
  State<_NombreYMonedas> createState() => _NombreYMonedasState();
}

class _NombreYMonedasState extends State<_NombreYMonedas> {
  final _nombre = TextEditingController();
  late final _precio = TextEditingController(text: widget.inicial?.toString());

  @override
  void dispose() {
    _nombre.dispose();
    _precio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final precio = int.tryParse(_precio.text) ?? 0;
    return AlertDialog(
      title: Text(widget.titulo),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nombre,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: widget.nombre),
            onChanged: (_) => setState(() {}),
          ),
          TextField(
            controller: _precio,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: widget.monedas),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _nombre.text.trim().isEmpty || precio <= 0
              ? null
              : () {
                  widget.alCrear(_nombre.text.trim(), precio);
                  Navigator.pop(context);
                },
          child: const Text('Crear'),
        ),
      ],
    );
  }
}
