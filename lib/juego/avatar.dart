/// Personaje de píxeles: catálogo de cosméticos y cómo se compone el dibujo.
///
/// Cada dibujo es una lista de filas de texto. Cada letra es un píxel cuyo
/// color está en `colores`; el punto es transparente. Coordenadas en píxeles:
/// el cuerpo ocupa x 4–15, y 5–26.
library;

enum Ranura {
  cabeza('Cabeza'),
  gafas('Gafas'),
  camiseta('Camisetas'),
  pantalon('Pantalones'),
  zapatos('Zapatos'),
  espalda('Espalda'),
  mano('Mano'),
  mascota('Mascota');

  const Ranura(this.nombre);

  final String nombre;
}

class Capa {
  const Capa(this.x, this.y, this.filas, this.colores);

  final int x;
  final int y;
  final List<String> filas;
  final Map<String, int> colores;
}

class Cosmetico {
  const Cosmetico(
    this.id,
    this.nombre,
    this.ranura,
    this.precio,
    this.capa, {
    this.tapaPelo = false,
  });

  final String id;
  final String nombre;
  final Ranura ranura;
  final int precio;
  final Capa capa;

  /// Los sombreros cerrados esconden el pelo que sobresale por arriba.
  final bool tapaPelo;
}

/// Cómo es y qué lleva puesto el personaje.
class Aspecto {
  int piel = 1;
  int pelo = 0;
  int colorPelo = 1;
  int ojos = 0;
  final Map<Ranura, String> puesto = {
    Ranura.camiseta: 'camiseta_basica',
    Ranura.pantalon: 'pantalon_basico',
    Ranura.zapatos: 'zapatos_basicos',
  };

  Map<String, dynamic> toJson() => {
    'piel': piel,
    'pelo': pelo,
    'colorPelo': colorPelo,
    'ojos': ojos,
    'puesto': {for (final e in puesto.entries) e.key.name: e.value},
  };

  static Aspecto fromJson(Map<String, dynamic> j) {
    final a = Aspecto()
      ..piel = (j['piel'] as int).clamp(0, tonosPiel.length - 1)
      ..pelo = (j['pelo'] as int).clamp(0, peinados.length - 1)
      ..colorPelo = (j['colorPelo'] as int).clamp(0, coloresPelo.length - 1)
      ..ojos = (j['ojos'] as int).clamp(0, coloresOjos.length - 1);
    a.puesto.clear();
    (j['puesto'] as Map<String, dynamic>).forEach((ranura, id) {
      a.puesto[Ranura.values.byName(ranura)] = id as String;
    });
    return a;
  }
}

/// (base, sombra)
const tonosPiel = [
  (0xFFFFDFC4, 0xFFE0AC8A),
  (0xFFF0C08E, 0xFFC98F5E),
  (0xFFD79C66, 0xFFAD7340),
  (0xFFA96E42, 0xFF80502C),
  (0xFF7A4A2A, 0xFF57331C),
  (0xFF8CCB7E, 0xFF5C9A55), // duende
];

/// (base, sombra, brillo)
const coloresPelo = [
  (0xFF2B2430, 0xFF17131B, 0xFF4B4156),
  (0xFF6B4226, 0xFF472A17, 0xFF8F5C38),
  (0xFFE3B34C, 0xFFB08129, 0xFFF9DB8B),
  (0xFFC4502B, 0xFF8C3219, 0xFFE87B4C),
  (0xFFB9BECB, 0xFF858B9C, 0xFFE6E9F0),
  (0xFF3F8AE0, 0xFF2761A8, 0xFF7DB8F7),
  (0xFFE267A6, 0xFFA93F77, 0xFFF9A0CB),
];

const coloresOjos = [
  0xFF3B2A20,
  0xFF2F6FD0,
  0xFF2E8B4A,
  0xFF8A4FC7,
  0xFFC23B3B,
];

