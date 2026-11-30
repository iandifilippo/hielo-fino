# Thin Ice

(Antes se llamaba Hielo Fino; el repositorio conserva el nombre `hielo-fino`.)

Juego de puzzle en Godot 4, en inglés y español: lleva el bloque de hielo **parado** hasta el hoyo naranja sin que el hielo se rompa bajo tus pies.

## Cómo se juega

- El bloque mide 1 × 1 × 2 y avanza **volteándose**: parado ocupa una casilla, acostado ocupa dos.
- Ganas cuando el bloque entra **parado** al hoyo naranja.
- Si alguna parte del bloque queda sobre el agua, te caes.
- **Nieve:** nunca se rompe. **Hielo:** aguanta dos aterrizajes. **Grieta:** aguanta uno. Las casillas se rompen cuando el bloque se va de ellas.
- **Paredes:** no se pueden atravesar (solo en Extensión).
- **Interruptor suave (O):** se activa con cualquier parte del bloque. **Interruptor pesado (X):** solo si el bloque cae parado encima. Cada vez que se pisan, abren o cierran sus **puentes (B)**. Algunos interruptores solo abren y otros solo cierran: si pisas el equivocado toca reiniciar o dar toda la vuelta.
- **Puente abierto (A):** empieza puesto y un interruptor lo puede hundir.
- **Frágil (naranja):** aguanta el bloque acostado, pero si lo paras encima se cae con todo.
- **Partidor (T):** parado encima, el bloque se parte en dos cubos. Se mueve uno a la vez y se vuelven a juntar al quedar lado a lado. Los cubos solo activan el interruptor suave.
- Terminar en el par o menos da ★★★.

## Controles

| Tecla | Acción |
|---|---|
| W A S D o flechas | Voltear el bloque (la cámara es fija) |
| R | Reiniciar el nivel |
| Espacio | Cambiar de cubo (bloque partido) / siguiente nivel |
| Enter | Siguiente nivel |
| Esc | Pausa (Esc otra vez: menú principal) |

## Modos

- **Fácil:** 5 niveles de pura nieve.
- **Intermedio:** 5 niveles que van presentando el hielo y las grietas, con nieve donde apoyarse.
- **Difícil:** 5 niveles con hielo y grietas.
- **Reto:** 5 niveles contra el reloj.
- **Extensión:** 6 niveles con interruptores, puentes, el partidor y un laberinto con paredes.
- En el menú se elige el modo y luego el nivel; cada nivel muestra las estrellas ganadas. En **Settings / Ajustes** se cambia el idioma y el volumen.
- **Troll:** 6 niveles muy difíciles con casillas frágiles, interruptores de una sola vía y trampas.

## Renderizador y web

El proyecto usa el renderizador **Compatibility** (OpenGL), que es el que funciona al exportar a web. Todo lo nuevo se probó pensando en eso: shaders sin texturas, partículas de CPU y nada de SSAO, SSR ni niebla volumétrica. Si alguien mete un shader pesado, hay que probarlo con Compatibility antes de subirlo.

## Visual y ambiente

Estilo minimalista y tranquilo: azul noche, blanco hielo y un solo acento cálido (la meta).

- `materiales/hielo.gdshader`: hielo suave para las casillas de hielo y el bloque (reemplaza al viejo `hielo_cristal.gdshader`, que ya no se usaba y estaba muy recargado).
- `materiales/agua.gdshader`: agua de lago oscura y calmada, con líneas de luz suaves y destellos; al fondo toma el color del cielo.
- `materiales/cielo.gdshader`: degradado, nubes estiradas como pinceladas, resplandor del sol, luna y pocas estrellas.
- `scripts/ciclo_dia.gd`: el ciclo de día (360 s). Pasa por noche, amanecer rosado, mañana azul, tarde, atardecer rosa y crepúsculo violeta. Los colores de cada momento están en la lista `CLAVES`. La hora sigue corriendo al cambiar de nivel y del menú al juego.
- `scripts/ambiente.gd`: aplica el ciclo al cielo, la luz, el agua y la niebla, y pone nieve que cae despacio sobre el tablero (nodo `Ambiente` en `juego.tscn`). Truco para probar: mantener pulsada la tecla **T** acelera el día.

## Música y volumen

