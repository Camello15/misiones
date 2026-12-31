import 'dart:math';

import 'package:flutter/foundation.dart';

import 'avatar.dart';
import 'modelos.dart';

/// Reglas y estado del juego. No sabe nada de pantallas ni de guardado.
class Partida extends ChangeNotifier {
  Partida({DateTime Function()? reloj}) : _reloj = reloj ?? DateTime.now {
    _diaActual = claveDia(_reloj());
    premios.addAll([
      Premio(id: 'postre', nombre: 'Un postre', precio: 100),
      Premio(id: 'cerveza', nombre: 'Una cerveza', precio: 150),
    ]);
  }

  static const vidaMaxima = 100;
  static const curacionDiaPerfecto = 10;
  static const monedasDiaPerfecto = 10;
  static const minutosCastigo = 120;
  static const minutosMalHabito = 60;
  static const maxMinutosCastigo = 240;

  /// Si no se abre la app en mucho tiempo, solo se cobran los últimos días.
  static const maxDiasACobrar = 7;
  static const _maxEventos = 200;

  final DateTime Function() _reloj;
  final List<Mision> misiones = [];
  final List<Premio> premios = [];
  final List<Evento> diario = [];
  final List<MalHabito> malosHabitos = [];
  final Set<String> _cosmeticos = {...cosmeticosIniciales};
  Aspecto aspecto = Aspecto();

  late String _diaActual;
  int xpTotal = 0;
  int monedas = 0;
  int vida = vidaMaxima;
  int racha = 0;

  /// Castigo ganado que todavía no se ha empezado a cumplir.
  int minutosPendientes = 0;

  /// Hasta cuándo dura el castigo en curso.
  DateTime? castigoHasta;

  // --- Nivel: pasar del nivel n al n+1 cuesta 100·n de experiencia. ---

  int get nivel => _nivelYXp().$1;
  int get xpEnNivel => _nivelYXp().$2;
  int get xpParaSubir => nivel * 100;

  (int, int) _nivelYXp() {
    var n = 1;
    var resto = xpTotal;
    while (resto >= n * 100) {
      resto -= n * 100;
      n++;
    }
    return (n, resto);
  }

  // --- Misiones ---

  List<Mision> get misionesDeHoy {
    final hoy = _reloj();
    return _porHora(misiones.where((m) => m.tocaEl(hoy)));
  }

  List<Mision> get misionesActivas =>
      _porHora(misiones.where((m) => m.retiradaDesde == null));

  /// Primero las que tienen hora, en orden; al final las libres.
  static List<Mision> _porHora(Iterable<Mision> lista) =>
      lista.toList()
        ..sort((a, b) => (a.hora ?? '99:99').compareTo(b.hora ?? '99:99'));

  bool estaHecha(Mision m) => m.fechas.contains(_diaActual);

  int vecesEstaSemana(Mision m) => m.vecesEnSemana(DateTime.parse(_diaActual));

  /// Veces seguidas que se cumplió: días que tocaba, o semanas completas si es
  /// semanal. Lo que aún está a tiempo hoy no rompe la racha.
  int rachaDe(Mision m) {
    final hoy = DateTime.parse(_diaActual);
    var racha = 0;
    if (m.vecesSemana case final veces?) {
      var lunes = lunesDe(hoy);
      if (m.vecesEnSemana(lunes) >= veces) racha++;
      while (true) {
        lunes = DateTime(lunes.year, lunes.month, lunes.day - 7);
        if (m.vecesEnSemana(lunes) < veces) return racha;
        racha++;
      }
    }
    for (var dia = hoy; m.activaEl(dia);) {
      if (m.hechaEl(dia)) {
        racha++;
      } else if (m.tocaEl(dia) && dia != hoy) {
        break;
      }
      dia = DateTime(dia.year, dia.month, dia.day - 1);
    }
    return racha;
  }

  void crearMision(
    String titulo,
    Dificultad dificultad,
    Set<int> dias, {
    String? hora,
    String? icono,
    Uint8List? foto,
    Categoria categoria = Categoria.general,
    bool obligatoria = false,
    int? vecesSemana,
  }) {
    cerrarDiasPasados();
    misiones.add(
      Mision(
        id: _nuevoId(),
        titulo: titulo,
        dificultad: dificultad,
        dias: dias,
        creada: claveDia(_reloj()),
        hora: hora,
        icono: icono,
        foto: foto,
        categoria: categoria,
        obligatoria: obligatoria,
        vecesSemana: vecesSemana,
      ),
    );
    notifyListeners();
  }

