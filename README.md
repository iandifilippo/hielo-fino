# hielo-fino

Juego de puzzle en Godot 4: lleva el bloque de hielo **parado** hasta el hoyo naranja sin que el hielo se rompa bajo tus pies.

## Cómo se juega

- El bloque mide 1 × 1 × 2 y avanza **volteándose**: parado ocupa una casilla, acostado ocupa dos.
- Ganas cuando el bloque entra **parado** al hoyo naranja.
- Si alguna parte del bloque queda sobre el agua, te caes.
- **Nieve:** nunca se rompe. **Hielo:** aguanta dos aterrizajes. **Grieta:** aguanta uno. Las casillas se rompen cuando el bloque se va de ellas.
- **Paredes:** no se pueden atravesar (solo en Extensión).
- Terminar en el par o menos da ★★★.

## Controles

| Tecla | Acción |
|---|---|
| W A S D | Voltear el bloque (según hacia dónde mira la cámara) |
| ← → | Girar la cámara |
| Z | Deshacer |
| R | Reiniciar el nivel |
| Espacio / Enter | Siguiente nivel |
| Esc | Volver al menú |

## Modos

- **Fácil:** 5 niveles de pura nieve.
- **Intermedio:** 5 niveles que van presentando el hielo y las grietas, con nieve donde apoyarse.
- **Difícil:** 5 niveles con hielo y grietas.
- **Reto:** 5 niveles contra el reloj.
- **Extensión:** por ahora 1 nivel con paredes que tapan la vista; gira la cámara para ver el camino.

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

- [ ] Interruptor suave y pesado, con puentes
- [ ] Teletransporte
- [ ] Bloque que se divide en dos
- [ ] Niveles de Extensión 2 a 5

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
- Si deshacer con Z debe restar también el volteo.

## Sonidos

Hay seis efectos de sonido (`golpe`, `volteo`, `grieta`, `rotura`, `salpicadura` y `estrella`). Los generó **Claude** (Anthropic) con código, sin grabaciones ni bancos de sonido. El script queda en el repo para volver a crearlos (hoy regenera cinco: `grieta.wav` no está incluido):

```bash
python3 herramientas/generar_sonidos.py
```

Este fue el pedido que se le hizo a Claude:

> Necesito los efectos de sonido para Hielo Fino, un puzzle 3D en Godot donde un bloque de hielo se voltea sobre casillas de nieve y hielo. Quiero cinco sonidos cortos, suaves y "family friendly": un golpe seco cuando el bloque aterriza, un soplido leve cuando se voltea, hielo que se quiebra en pedacitos cuando una casilla se rompe, una salpicadura con burbujitas cuando el bloque cae al agua, y un arpegio alegre cuando llega a la meta. Créalos con un script de Python que no necesite librerías extra, para poder regenerarlos cuando queramos.

Claude no es colaborador del repo ni sube commits: cada integrante sube su trabajo desde su propia cuenta.