const _cabeza = [
  '.aaaaaaaa.',
  'aaaaaaaaaa',
  'aaaaaaaaaa',
  'baaaaaaaaa',
  'baaaweaawe',
  'baaaweaawe',
  'bbaaaaaaaa',
  '.baaaabba.',
  '..bbbbbb..',
];
const _torso = [
  '.aaaaaaaaaa.',
  'aabaaaaaabaa',
  'aabaaaaaabaa',
  'aabaaaaaabaa',
  'aabaaaaaabaa',
  'aabaaaaaabaa',
  'aa.aaaaaa.aa',
];
const _piernas = [
  'aaaaaaaa',
  'aaabbaaa',
  'aaa..aaa',
  'aaa..aaa',
  'aaa..aaa',
  'aaa..aaa',
];

/// Peinados: nombre y dibujo desde x 4, y 2 (h base, g sombra, l brillo).
const peinados = [
  (
    'Corto',
    [
      '............',
      '..hhhhhhhh..',
      '.hhlllhhhhh.',
      'hhllhhhhhhhh',
      'hhhhhhhhhhhh',
      'hhhhghhghhg.',
      'hhg.........',
      'hg..........',
    ],
  ),
  (
    'De punta',
    [
      '..h..hh..h..',
      '.hh.hhh.hhh.',
      '.hhhllhhhhhh',
      'hhhllhhhhhh.',
      'hhhhhhhhhhhh',
      'hhgh.gh.gh..',
      'hg..........',
      'g...........',
    ],
  ),
  (
    'Largo',
    [
      '............',
      '..hhhhhhhh..',
      '.hhlllhhhhh.',
      'hhllhhhhhhhh',
      'hhhhhhhhhhhh',
      'hhhgg...ghhh',
      'hhh.......hh',
      'hhg........h',
      'hhg........h',
      'hhg........g',
      'hhh.........',
      'hhhh........',
      'hhhg........',
      'hhg.........',
      '.hg.........',
    ],
  ),
  (
    'Rizado',
    [
      '..hhh.hhhh..',
      '.hllhhhllhh.',
      'hhlhhghhlhhh',
      'hhhghhhhghhh',
      'hghhhghhhhgh',
      'hhhg.gh.ghhh',
      'hhg.......hg',
      'ghh.........',
      '.gg.........',
    ],
  ),
  (
    'Moño',
    [
      'hhh.........',
      'hlhhhhhhhh..',
      'hhhlllhhhhh.',
      '.hhlhhhhhhhh',
      'hhhhhhhhhhhh',
      'hhg.....ghh.',
      'hg..........',
    ],
  ),
  ('Rapado', <String>[]),
];

const _mangaCorta = [
  '.1111111111.',
  '112111111211',
  '112111111211',
  '..21111112..',
  '..11111111..',
  '..11111111..',
  '..22222222..',
];
const _mangaLarga = [
  '.1111111111.',
  '112111111211',
  '112111111211',
  '112111111211',
  '112111111211',
  '112111111211',
  '..22222222..',
];
const _largo = [
  '22222222',
  '11122111',
  '111..112',
  '111..112',
  '111..112',
  '111..112',
];
const _corto = ['22222222', '11122111', '111..112', '222..222'];
const _zapatilla = ['111..111', '3333.3333'];
const _bota = ['222..222', '111..111', '3333.3333'];

