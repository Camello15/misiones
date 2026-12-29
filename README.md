# Misiones

App personal que convierte las tareas diarias en un juego. Flutter, sin
servidor ni cuentas: la partida se guarda en el propio celular (iPhone).

## Reglas

| Dificultad | XP | Monedas | Vida perdida si fallas |
|---|---|---|---|
| Fácil | 10 | 5 | 5 |
| Media | 25 | 12 | 10 |
| Difícil | 50 | 25 | 20 |

- Pasar del nivel n al siguiente cuesta 100·n XP.
- Día perfecto: +10 monedas, +10 de vida y sube la racha.
- Día con algún fallo: racha a 0 y 2 h de castigo sin YouTube, TikTok ni Facebook (máximo 4 h acumuladas).
- Con castigo pendiente o en curso, la tienda está cerrada.
- Vida a 0: pierdes la mitad de las monedas y revives con 100.
- Retirar una misión antigua cuenta desde mañana.

Los números están en `lib/juego/modelos.dart` y `lib/juego/partida.dart`.

## Código

- `lib/juego/`: reglas y estado, sin interfaz.
- `lib/ui/`: pantallas. Cada misión lleva un emoji o una foto pequeña.
- `lib/main.dart`: arranque y guardado.

## Comandos

    flutter test
    flutter analyze
    flutter build web --release --no-wasm-dry-run --no-web-resources-cdn --base-href /misiones/

## En el iPhone

Es una app web: se abre en Safari y se usa Compartir > Añadir a pantalla de
inicio. En Diario > Copia y plan se pega un plan o una copia de seguridad.
Los planes personales van en `privado/`, que git ignora.

### Bloqueo de YouTube, TikTok y Facebook con Atajos (sin probar aún en un iPhone real)

La app abre el atajo `Castigo` y le pasa la hora de fin como `aaaaMMddHHmm`.

1. Atajo `Castigo`: guardar la entrada en el archivo `castigo.txt`, sobrescribiendo.
2. Automatización "Al abrir una app" (YouTube, TikTok y Facebook), con ejecución inmediata: leer
   `castigo.txt`, dar a la fecha actual el formato `yyyyMMddHHmm` y, si el
   número del archivo es mayor, ir a la pantalla de inicio.

## Plan

1. **Hecho:** misiones con hora, XP, monedas, vida, racha, tienda, castigo, copia y planes.
2. Publicar la web e instalarla en el iPhone.
3. Montar y probar el bloqueo con Atajos.
4. Recordatorios, estadísticas, personaje y logros.
