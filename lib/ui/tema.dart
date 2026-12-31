import 'package:material_ui/material_ui.dart';

/// Colores con significado propio en el juego.
abstract final class Tono {
  static const fondo = Color(0xFF13131A);
  static const tarjeta = Color(0xFF1E1E2A);
  static const borde = Color(0xFF353548);
  static const texto = Color(0xFFF3F1FA);
  static const tenue = Color(0xFFB3B1C6);
  static const acento = Color(0xFFA48BFA);
  static const sobreAcento = Color(0xFF1B1233);
  static const oro = Color(0xFFF7C948);
  static const vida = Color(0xFFFF6B6B);
  static const xp = Color(0xFFB9A7FF);
  static const racha = Color(0xFFFF9F45);
  static const meta = Color(0xFF6FE0D2);
}

/// Letra de píxeles para títulos y cifras; el texto corrido usa la normal,
/// que se lee mejor.
const letraPixel = 'Jersey';

ThemeData temaJuego() {
  final colores =
      ColorScheme.fromSeed(
        seedColor: Tono.acento,
        brightness: Brightness.dark,
      ).copyWith(
        primary: Tono.acento,
        onPrimary: Tono.sobreAcento,
        surface: Tono.fondo,
        onSurface: Tono.texto,
        onSurfaceVariant: Tono.tenue,
        surfaceContainerHighest: const Color(0xFF2B2B3D),
        surfaceContainerHigh: Tono.tarjeta,
        surfaceContainer: Tono.tarjeta,
        surfaceContainerLow: Tono.tarjeta,
        outline: const Color(0xFF77758F),
        outlineVariant: Tono.borde,
        errorContainer: const Color(0xFF5A1F2B),
        onErrorContainer: const Color(0xFFFFDADF),
      );
  final forma = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  final base = ThemeData(colorScheme: colores);
  // Tamaños algo mayores de lo normal: esta letra ocupa menos.
  TextStyle? pixel(TextStyle? t, double tamano) =>
      t?.copyWith(fontFamily: letraPixel, fontSize: tamano, height: 1.1);
  final texto = base.textTheme;
  return base.copyWith(
    textTheme: texto.copyWith(
      headlineMedium: pixel(texto.headlineMedium, 34),
      headlineSmall: pixel(texto.headlineSmall, 30),
      titleLarge: pixel(texto.titleLarge, 26),
    ),
    cardTheme: CardThemeData(
      color: Tono.tarjeta,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      shape: forma.copyWith(
        side: const BorderSide(color: Tono.borde, width: 1),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: forma,
        minimumSize: const Size(48, 48),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: forma,
        minimumSize: const Size(48, 48),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: Tono.acento,
      foregroundColor: Tono.sobreAcento,
      shape: forma,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Tono.tarjeta,
      indicatorColor: Color(0xFF3B3360),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: forma,
    ),
  );
}
