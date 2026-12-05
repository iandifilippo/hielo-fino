# Thin Ice

Juego de puzzle en Godot 4, en inglés y español: lleva el bloque de acero **parado** hasta el agujero del hielo sin que el hielo delgado se rompa bajo su peso.

## Cómo se juega

- El bloque mide 1 × 1 × 2 y avanza **volteándose**: parado ocupa una casilla, acostado ocupa dos.
- Ganas cuando el bloque entra **parado** al agujero del hielo (el del filo que brilla).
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
| F11 | Pantalla completa |
| Espacio | Cambiar de cubo (bloque partido) / siguiente nivel |
| Enter | Siguiente nivel |
| Esc | Pausa (Esc otra vez: menú principal) |

## Modos

- **Fácil:** 30 niveles de pura nieve.
- **Intermedio:** 30 niveles que van presentando el hielo y, más adelante, unas pocas grietas, con nieve donde apoyarse.
- **Difícil:** 30 niveles con hielo y grietas.
- En Fácil, Intermedio y Difícil los niveles van de más fácil a más difícil.
- Los interruptores y los puentes ya salen en esos tres modos (sin el partidor): en Fácil desde el nivel 15, en Intermedio desde el 6 y en Difícil desde el 4, solo en algunos niveles.
- **Reto:** 30 niveles contra el reloj.
- **Extensión:** 30 niveles con interruptores, puentes, el partidor y paredes. En los del partidor los dos cubos tienen que ayudarse.
- En el menú se elige el modo y luego el nivel; cada nivel muestra las estrellas ganadas. En **Settings / Ajustes** se cambia el idioma y el volumen.
- **Troll:** 30 niveles muy difíciles con casillas frágiles, interruptores de una sola vía y trampas.
- **Pruebas Ian:** 46 niveles para probar mecánicas nuevas: derretir todo el hielo, hielo resbaloso, portales, puertas de color y el bloque que cambia de tamaño (la brasa lo derrite, la escarcha lo hace crecer y el hoyo pide un tamaño).

## Renderizador y web

El proyecto usa el renderizador **Compatibility** (OpenGL), que es el que funciona al exportar a web. Todo lo nuevo se probó pensando en eso: shaders sin texturas, partículas de CPU y nada de SSAO, SSR ni niebla volumétrica. Si alguien mete un shader pesado, hay que probarlo con Compatibility antes de subirlo.

## Estética: acero sobre hielo delgado

La idea del juego en una imagen: **un bloque de acero macizo avanzando de noche sobre placas de hielo que flotan en agua negra, bajo una aurora.** El bloque pesa; el hielo apenas aguanta. Todo el aspecto sale de ahí.

- **El bloque** es una pieza de acero con las aristas biseladas, cepillado a lo largo, más claro donde roza y con una línea grabada que brilla en cada punta (`materiales/metal.gdshader`). No se deforma al caer: se asienta. Los metales se desbloquean con estrellas (acero, cobre, titanio, oro, cromo y hierro negro).
- **Las placas** son losas biseladas (`scripts/bisel.gd`): nieve compacta arriba con destellos que cambian con el ángulo, cantos de hielo que se oscurecen hacia abajo y grietas de verdad cuando les queda un golpe (`materiales/losa.gdshader`).
- **La meta** es un agujero en el hielo con agua negra adentro y un filo de luz del color de la aurora.
- **La noche**: cielo con estrellas, vía láctea y dos cortinas de aurora (`materiales/cielo.gdshader`); agua oscura que refleja la aurora a lo lejos (`materiales/agua.gdshader`); una luz suave en el agua debajo del tablero, como si el hielo la dejara pasar. Cada modo tiene su aurora (`scripts/ambiente.gd`).
- **La interfaz** casi no tiene cajas: texto blanco con sombra suave sobre el juego, Unbounded para títulos y números y Sora para el resto. El menú tiene de fondo la misma noche en 3D con una isla y el bloque (`scripts/vitrina.gd`).
- Cada modo es una región de una expedición polar y sus niveles se llaman según el lugar: **la costa** (Fácil), **el lago** (Intermedio), **la fractura** (Difícil), **la tormenta** (Reto), **la estación** (Extensión), **el espejismo** (Troll) y **el laboratorio** (Pruebas Ian).

Todo es shader y geometría hecha en código: no hay texturas descargadas. Funciona con el renderizador Compatibility.

## Referencias

Videos en inglés (2025-2026) que usamos para la estética, la interfaz y la sensación del juego. Las texturas no salen de ningún pack: todo se hizo con shaders siguiendo estas técnicas.