La música de fondo es `musica/calma.ogg` (piano suave y pad, casi 5 minutos, en bucle). Se generó con código, igual que los efectos, así que no tiene derechos de autor de terceros (`python3 herramientas/generar_musica.py`, necesita numpy y ffmpeg).

- `scripts/musica.gd` es un autoload llamado `Musica`: sigue sonando al pasar del menú al juego y se repite sola.
- Hay dos buses de audio (`default_bus_layout.tres`): **Musica** y **Efectos**. Los sonidos de `sonidos.gd` van al bus Efectos.
- Para el control de volumen de opciones: `Musica.poner_volumen_musica(valor)` y `Musica.poner_volumen_efectos(valor)`, con valores de 0.0 a 1.0. Se guardan solos en `user://ajustes.cfg`. Para leerlos: `Musica.volumen_musica()` y `Musica.volumen_efectos()`.
- Para agregar otra canción: ponerla en `musica/` (`.ogg` o `.mp3`) y añadir su ruta a `PISTAS` en `musica.gd`. Anotar autor, licencia y enlace en `CREDITOS.md`.

## Equipo

Cada integrante trabaja en su rama y todo se fusiona en `main`.

| Integrante | Rama | Se encarga de |
|---|---|---|
| Matheus Aponte | `rama-matheus` | Niveles Intermedios, Pitch Deck e itch.io |
| Ian Di Filippo | `rama-ian` | Mecánicas nuevas y niveles de Extensión |
| Juan Coba | `rama-coba` | Shaders, ambiente y música |
| Stephanie Ortiz | `rama-stephanie` | Interfaz y pruebas (QA) |

## Estado y pendientes

### Matheus

- [x] HUD separado en `scripts/hud.gd`
- [x] Botón y paquete Intermedio
- [x] 5 niveles Intermedios escritos, con el par verificado
- [ ] Probar los niveles 2 a 5 jugándolos
- [ ] Subir los cambios y fusionarlos en `main` (desbloquea a Ian y Stephanie)
- [ ] Pitch Deck (cuando estén las capturas con los shaders y la interfaz nuevos)
- [ ] Página de itch.io

### Ian

- [x] Interruptor suave y pesado, con puentes
- [x] Bloque que se divide en dos (partidor T)
- [x] Niveles de Extensión (6 en total)
- [x] Cámara fija para todos los niveles
- [x] Casilla frágil, puente abierto e interruptores que solo abren o solo cierran
- [x] Niveles Troll (6 en total)

### Coba

- [ ] Recuperar el shader de hielo cristal (hoy no se usa)
- [ ] Distinguir el hielo de la grieta
- [ ] Mejorar agua, cielo e iluminación
- [ ] Música de fondo con licencia libre

### Stephanie

- [ ] Menú principal y selector de dificultad
- [ ] Selector de niveles
- [ ] Pantallas de victoria, derrota y pausa
- [ ] HUD y opciones
- [ ] Pruebas de todo el juego

### Por decidir en grupo

- Publicar en itch.io como descarga de Windows, o pasar a Compatibility para jugar en el navegador (Forward+ no exporta a web).

## Sonidos

Hay seis efectos de sonido (`golpe`, `volteo`, `grieta`, `rotura`, `salpicadura` y `estrella`). Los generó **Claude** (Anthropic) con código, sin grabaciones ni bancos de sonido. El script queda en el repo para volver a crearlos (hoy regenera cinco: `grieta.wav` no está incluido):

```bash
python3 herramientas/generar_sonidos.py
```

Este fue el pedido que se le hizo a Claude:

> Necesito los efectos de sonido para Hielo Fino, un puzzle 3D en Godot donde un bloque de hielo se voltea sobre casillas de nieve y hielo. Quiero cinco sonidos cortos, suaves y "family friendly": un golpe seco cuando el bloque aterriza, un soplido leve cuando se voltea, hielo que se quiebra en pedacitos cuando una casilla se rompe, una salpicadura con burbujitas cuando el bloque cae al agua, y un arpegio alegre cuando llega a la meta. Créalos con un script de Python que no necesite librerías extra, para poder regenerarlos cuando queramos.

Claude no es colaborador del repo ni sube commits: cada integrante sube su trabajo desde su propia cuenta.