const catalogo = [
  // --- Camisetas ---
  Cosmetico(
    'camiseta_basica',
    'Camiseta blanca',
    Ranura.camiseta,
    0,
    Capa(4, 14, _mangaCorta, {'1': 0xFFE8E6DF, '2': 0xFFB9B5AA}),
  ),
  Cosmetico(
    'camiseta_roja',
    'Camiseta roja',
    Ranura.camiseta,
    30,
    Capa(4, 14, _mangaCorta, {'1': 0xFFD0453E, '2': 0xFF962C2C}),
  ),
  Cosmetico(
    'camiseta_larga',
    'Camiseta térmica',
    Ranura.camiseta,
    45,
    Capa(4, 14, _mangaLarga, {'1': 0xFF3E8F7C, '2': 0xFF276254}),
  ),
  Cosmetico(
    'camiseta_marinera',
    'Marinera',
    Ranura.camiseta,
    60,
    Capa(
      4,
      14,
      [
        '.1111111111.',
        '332333333233',
        '112111111211',
        '..23333332..',
        '..11111111..',
        '..33333333..',
        '..22222222..',
      ],
      {'1': 0xFFF1F1EC, '2': 0xFFB4BBC9, '3': 0xFF2F4F96},
    ),
  ),
  Cosmetico(
    'camisa_lenador',
    'Camisa de leñador',
    Ranura.camiseta,
    90,
    Capa(
      4,
      14,
      [
        '.1311331131.',
        '332333333233',
        '132131131213',
        '132131131213',
        '332333333233',
        '132131131213',
        '..22222222..',
      ],
      {'1': 0xFFC93F36, '2': 0xFF6D1F22, '3': 0xFF8B2A2C},
    ),
  ),
  Cosmetico(
    'sudadera',
    'Sudadera negra',
    Ranura.camiseta,
    120,
    Capa(
      4,
      14,
      [
        '.1133333311.',
        '112143341211',
        '112141141211',
        '112111111211',
        '112133331211',
        '112133331211',
        '..22222222..',
      ],
      {'1': 0xFF3A3D4C, '2': 0xFF242633, '3': 0xFF525668, '4': 0xFFEDEDED},
    ),
  ),
  Cosmetico(
    'traje',
    'Traje elegante',
    Ranura.camiseta,
    200,
    Capa(
      4,
      14,
      [
        '.1113443111.',
        '112134431211',
        '112113311211',
        '112113311211',
        '112111311211',
        '112111111211',
        '..22222222..',
      ],
      {'1': 0xFF2D3A5E, '2': 0xFF1C2541, '3': 0xFFF4F4F4, '4': 0xFFC23B3B},
    ),
  ),
  Cosmetico(
    'peto_hierro',
    'Peto de hierro',
    Ranura.camiseta,
    320,
    Capa(
      4,
      14,
      [
        '333111111333',
        '132133111213',
        '112131111211',
        '442111111244',
        '442122221244',
        '112111111211',
        '..44444444..',
      ],
      {'1': 0xFFA9B1C2, '2': 0xFF6C7488, '3': 0xFFDDE3EE, '4': 0xFF7A5230},
    ),
  ),

  // --- Pantalones ---
  Cosmetico(
    'pantalon_basico',
    'Pantalón gris',
    Ranura.pantalon,
    0,
    Capa(6, 21, _largo, {'1': 0xFF7C8190, '2': 0xFF585D6B}),
  ),
  Cosmetico(
    'pantalon_corto',
    'Bermudas',
    Ranura.pantalon,
    30,
    Capa(6, 21, _corto, {'1': 0xFFC7A469, '2': 0xFF957643}),
  ),
  Cosmetico(
    'vaqueros',
    'Vaqueros',
    Ranura.pantalon,
    50,
    Capa(6, 21, _largo, {'1': 0xFF3F68AE, '2': 0xFF294780}),
  ),
  Cosmetico(
    'pantalon_deporte',
    'Pantalón deportivo',
    Ranura.pantalon,
    80,
    Capa(
      6,
      21,
      ['22222222', '31122113', '311..113', '311..113', '311..113', '311..113'],
      {'1': 0xFF2B2E3B, '2': 0xFF1A1C26, '3': 0xFFF2F2F2},
    ),
  ),
  Cosmetico(
    'pantalon_hierro',
    'Grebas de hierro',
    Ranura.pantalon,
    260,
    Capa(
      6,
      21,
      ['44444444', '11122111', '131..131', '222..222', '131..131', '111..112'],
      {'1': 0xFFA9B1C2, '2': 0xFF6C7488, '3': 0xFFDDE3EE, '4': 0xFF7A5230},
    ),
  ),

  // --- Zapatos ---
  Cosmetico(
    'zapatos_basicos',
    'Zapatos marrones',
    Ranura.zapatos,
    0,
    Capa(6, 25, _zapatilla, {'1': 0xFF7A5230, '3': 0xFF4E331D}),
  ),
  Cosmetico(
    'zapatillas_rojas',
    'Zapatillas rojas',
    Ranura.zapatos,
    40,
    Capa(6, 25, _zapatilla, {'1': 0xFFD9443C, '3': 0xFFF2F2F2}),
  ),
  Cosmetico(
    'botas',
    'Botas de aventura',
    Ranura.zapatos,
    90,
    Capa(6, 24, _bota, {'1': 0xFF8A5A2F, '2': 0xFFC79A5B, '3': 0xFF3D2817}),
  ),
  Cosmetico(
    'botas_cohete',
    'Botas cohete',
    Ranura.zapatos,
    280,
    Capa(
      6,
      24,
      ['222..222', '131..131', '1111.1111', '4.4..4.4'],
      {'1': 0xFFC23B3B, '2': 0xFFE3E6EE, '3': 0xFFF7C948, '4': 0xFFFF9A2E},
    ),
  ),

  // --- Gafas ---
  Cosmetico(
    'gafas_redondas',
    'Gafas redondas',
    Ranura.gafas,
    40,
    Capa(
      5,
      8,
      ['....11..11.', '1111..11..1', '...1..11..1', '....11..11.'],
      {'1': 0xFFB5842B},
    ),
  ),
  Cosmetico(
    'gafas_sol',
    'Gafas de sol',
    Ranura.gafas,
    70,
    Capa(
      5,
      9,
      ['1111131113', '...111.111'],
      {'1': 0xFF15161C, '3': 0xFF8893AD},
    ),
  ),
  Cosmetico(
    'gafas_3d',
    'Gafas 3D',
    Ranura.gafas,
    90,
    Capa(
      5,
      8,
      ['...1111111', '1111rr1bb1', '...1rr1bb1', '...1111111'],
      {'1': 0xFFF2F2F2, 'r': 0xFFE0433C, 'b': 0xFF39B7E0},
    ),
  ),
  Cosmetico(
    'parche',
    'Parche pirata',
    Ranura.gafas,
    110,
    Capa(5, 8, ['1111111111', '...1111...', '...111....'], {'1': 0xFF1B1A22}),
  ),

  // --- Cabeza ---
  Cosmetico(
    'gorra',
    'Gorra',
    Ranura.cabeza,
    60,
    Capa(
      4,
      2,
      [
        '..11111111..',
        '.1133111111.',
        '111311111111',
        '111111111111',
        '2222222222222222',
      ],
      {'1': 0xFF2E7BD1, '2': 0xFF1C4F8C, '3': 0xFF7DB8F7},
    ),
    tapaPelo: true,
  ),
  Cosmetico(
    'gorro_lana',
    'Gorro de lana',
    Ranura.cabeza,
    80,
    Capa(
      4,
      0,
      [
        '....3333....',
        '....3333....',
        '..11111111..',
        '.1121121121.',
        '112112112112',
        '333333333333',
        '333333333333',
      ],
      {'1': 0xFFC9463F, '2': 0xFF963030, '3': 0xFFF1EBDD},
    ),
    tapaPelo: true,
  ),
  Cosmetico(
    'sombrero_mago',
    'Sombrero de mago',
    Ranura.cabeza,
    220,
    Capa(
      2,
      -4,
      [
        '...11...........',
        '...1111.........',
        '....11111.......',
        '.....13111......',
        '.....111111.....',
        '....11111211....',
        '....11311111....',
        '...1111111211...',
        '...4444554444...',
        '.21111111111112.',
        '2222222222222222',
      ],
      {
        '1': 0xFF6A45B8,
        '2': 0xFF452A80,
        '3': 0xFFF7D768,
        '4': 0xFFB5842B,
        '5': 0xFFF7D768,
      },
    ),
    tapaPelo: true,
  ),
  Cosmetico(
    'casco_hierro',
    'Casco de hierro',
    Ranura.cabeza,
    300,
    Capa(
      4,
      2,
      [
        '...333311...',
        '..13311111..',
        '.1331111112.',
        '113111111112',
        '111111111112',
        '222222222222',
        '1112...22..2',
        '1112.......2',
        '1112.......2',
        '1112.......2',
        '.112.......2',
        '..22......2.',
      ],
      {'1': 0xFFA9B1C2, '2': 0xFF6C7488, '3': 0xFFDDE3EE},
    ),
    tapaPelo: true,
  ),
  Cosmetico(
    'corona',
    'Corona de oro',
    Ranura.cabeza,
    400,
    Capa(
      5,
      0,
      ['1...11...1', '11.1331.11', '1131r11311', '1111111111', '2222222222'],
      {'1': 0xFFF2C230, '2': 0xFFB5842B, '3': 0xFFFFEE9E, 'r': 0xFFD9304F},
    ),
  ),

  // --- Espalda ---
  Cosmetico(
    'mochila',
    'Mochila',
    Ranura.espalda,
    100,
    Capa(
      1,
      14,
      ['.111', '1111', '1331', '1221', '1331', '1111', '.222'],
      {'1': 0xFF3E8F5A, '2': 0xFF27613B, '3': 0xFFE0B24F},
    ),
  ),
  Cosmetico(
    'capa',
    'Capa de héroe',
    Ranura.espalda,
    180,
    Capa(
      1,
      14,
      [
        '...111111111111',
        '..1111111111111',
        '..1121111111112',
        '..1121111111112',
        '.11121111111112',
        '.11211111111112',
        '.11211111111112',
        '11211111111112.',
        '11211111111112.',
        '1121111111112..',
        '222222222222...',
      ],
      {'1': 0xFFB82F3E, '2': 0xFF7C1D2B},
    ),
  ),
  Cosmetico(
    'alas',
    'Alas de murciélago',
    Ranura.espalda,
    380,
    Capa(
      -3,
      11,
      [
        '.1....................1.',
        '111..................111',
        '1211................1121',
        '12211..............11221',
        '122211............112221',
        '1221221..........1221221',
        '1221221..........1221221',
        '12.12211........11221.21',
        '1...1221........1221...1',
        '.....12..........21.....',
      ],
      {'1': 0xFF4A3170, '2': 0xFF7E57B8},
    ),
  ),

  // --- Mano ---
  Cosmetico(
    'cafe',
    'Café para llevar',
    Ranura.mano,
    50,
    Capa(
      15,
      16,
      ['3333', '1111', '1221', '1221', '1111'],
      {'1': 0xFFF1EBDD, '2': 0xFF3E8F5A, '3': 0xFF6B4226},
    ),
  ),
  Cosmetico(
    'pico',
    'Pico de minero',
    Ranura.mano,
    140,
    Capa(
      14,
      10,
      [
        '.1333.',
        '112231',
        '1.22.1',
        '1.22.1',
        '..22..',
        '..22..',
        '..22..',
        '..22..',
        '..22..',
        '..22..',
        '..22..',
      ],
      {'1': 0xFF8D95A8, '2': 0xFF8A5A2F, '3': 0xFFDDE3EE},
    ),
  ),
  Cosmetico(
    'espada',
    'Espada de luz',
    Ranura.mano,
    240,
    Capa(
      14,
      7,
      [
        '..1..',
        '.131.',
        '.132.',
        '.132.',
        '.132.',
        '.132.',
        '.132.',
        '.132.',
        '.132.',
        '.132.',
        '44444',
        '..5..',
        '..5..',
        '..4..',
      ],
      {
        '1': 0xFF6FD6F5,
        '2': 0xFF2F8FC4,
        '3': 0xFFE2FAFF,
        '4': 0xFFF2C230,
        '5': 0xFF7A5230,
      },
    ),
  ),

  // --- Mascota ---
  Cosmetico(
    'gato',
    'Gatito',
    Ranura.mascota,
    150,
    Capa(
      19,
      19,
      [
        '....1...1',
        '2...11111',
        '2...1e1e1',
        '2...11311',
        '.111111..',
        '.121211..',
        '.1.1.11..',
        '.1.1.1.1.',
      ],
      {'1': 0xFFE89A45, '2': 0xFFB86F25, '3': 0xFFE8788A, 'e': 0xFF20202A},
    ),
  ),
  Cosmetico(
    'perro',
    'Perrito',
    Ranura.mascota,
    150,
    Capa(
      19,
      19,
      [
        '....211..',
        '1...22111',
        '1...22e11',
        '.1..11113',
        '.1111133.',
        '.111111..',
        '.1.1.11..',
        '.2.2.2.2.',
      ],
      {'1': 0xFFC98F54, '2': 0xFF7A4B26, '3': 0xFFF3E3C8, 'e': 0xFF20202A},
    ),
  ),
];

