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

/// Lunes de la semana de [f]. Las semanas van de lunes a domingo.
DateTime lunesDe(DateTime f) =>
    DateTime(f.year, f.month, f.day - (f.weekday - 1));

enum Categoria {
  gym('Gym', '💪'),
  comida('Comida', '🍎'),
  casa('Casa', '🏠'),
  general('General', '⚡');

  const Categoria(this.nombre, this.emoji);

  final String nombre;
  final String emoji;
}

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
    this.categoria = Categoria.general,
    this.obligatoria = false,
    this.vecesSemana,
    this.retiradaDesde,
    Set<String>? fechas,
  }) : fechas = fechas ?? {};

  factory Mision.fromJson(Map<String, dynamic> j) => Mision(
    id: j['id'] as String,
    titulo: j['titulo'] as String,
    dificultad: Dificultad.values.byName(j['dificultad'] as String),
    dias: (j['dias'] as List).cast<int>().toSet(),
    creada: j['creada'] as String,
    hora: j['hora'] as String?,
    icono: j['icono'] as String?,
    // Antes de existir estos campos, toda misión fallada bajaba vida.
    categoria: Categoria.values.byName(j['categoria'] as String? ?? 'general'),
    obligatoria: j['obligatoria'] as bool? ?? true,
    vecesSemana: j['vecesSemana'] as int?,
    fechas: (j['fechas'] as List?)?.cast<String>().toSet(),
    foto: j['foto'] == null ? null : base64Decode(j['foto'] as String),
    retiradaDesde: j['retiradaDesde'] as String?,
  );

  final String id;
  String titulo;
  final Dificultad dificultad;

  Categoria categoria;

  /// Si se falla, baja la vida y trae castigo. Las demás solo no dan premio.
  final bool obligatoria;

  /// Si no es null, se cumple este número de veces por semana, el día que sea.
  final int? vecesSemana;

  /// Días en que se cumplió.
  final Set<String> fechas;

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

  bool activaEl(DateTime dia) {
    final clave = claveDia(dia);
    final retirada = retiradaDesde;
    return clave.compareTo(creada) >= 0 &&
        (retirada == null || clave.compareTo(retirada) < 0);
  }

  bool hechaEl(DateTime dia) => fechas.contains(claveDia(dia));

  /// Las semanales aparecen cada día hasta completar las veces pedidas.
  bool tocaEl(DateTime dia) {
    if (!activaEl(dia)) return false;
    final veces = vecesSemana;
    if (veces == null) return dias.contains(dia.weekday);
    return hechaEl(dia) || vecesEnSemana(dia, antes: true) < veces;
  }

  /// Veces cumplida en la semana de [dia]; con [antes], sin contar ese día ni
  /// los siguientes.
  int vecesEnSemana(DateTime dia, {bool antes = false}) {
    final lunes = lunesDe(dia);
    final desde = claveDia(lunes);
    final hasta = claveDia(
      antes ? dia : DateTime(lunes.year, lunes.month, lunes.day + 7),
    );
    return fechas
        .where((f) => f.compareTo(desde) >= 0 && f.compareTo(hasta) < 0)
        .length;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'titulo': titulo,
    'dificultad': dificultad.name,
    'dias': dias.toList(),
    'creada': creada,
    'hora': hora,
    'icono': icono,
    'categoria': categoria.name,
    'obligatoria': obligatoria,
    'vecesSemana': vecesSemana,
    'fechas': fechas.toList(),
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

/// Hábito que se quiere dejar. Caer cuesta monedas y tiempo de redes.
class MalHabito {
  MalHabito({
    required this.id,
    required this.nombre,
    required this.monedas,
    required this.desde,
  });

  factory MalHabito.fromJson(Map<String, dynamic> j) => MalHabito(
    id: j['id'] as String,
    nombre: j['nombre'] as String,
    monedas: j['monedas'] as int,
    desde: j['desde'] as String,
  );

  final String id;
  final String nombre;
  final int monedas;

  /// Día en que se creó o en que se cayó por última vez.
  String desde;

  Map<String, dynamic> toJson() => {
    'id': id,
    'nombre': nombre,
    'monedas': monedas,
    'desde': desde,
  };
}
