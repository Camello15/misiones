import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../juego/partida.dart';

const diasCortos = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

String resumenDias(Set<int> dias) => dias.length == 7
    ? 'Todos los días'
    : (dias.toList()..sort()).map((d) => diasCortos[d - 1]).join(', ');

Future<void> mostrarNuevoPremio(BuildContext context, Partida partida) =>
    showDialog(context: context, builder: (_) => _NuevoPremio(partida));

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

class _NuevoPremio extends StatefulWidget {
  const _NuevoPremio(this.partida);

  final Partida partida;

  @override
  State<_NuevoPremio> createState() => _NuevoPremioState();
}

class _NuevoPremioState extends State<_NuevoPremio> {
  final _nombre = TextEditingController();
  final _precio = TextEditingController();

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
      title: const Text('Nuevo premio'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nombre,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Gusto'),
            onChanged: (_) => setState(() {}),
          ),
          TextField(
            controller: _precio,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Precio en monedas'),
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
                  widget.partida.crearPremio(_nombre.text.trim(), precio);
                  Navigator.pop(context);
                },
          child: const Text('Crear'),
        ),
      ],
    );
  }
}
