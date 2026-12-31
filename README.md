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
- Misión obligatoria fallada: pierdes vida, racha a 0 y 2 h de castigo sin YouTube, TikTok ni Facebook (máximo 4 h acumuladas).
- Misión opcional fallada: solo pierdes su premio y el día perfecto.
- Misión semanal (por ejemplo, 3 veces): sale cada día hasta cumplirla. Si es obligatoria, el domingo cobra cada vez que faltó; la primera semana a medias no cuenta.
- Mal hábito: al caer pierdes monedas y sumas 1 h de castigo.
- Las monedas sirven para premios de la vida real y para ropa del avatar.
- Con castigo pendiente o en curso, la tienda está cerrada.
- Vida a 0: pierdes la mitad de las monedas y revives con 100.
- Retirar una misión antigua cuenta desde mañana (o desde el lunes, si es semanal).

Los números están en `lib/juego/modelos.dart` y `lib/juego/partida.dart`.

## Código

- `lib/juego/`: reglas y estado, sin interfaz.
- `lib/juego/avatar.dart`: personaje de píxeles y catálogo de cosméticos (dibujos propios).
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

1. **Hecho:** misiones con hora, XP, monedas, vida, racha, tienda, castigo, copia, planes y avatar.
2. Montar y probar el bloqueo con Atajos.
3. Recordatorios, estadísticas y logros.