final Map<String, Cosmetico> cosmeticosPorId = {
  for (final c in catalogo) c.id: c,
};

/// Lo que se tiene desde el principio.
final Set<String> cosmeticosIniciales = {
  for (final c in catalogo)
    if (c.precio == 0) c.id,
};

typedef Pixeles = Map<(int, int), int>;

const _colorContorno = 0xFF15121C;

void _pintar(Pixeles destino, Capa capa, {int? desdeY}) {
  for (var f = 0; f < capa.filas.length; f++) {
    final y = capa.y + f;
    if (desdeY != null && y < desdeY) continue;
    for (var c = 0; c < capa.filas[f].length; c++) {
      final letra = capa.filas[f][c];
      if (letra != '.') destino[(capa.x + c, y)] = capa.colores[letra]!;
    }
  }
}

/// Rodea el dibujo con un borde oscuro de un píxel.
Pixeles _conContorno(Pixeles dibujo) => {
  for (final (x, y) in dibujo.keys)
    for (final (dx, dy) in const [(0, 1), (0, -1), (1, 0), (-1, 0)])
      (x + dx, y + dy): _colorContorno,
  ...dibujo,
};

Pixeles dibujarCosmetico(Cosmetico c) {
  final p = <(int, int), int>{};
  _pintar(p, c.capa);
  return _conContorno(p);
}