  /// Cambia lo que no afecta a recompensas ni castigos.
  void editarMision(
    Mision m, {
    required String titulo,
    required Categoria categoria,
    String? hora,
    String? icono,
    Uint8List? foto,
  }) {
    m
      ..titulo = titulo
      ..categoria = categoria
      ..hora = hora
      ..icono = icono
      ..foto = foto;
    notifyListeners();
  }

  void completar(Mision m) {
    cerrarDiasPasados();
    if (!m.tocaEl(_reloj()) || !m.fechas.add(_diaActual)) return;
    final antes = nivel;
    xpTotal += m.dificultad.xp;
    monedas += m.dificultad.monedas;
    _anotar(
      'Cumpliste "${m.titulo}": +${m.dificultad.xp} XP, '
      '+${m.dificultad.monedas} monedas',
    );
    if (nivel > antes) _anotar('¡Subiste al nivel $nivel!');
    notifyListeners();
  }

  /// Deshace una misión marcada por error. Devuelve false si no se puede
  /// porque las monedas ganadas ya se gastaron.
  bool desmarcar(Mision m) {
    cerrarDiasPasados();
    if (!estaHecha(m)) return true;
    if (monedas < m.dificultad.monedas) return false;
    m.fechas.remove(_diaActual);
    xpTotal -= m.dificultad.xp;
    monedas -= m.dificultad.monedas;
    _anotar('Desmarcaste "${m.titulo}"');
    notifyListeners();
    return true;
  }

  /// Una misión creada hoy y sin cumplir se borra al instante. Las demás
  /// cuentan hasta el final del día (o de la semana, si son semanales), para
  /// que borrar no evite el castigo.
  void retirarMision(Mision m) {
    cerrarDiasPasados();
    final hoy = _reloj();
    if (m.creada == claveDia(hoy) && !estaHecha(m)) {
      misiones.remove(m);
    } else {
      final lunes = lunesDe(hoy);
      m.retiradaDesde = claveDia(
        m.vecesSemana == null
            ? diaSiguiente(hoy)
            : DateTime(lunes.year, lunes.month, lunes.day + 7),
      );
    }
    notifyListeners();
  }

  // --- Tienda ---

  void crearPremio(String nombre, int precio) {
    premios.add(Premio(id: _nuevoId(), nombre: nombre, precio: precio));
    notifyListeners();
  }

  void quitarPremio(Premio p) {
    premios.remove(p);
    notifyListeners();
  }

  /// Con un castigo pendiente o en curso la tienda está cerrada.
  bool get tiendaCerrada => minutosPendientes > 0 || castigoEnCurso;

  bool comprar(Premio p) {
    cerrarDiasPasados();
    if (tiendaCerrada || monedas < p.precio) return false;
    monedas -= p.precio;
    _anotar('Canjeaste "${p.nombre}" por ${p.precio} monedas. ¡Disfrútalo!');
    notifyListeners();
    return true;
  }

  // --- Avatar ---

  bool tiene(Cosmetico c) => _cosmeticos.contains(c.id);

  /// Compra un cosmético y se lo pone. También depende de la tienda abierta.
  bool comprarCosmetico(Cosmetico c) {
    cerrarDiasPasados();
    if (tiene(c) || tiendaCerrada || monedas < c.precio) return false;
    monedas -= c.precio;
    _cosmeticos.add(c.id);
    aspecto.puesto[c.ranura] = c.id;
    _anotar('Compraste "${c.nombre}" por ${c.precio} monedas');
    notifyListeners();
    return true;
  }

  /// Se pone un cosmético, o se lo quita si ya lo llevaba.
  void alternarCosmetico(Cosmetico c) {
    if (!tiene(c)) return;
    if (aspecto.puesto[c.ranura] == c.id) {
      aspecto.puesto.remove(c.ranura);
    } else {
      aspecto.puesto[c.ranura] = c.id;
    }
    notifyListeners();
  }

  void cambiarCuerpo(void Function(Aspecto) cambio) {
    cambio(aspecto);
    notifyListeners();
  }

  // --- Plan ---

  /// Sustituye las misiones y los premios por los de un plan, sin tocar el
  /// progreso. Las misiones empiezan mañana; las de hoy siguen contando.
  void aplicarPlan(Map<String, dynamic> j) {
    cerrarDiasPasados();
    final manana = claveDia(diaSiguiente(_reloj()));
    // Se lee todo antes de cambiar nada: un plan mal escrito no rompe la partida.
    final nuevas = [
      for (final m in (j['misiones'] as List).cast<Map<String, dynamic>>())
        Mision.fromJson({...m, 'id': _nuevoId(), 'creada': manana}),
    ];
    final nuevos = [
      for (final r in (j['premios'] as List).cast<Map<String, dynamic>>())
        Premio.fromJson({...r, 'id': _nuevoId()}),
    ];
    for (final m in misiones) {
      m.retiradaDesde ??= manana;
    }
    misiones.addAll(nuevas);
    premios
      ..clear()
      ..addAll(nuevos);
    _anotar('Cargaste un plan de ${nuevas.length} misiones: empieza mañana');
    notifyListeners();
  }

