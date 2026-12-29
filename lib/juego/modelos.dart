import 'dart:convert';
import 'dart:typed_data';

/// Dificultad de una misión: define cuánto se gana al cumplirla y cuánta vida
/// se pierde al fallarla. Cambia aquí los números para ajustar el equilibrio.
enum Dificultad {
  facil('Fácil', xp: 10, monedas: 5, dano: 5),
  media('Media', xp: 25, monedas: 12, dano: 10),
  dificil('Difícil', xp: 50, monedas: 25, dano: 20);

  const Dificultad(
    this.nombre, {
    required this.xp,
    required this.monedas,
    required this.dano,
  });

  final String nombre;
  final int xp;
  final int monedas;
  final int dano;
}

/// Día de calendario en formato `aaaa-mm-dd` (se puede comparar como texto).
String claveDia(DateTime f) =>
    '${f.year.toString().padLeft(4, '0')}-'
    '${f.month.toString().padLeft(2, '0')}-'
    '${f.day.toString().padLeft(2, '0')}';

DateTime diaSiguiente(DateTime f) => DateTime(f.year, f.month, f.day + 1);

class Mision {
  Mision({
    required this.id,
    required this.titulo,
    required this.dificultad,
    required this.dias,
    required this.creada,
    this.hora,
    this.icono,
    this.foto,
    this.retiradaDesde,
  });

  factory Mision.fromJson(Map<String, dynamic> j) => Mision(
    id: j['id'] as String,
    titulo: j['titulo'] as String,
    dificultad: Dificultad.values.byName(j['dificultad'] as String),
    dias: (j['dias'] as List).cast<int>().toSet(),
    creada: j['creada'] as String,
    hora: j['hora'] as String?,
    icono: j['icono'] as String?,
    foto: j['foto'] == null ? null : base64Decode(j['foto'] as String),
    retiradaDesde: j['retiradaDesde'] as String?,
  );

  final String id;
  String titulo;
  final Dificultad dificultad;

  /// Días de la semana en que toca: 1 = lunes … 7 = domingo.
  final Set<int> dias;
  final String creada;

  /// Hora sugerida `HH:mm` (null = en cualquier momento del día).
  String? hora;

  /// Emoji de la misión. Si hay [foto], se muestra la foto.
  String? icono;

  /// Miniatura elegida de la galería.
  Uint8List? foto;

  /// Primer día en que ya no cuenta (null = sigue activa).
  String? retiradaDesde;

  bool tocaEl(DateTime dia) {
    final clave = claveDia(dia);
    final retirada = retiradaDesde;
    return dias.contains(dia.weekday) &&
        clave.compareTo(creada) >= 0 &&
        (retirada == null || clave.compareTo(retirada) < 0);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'titulo': titulo,
    'dificultad': dificultad.name,
    'dias': dias.toList(),
    'creada': creada,
    'hora': hora,
    'icono': icono,
    'foto': foto == null ? null : base64Encode(foto!),
    'retiradaDesde': retiradaDesde,
  };
}

class Premio {
  Premio({required this.id, required this.nombre, required this.precio});

  factory Premio.fromJson(Map<String, dynamic> j) => Premio(
    id: j['id'] as String,
    nombre: j['nombre'] as String,
    precio: j['precio'] as int,
  );

  final String id;
  final String nombre;
  final int precio;

  Map<String, dynamic> toJson() => {
    'id': id,
    'nombre': nombre,
    'precio': precio,
  };
}

/// Línea del diario: algo que pasó en la partida.
class Evento {
  Evento(this.fecha, this.texto);

  factory Evento.fromJson(Map<String, dynamic> j) =>
      Evento(DateTime.parse(j['fecha'] as String), j['texto'] as String);

  final DateTime fecha;
  final String texto;

  Map<String, dynamic> toJson() => {
    'fecha': fecha.toIso8601String(),
    'texto': texto,
  };
}