/// Dibuja el personaje. Con [probando] muestra ese artículo como si lo llevara.
Pixeles dibujarAvatar(Aspecto a, {Cosmetico? probando}) {
  Cosmetico? en(Ranura r) =>
      probando?.ranura == r ? probando : cosmeticosPorId[a.puesto[r]];

  final p = <(int, int), int>{};
  void poner(Ranura r) {
    final c = en(r);
    if (c != null) _pintar(p, c.capa);
  }

  final (piel, sombra) = tonosPiel[a.piel];
  final carne = {
    'a': piel,
    'b': sombra,
    'w': 0xFFFFFFFF,
    'e': coloresOjos[a.ojos],
  };
  final (base, oscuro, brillo) = coloresPelo[a.colorPelo];

  poner(Ranura.espalda);
  _pintar(p, Capa(4, 14, _torso, carne));
  _pintar(p, Capa(6, 21, _piernas, carne));
  poner(Ranura.pantalon);
  poner(Ranura.zapatos);
  poner(Ranura.camiseta);
  _pintar(p, Capa(5, 5, _cabeza, carne));
  _pintar(
    p,
    Capa(4, 2, peinados[a.pelo].$2, {'h': base, 'g': oscuro, 'l': brillo}),
    desdeY: (en(Ranura.cabeza)?.tapaPelo ?? false) ? 6 : null,
  );
  poner(Ranura.gafas);
  poner(Ranura.cabeza);
  poner(Ranura.mano);
  poner(Ranura.mascota);
  return _conContorno(p);
}