  // --- Malos hábitos ---

  void crearMalHabito(String nombre, int monedas) {
    malosHabitos.add(
      MalHabito(
        id: _nuevoId(),
        nombre: nombre,
        monedas: monedas,
        desde: claveDia(_reloj()),
      ),
    );
    notifyListeners();
  }

  void quitarMalHabito(MalHabito h) {
    malosHabitos.remove(h);
    notifyListeners();
  }

  int diasSinCaer(MalHabito h) {
    // En UTC para que un cambio de hora no reste un día.
    DateTime utc(String clave) => DateTime.parse('${clave}T00:00:00Z');
    return utc(claveDia(_reloj())).difference(utc(h.desde)).inDays;
  }

  /// Caer cuesta monedas (sin quedar en negativo) y suma tiempo de castigo.
  void caerEn(MalHabito h) {
    cerrarDiasPasados();
    final perdidas = min(monedas, h.monedas);
    monedas -= perdidas;
    _sumarCastigo(minutosMalHabito);
    h.desde = claveDia(_reloj());
    _anotar(
      'Caíste en "${h.nombre}": -$perdidas monedas y '
      '$minutosMalHabito min sin redes',
    );
    notifyListeners();
  }

  // --- Castigo ---

  void _sumarCastigo(int minutos) {
    minutosPendientes = min(maxMinutosCastigo, minutosPendientes + minutos);
  }

  bool get castigoEnCurso => castigoHasta?.isAfter(_reloj()) ?? false;

  Duration get castigoRestante =>
      castigoEnCurso ? castigoHasta!.difference(_reloj()) : Duration.zero;

  void empezarCastigo() {
    if (minutosPendientes == 0 || castigoEnCurso) return;
    castigoHasta = _reloj().add(Duration(minutes: minutosPendientes));
    _anotar(
      'Empezó el castigo: $minutosPendientes min sin YouTube, TikTok ni Facebook',
    );
    minutosPendientes = 0;
    notifyListeners();
  }

  // --- Cierre del día ---

  /// Cobra los días que terminaron desde la última vez. Se llama al abrir la
  /// app, al volver a ella y antes de cada acción.
  void cerrarDiasPasados() {
    final ahora = _reloj();
    final hoy = claveDia(ahora);
    if (hoy.compareTo(_diaActual) <= 0) return;

    final limite = claveDia(
      DateTime(ahora.year, ahora.month, ahora.day - maxDiasACobrar),
    );
    var dia = DateTime.parse(_diaActual);
    while (claveDia(dia).compareTo(hoy) < 0) {
      if (claveDia(dia).compareTo(limite) >= 0) {
        _cerrarDia(dia);
        if (dia.weekday == DateTime.sunday) _cerrarSemana(dia);
      }
      dia = diaSiguiente(dia);
    }
    misiones.removeWhere(
      (m) => m.retiradaDesde != null && m.retiradaDesde!.compareTo(hoy) <= 0,
    );
    _diaActual = hoy;
    notifyListeners();
  }

  /// Las misiones semanales no cuentan aquí: se revisan el domingo.
  void _cerrarDia(DateTime dia) {
    final tocaban = misiones
        .where((m) => m.vecesSemana == null && m.tocaEl(dia))
        .toList();
    if (tocaban.isEmpty) return; // Día libre: ni premio ni castigo.
    final falladas = tocaban.where((m) => !m.hechaEl(dia)).toList();
    final graves = falladas.where((m) => m.obligatoria).toList();

    if (graves.isNotEmpty) {
      _penalizar(
        '${claveDia(dia)}: fallaste ${_nombres(graves)}',
        graves.fold(0, (s, m) => s + m.dificultad.dano),
      );
    } else if (falladas.isEmpty) {
      racha++;
      vida = min(vidaMaxima, vida + curacionDiaPerfecto);
      monedas += monedasDiaPerfecto;
      _anotar(
        '${claveDia(dia)}: día perfecto. +$monedasDiaPerfecto monedas, '
        'racha de $racha',
      );
    } else if (falladas.length < tocaban.length) {
      racha++;
      _anotar('${claveDia(dia)}: cumpliste lo obligatorio, racha de $racha');
    } else {
      racha = 0;
      _anotar('${claveDia(dia)}: no hiciste ninguna misión, adiós racha');
    }
  }

