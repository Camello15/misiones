import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../juego/modelos.dart';
import '../juego/partida.dart';
import 'dialogos.dart';
import 'icono_mision.dart';

const _emojis = [
  '🐶', '🐱', '🍖', '🦴', '🧹', '🧽', '🚽', '🍽️', '🗑️', '👕', //
  '🧺', '🛏️', '🪴', '🛒', '🍳', '💧', '🏃', '💪', '🧘', '🚿', //
  '🦷', '😴', '💊', '📚', '💻', '📝', '🎯', '💰', '🎸', '📞', //
];

/// Las fotos se guardan dentro de la partida, así que deben ser pequeñas.
const _maxBytesFoto = 150 * 1024;

/// Abre la pantalla para crear una misión, o para editar [mision].
Future<void> abrirEditorMision(
  BuildContext context,
  Partida partida, [
  Mision? mision,
]) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => EditorMision(partida, mision)),
);

class EditorMision extends StatefulWidget {
  const EditorMision(this.partida, this.mision, {super.key});

  final Partida partida;
  final Mision? mision;

  @override
  State<EditorMision> createState() => _EditorMisionState();
}

class _EditorMisionState extends State<EditorMision> {
  late final _titulo = TextEditingController(text: widget.mision?.titulo);
  final _otroEmoji = TextEditingController();
  late String? _emoji = widget.mision?.icono;
  late Uint8List? _foto = widget.mision?.foto;
  late String? _hora = widget.mision?.hora;
  var _dificultad = Dificultad.media;
  final _dias = {1, 2, 3, 4, 5, 6, 7};

  bool get _esNueva => widget.mision == null;

  @override
  void dispose() {
    _titulo.dispose();
    _otroEmoji.dispose();
    super.dispose();
  }

  void _ponerEmoji(String? emoji) => setState(() {
    _emoji = emoji;
    _foto = null;
  });

  void _aviso(String texto) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(texto)));

  Future<void> _elegirFoto() async {
    try {
      final archivo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 160,
        maxHeight: 160,
        imageQuality: 75,
      );
      if (archivo == null) return;
      final bytes = await archivo.readAsBytes();
      if (!mounted) return;
      if (bytes.length > _maxBytesFoto) {
        _aviso('Esa imagen pesa demasiado. Prueba con otra foto.');
        return;
      }
      setState(() {
        _foto = bytes;
        _emoji = null;
      });
    } catch (_) {
      // Formato raro o permiso denegado: la misión se puede crear igual.
      if (mounted) _aviso('No se pudo abrir esa foto.');
    }
  }

  Future<void> _elegirHora() async {
    final partes = _hora?.split(':').map(int.parse).toList();
    final h = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: partes?.first ?? 7,
        minute: partes?.last ?? 0,
      ),
    );
    if (h == null || !mounted) return;
    String dos(int n) => n.toString().padLeft(2, '0');
    setState(() => _hora = '${dos(h.hour)}:${dos(h.minute)}');
  }

  void _guardar() {
    final titulo = _titulo.text.trim();
    final mision = widget.mision;
    if (mision == null) {
      widget.partida.crearMision(
        titulo,
        _dificultad,
        _dias,
        hora: _hora,
        icono: _emoji,
        foto: _foto,
      );
    } else {
      widget.partida.editarMision(
        mision,
        titulo: titulo,
        hora: _hora,
        icono: _emoji,
        foto: _foto,
      );
    }
    Navigator.pop(context);
  }

  Widget _seccion(String nombre) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 8),
    child: Text(nombre, style: Theme.of(context).textTheme.titleMedium),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_esNueva ? 'Nueva misión' : 'Editar misión')),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: _titulo.text.trim().isEmpty || _dias.isEmpty
              ? null
              : _guardar,
          child: Text(_esNueva ? 'Crear' : 'Guardar'),
        ),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          children: [
            IconoMision(emoji: _emoji, foto: _foto, tamano: 72),
            const SizedBox(width: 16),
            Expanded(
              child: TextField(
                controller: _titulo,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: '¿Qué vas a hacer?',
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        _seccion('Icono'),
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: [
            for (final e in _emojis)
              IconButton(
                isSelected: _emoji == e,
                style: IconButton.styleFrom(
                  backgroundColor: _emoji == e
                      ? Theme.of(context).colorScheme.primaryContainer
                      : null,
                ),
                icon: Text(e, style: const TextStyle(fontSize: 24)),
                onPressed: () => _ponerEmoji(e),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _otroEmoji,
                decoration: const InputDecoration(labelText: 'Otro emoji'),
                onChanged: (t) {
                  if (t.trim().isNotEmpty) {
                    _ponerEmoji(t.trim().characters.first);
                  }
                },
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.photo_library),
              label: const Text('Mis fotos'),
              onPressed: _elegirFoto,
            ),
          ],
        ),
        _seccion('Hora'),
        Wrap(
          spacing: 8,
          children: [
            ActionChip(
              avatar: const Icon(Icons.schedule),
              label: Text(_hora ?? 'Sin hora fija'),
              onPressed: _elegirHora,
            ),
            if (_hora != null)
              ActionChip(
                label: const Text('Quitar hora'),
                onPressed: () => setState(() => _hora = null),
              ),
          ],
        ),
        if (_esNueva) ...[
          _seccion('Dificultad'),
          Wrap(
            spacing: 6,
            children: [
              for (final d in Dificultad.values)
                ChoiceChip(
                  label: Text(d.nombre),
                  selected: _dificultad == d,
                  onSelected: (_) => setState(() => _dificultad = d),
                ),
            ],
          ),
          _seccion('Días'),
          Wrap(
            spacing: 6,
            children: [
              for (var d = 1; d <= 7; d++)
                FilterChip(
                  label: Text(diasCortos[d - 1]),
                  selected: _dias.contains(d),
                  onSelected: (si) =>
                      setState(() => si ? _dias.add(d) : _dias.remove(d)),
                ),
            ],
          ),
        ] else
          const Padding(
            padding: EdgeInsets.only(top: 24),
            child: Text(
              'La dificultad y los días no se cambian, para no esquivar '
              'castigos. Si necesitas otros, retira la misión y crea una nueva.',
            ),
          ),
      ],
    ),
  );
}