**Luz y ambiente**
- [How to Make Your Godot 4 Scenes Look Better – WorldEnvironment and Lighting Guide (Godot 4.6)](https://www.youtube.com/watch?v=JpqmxcFoAtU)
- [Godot Baked LightMaps – Make Your Scenes Beautiful (Godot 4.6)](https://www.youtube.com/watch?v=P8gaK8O6VFg)
- [Make your game look nicer using LUTs in Godot 4](https://www.youtube.com/watch?v=I-MPiZ7lvcE)

**Cielo y aurora**
- [Godot Night Sky Shader – cielo nocturno hecho solo con matemática](https://www.youtube.com/watch?v=y-gjOMfRH2o)
- [Godot shader: Aurora Borealis (Godot 4.3)](https://www.youtube.com/watch?v=hkaKiDbJWhA)

**Agua y hielo**
- [Stylized Animated Water in Godot Tutorial – ithappy](https://www.youtube.com/watch?v=8NxaIVT3J5s)
- [How to make Super Mario Sunshine style water shader in Godot](https://www.youtube.com/watch?v=U20foZ_axG4)
- [Godot Realistic Water Shader](https://www.youtube.com/watch?v=Ohu2SQ18Ogk)
- [Godot Ice VFX](https://www.youtube.com/watch?v=JO__tSVVjuE)

**Interfaz**
- [How to Make Your Games UI Look 10x Better (temas en Godot)](https://www.youtube.com/watch?v=5ek3e423sHw)
- [Stop Using Default UI Theme in Godot](https://www.youtube.com/watch?v=gcWyeOdkrD8)
- [Godot UI, theming and layout: getting started with modular UI](https://www.youtube.com/watch?v=zIQGKe5DC_Q)
- [Your Godot UI Is Boring. Fix It in ONE Line](https://www.youtube.com/watch?v=uQNBTToA_LI)

**Sensación de juego**
- [Your Game is a Lemon – JUICE IT! (GodotCon Boston 2026)](https://www.youtube.com/watch?v=HbO2A83m2A4)
- [Godot 4.6 Tweens: Adding Juice to Your Game](https://www.youtube.com/watch?v=V7wv01CJ41c)
- [Make Your Godot Game 10x Better by Adding Game Juice](https://www.youtube.com/watch?v=Y1AzjkE49xs)

**Páginas de assets**
- [Free 3D Scenes For Download! (Poly Haven Collections)](https://www.youtube.com/watch?v=l02bpbSMeNs)
- [Free Godot game kits from Kenney.nl y otros assets gratis](https://www.youtube.com/watch?v=grJ8niZpGI8)

### Créditos

- Letras: [Unbounded](https://github.com/googlefonts/unbounded) y [Sora](https://github.com/sora-xor/sora-font), licencia SIL Open Font License (`fuentes/OFL-*.txt`). Las estrellas usan un pedacito de DejaVu Sans (`fuentes/LICENCIA-DejaVu.txt`).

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
- [x] Subir los cambios y fusionarlos en `main` (desbloquea a Ian y Stephanie)
- [x] Pitch
- [ ] Página de itch.io
- [x] Reto, Extensión y Troll con 30 niveles cada uno, con el par verificado
- [ ] Probar los niveles nuevos jugándolos
- [x] Códigos para compartir niveles de Mis niveles
- [x] Nombres nuevos de los niveles, una región por modo
- [x] Referencias en video en el README

### Ian

- [x] Interruptor suave y pesado, con puentes
- [x] Bloque que se divide en dos (partidor T)
- [x] Niveles de Extensión (6 en total)
- [x] Cámara fija para todos los niveles
- [x] Casilla frágil, puente abierto e interruptores que solo abren o solo cierran
- [x] Niveles Troll (6 en total)
- [x] Fácil, Intermedio y Difícil con 30 niveles cada uno, con el par verificado
- [x] Pack Pruebas Ian: derretir todo, hielo resbaloso, portales y colores
- [ ] Probar el pack Pruebas Ian jugándolo
- [x] Interruptores y puentes en Fácil, Intermedio y Difícil
- [x] Mando, pantalla completa y progreso guardado por nombre de nivel
- [x] El bloque cambia de tamaño (brasa y escarcha)
- [x] Caída con física, hielo que flota, zoom de la muerte y aviso de Atascado
- [x] Modo creativo: editor de niveles y pack Mis niveles
- [x] Mejor marca por nivel (movimientos y tiempo)
- [x] Estética nueva: bloque de acero, placas biseladas, noche polar con aurora
- [x] HUD sin cajas, menú con fondo 3D y letras nuevas

### Coba

- [ ] Recuperar el shader de hielo cristal (hoy no se usa)
- [x] Distinguir el hielo de la grieta
- [x] Mejorar agua, cielo e iluminación
- [x] Música de fondo con licencia libre
- [x] Cielo de un color distinto en cada modo
- [x] Colores del bloque que se desbloquean con estrellas

### Stephanie

- [x] Menú principal y selector de dificultad
- [x] Selector de niveles
- [x] Pantallas de victoria y pausa
- [x] Pantalla de derrota con botones
- [x] Menú que cabe en cualquier ventana, con un color por modo
- [x] Victoria con mejor marca y aviso de récord
- [x] HUD y opciones (idioma y volumen)
- [ ] Pruebas de todo el juego

### Por decidir en grupo

- ~~Publicar en itch.io como descarga de Windows o para jugar en el navegador~~ Decidido: el juego usa Compatibility, así que se publica para jugar en el navegador.

## Sonidos

Hay seis efectos de sonido (`golpe`, `volteo`, `grieta`, `rotura`, `salpicadura` y `estrella`). Los generó **Claude** (Anthropic) con código, sin grabaciones ni bancos de sonido. El script queda en el repo para volver a crearlos (hoy regenera cinco: `grieta.wav` no está incluido):

```bash
python3 herramientas/generar_sonidos.py
```

Este fue el pedido que se le hizo a Claude:

> Necesito los efectos de sonido para Thin Ice, un puzzle 3D en Godot donde un bloque de hielo se voltea sobre casillas de nieve y hielo. Quiero cinco sonidos cortos, suaves y "family friendly": un golpe seco cuando el bloque aterriza, un soplido leve cuando se voltea, hielo que se quiebra en pedacitos cuando una casilla se rompe, una salpicadura con burbujitas cuando el bloque cae al agua, y un arpegio alegre cuando llega a la meta. Créalos con un script de Python que no necesite librerías extra, para poder regenerarlos cuando queramos.

Claude no es colaborador del repo ni sube commits: cada integrante sube su trabajo desde su propia cuenta.