  /// Revisa las obligatorias semanales. La primera semana, si empezó a medias,
  /// no castiga.
  void _cerrarSemana(DateTime domingo) {
    final lunes = claveDia(lunesDe(domingo));
    for (final m in misiones) {
      final veces = m.vecesSemana;
      if (veces == null || !m.obligatoria || !m.activaEl(domingo)) continue;
      if (m.creada.compareTo(lunes) > 0) continue;
      final hechas = m.vecesEnSemana(domingo);
      if (hechas < veces) {
        _penalizar(
          'Semana: "${m.titulo}" $hechas de $veces',
          m.dificultad.dano * (veces - hechas),
        );
      }
    }
  }

  static String _nombres(List<Mision> ms) =>
      ms.map((m) => '"${m.titulo}"').join(', ');

  void _penalizar(String motivo, int dano) {
    racha = 0;
    vida -= dano;
    _sumarCastigo(minutosCastigo);
    _anotar('$motivo. -$dano de vida y castigo sin redes');
    if (vida <= 0) {
      final perdidas = monedas - monedas ~/ 2;
      monedas -= perdidas;
      vida = vidaMaxima;
      _anotar('Te quedaste sin vida: pierdes $perdidas monedas y revives');
    }
  }

  // --- Guardado ---

  Map<String, dynamic> toJson() => {
    'version': 1,
    'diaActual': _diaActual,
    'xpTotal': xpTotal,
    'monedas': monedas,
    'vida': vida,
    'racha': racha,
    'minutosPendientes': minutosPendientes,
    'castigoHasta': castigoHasta?.toIso8601String(),
    'cosmeticos': _cosmeticos.toList(),
    'aspecto': aspecto.toJson(),
    'malosHabitos': [for (final h in malosHabitos) h.toJson()],
    'misiones': [for (final m in misiones) m.toJson()],
    'premios': [for (final p in premios) p.toJson()],
    'diario': [for (final e in diario) e.toJson()],
  };

  /// Restaura una partida guardada. Lee todo antes de cambiar nada, para que
  /// una copia dañada no deje la partida a medias.
  void cargar(Map<String, dynamic> j) {
    List<Map<String, dynamic>> lista(String k) =>
        (j[k] as List).cast<Map<String, dynamic>>();
    final dia = claveDia(DateTime.parse(j['diaActual'] as String));
    final xp = j['xpTotal'] as int;
    final oro = j['monedas'] as int;
    final salud = j['vida'] as int;
    final seguidos = j['racha'] as int;
    final minutos = j['minutosPendientes'] as int;
    final hasta = j['castigoHasta'] as String?;
    final fin = hasta == null ? null : DateTime.parse(hasta);
    final ms = lista('misiones').map(Mision.fromJson).toList();
    // Partidas antiguas: lo hecho hoy se guardaba aparte.
    final hechas = (j['hechasHoy'] as List?) ?? const [];
    for (final m in ms) {
      if (hechas.contains(m.id)) m.fechas.add(dia);
    }
    final malos = j['malosHabitos'] == null
        ? <MalHabito>[]
        : lista('malosHabitos').map(MalHabito.fromJson).toList();
    final ps = lista('premios').map(Premio.fromJson).toList();
    // Las partidas guardadas antes de existir el avatar no traen estos datos.
    final ropa = (j['cosmeticos'] as List?)?.cast<String>().toSet() ?? {};
    final cuerpo = j['aspecto'] == null
        ? Aspecto()
        : Aspecto.fromJson(j['aspecto'] as Map<String, dynamic>);
    final es = lista('diario').map(Evento.fromJson).toList();

    _diaActual = dia;
    xpTotal = xp;
    monedas = oro;
    vida = salud;
    racha = seguidos;
    minutosPendientes = minutos;
    castigoHasta = fin;
    malosHabitos
      ..clear()
      ..addAll(malos);
    misiones
      ..clear()
      ..addAll(ms);
    premios
      ..clear()
      ..addAll(ps);
    _cosmeticos
      ..clear()
      ..addAll(cosmeticosIniciales)
      ..addAll(ropa);
    aspecto = cuerpo;
    diario
      ..clear()
      ..addAll(es);
    notifyListeners();
  }

  int _contador = 0;
  String _nuevoId() => '${_reloj().microsecondsSinceEpoch}-${_contador++}';

  void _anotar(String texto) {
    diario.insert(0, Evento(_reloj(), texto));
    if (diario.length > _maxEventos) diario.removeLast();
  }
}
