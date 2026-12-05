class_name Idioma
extends RefCounted

# TEXTOS DEL JUEGO EN INGLÉS Y ESPAÑOL. EL JUEGO EMPIEZA EN INGLÉS Y SE CAMBIA EN AJUSTES.
# EL IDIOMA ELEGIDO SE GUARDA EN user://ajustes.cfg (EL MISMO ARCHIVO DEL VOLUMEN)
# USO: Idioma.t("jugar")  ->  "Play" o "Jugar"

const RUTA := "user://ajustes.cfg"
const IDIOMAS := ["en", "es"]

static var codigo := ""

const TEXTOS := {
	# MENÚ
	"lema": ["A puzzle on ice that cracks", "Un puzzle de hielo que se rompe"],
	"jugar": ["Play", "Jugar"],
	"ajustes": ["Settings", "Ajustes"],
	"salir": ["Quit", "Salir"],
	"volver": ["Back", "Volver"],
	"elige_modo": ["Choose a mode", "Elige un modo"],
	"elige_nivel": ["Choose a level", "Elige un nivel"],
	"idioma": ["Language", "Idioma"],
	"nombre_idioma": ["English", "Español"],
	"musica": ["Music", "Música"],
	"efectos": ["Sounds", "Sonidos"],
	# MODOS
	"facil": ["Easy", "Fácil"],
	"intermedio": ["Medium", "Intermedio"],
	"dificil": ["Hard", "Difícil"],
	"reto": ["Challenge", "Reto"],
	"extension": ["Extension", "Extensión"],
	"troll": ["Troll", "Troll"],
	"pruebas": ["Ian's tests", "Pruebas Ian"],
	"desc_facil": ["Pure snow", "Pura nieve"],
	"desc_intermedio": ["Meet the ice", "Conoce el hielo"],
	"desc_dificil": ["Ice and cracks", "Hielo y grietas"],
	"desc_reto": ["Beat the clock", "Contra el reloj"],
	"desc_extension": ["Switches and bridges", "Interruptores y puentes"],
	"desc_troll": ["Traps everywhere", "Trampas por todos lados"],
	"desc_pruebas": ["New mechanics", "Mecánicas nuevas"],
	"mios": ["My levels", "Mis niveles"],
	"desc_mios": ["Build your own", "Crea los tuyos"],
	"editor": ["Test", "Prueba"],
	# MODO CREATIVO
	"creativo": ["Creative mode", "Modo creativo"],
	"ed_nombre": ["Level name", "Nombre del nivel"],
	"ed_nieve": ["Snow", "Nieve"],
	"ed_hielo": ["Ice (holds 2)", "Hielo (aguanta 2)"],
	"ed_grieta": ["Crack (holds 1)", "Grieta (aguanta 1)"],
	"ed_fragil": ["Fragile", "Frágil"],
	"ed_pared": ["Wall", "Pared"],
	"ed_resbaloso": ["Slippery", "Resbaloso"],
	"ed_brasa": ["Ember (shrinks)", "Brasa (encoge)"],
	"ed_escarcha": ["Frost (grows)", "Escarcha (crece)"],
	"ed_inicio": ["Start", "Inicio"],
	"ed_meta": ["Hole", "Hoyo"],
	"ed_borrar": ["Erase", "Borrar"],
	"ed_probar": ["Test", "Probar"],
	"ed_guardar": ["Save", "Guardar"],
	"ed_limpiar": ["Clear", "Limpiar"],
	"ed_hoyo": ["Hole size: %s", "El hoyo pide: %s"],
	"ed_cualquiera": ["any", "cualquiera"],
	"ed_ayuda": ["Left click paints, right click erases. Beat your level to save it", "Clic izquierdo pinta, clic derecho borra. Gana tu nivel para poder guardarlo"],
	"ed_falta": ["It needs exactly one start and one hole", "Hace falta exactamente un inicio y un hoyo"],
	"ed_ganado": ["Beaten in %d moves: ready to save", "Ganado en %d movimientos: ya se puede guardar"],
	"crear_nivel": ["Create level", "Crear nivel"],
	"borrar_nivel": ["Delete", "Borrar"],
	"desc_ajustes": ["Sound, screen, language", "Sonido, pantalla, idioma"],
	"mejor": ["best: %d moves, %d:%02d", "mejor: %d movimientos, %d:%02d"],
	"op_sacudida": ["Screen shake", "Sacudida de cámara"],
	"op_camara_lenta": ["Slow motion", "Cámara lenta"],
	"borrar_progreso": ["Reset progress", "Borrar progreso"],
	"borrar_seguro": ["Sure? Click again to erase", "¿Seguro? Otro clic lo borra todo"],
	"siguiente": ["Next level", "Siguiente nivel"],
	"reintentar": ["Retry", "Otra vez"],
	"menu": ["Menu", "Menú"],
	"resumen": ["%d moves   ·   %d:%02d", "%d movimientos   ·   %d:%02d"],
	"nuevo_record": ["★ NEW RECORD ★", "★ NUEVO RÉCORD ★"],
	"teclas": ["R  restart   ·   Esc  pause", "R  reiniciar   ·   Esc  pausa"],
	"color_bloque": ["Block metal", "Metal del bloque"],
	"pide_estrellas": ["needs ★ %d", "pide ★ %d"],
	"piel_acero": ["Steel", "Acero"],
	"piel_cobre": ["Copper", "Cobre"],
	"piel_titanio": ["Titanium", "Titanio"],
	"piel_oro": ["Gold", "Oro"],
	"piel_cromo": ["Chrome", "Cromo"],
	"piel_hierro": ["Black iron", "Hierro negro"],
	"copiar_codigo": ["Copy code", "Copiar código"],
	"importar_codigo": ["Import code", "Importar código"],
	"codigo_copiado": ["Code copied: paste it to a friend", "Código copiado: pégaselo a un amigo"],
	"codigo_malo": ["The clipboard has no valid level code", "En el portapapeles no hay un código de nivel válido"],
	"codigo_listo": ["Level imported!", "¡Nivel importado!"],
	"h_movimientos": ["moves", "movimientos"],
	"h_tiempo": ["TIME", "TIEMPO"],
	"h_restante": ["TIME LEFT", "QUEDA"],
	"h_mejor": ["best %d · %d:%02d", "mejor %d · %d:%02d"],
	"h_par": ["par %d", "par %d"],
	"h_reiniciar": ["restart", "reiniciar"],
	"h_pausa": ["pause", "pausa"],
	"sin_niveles": ["No levels yet. Create the first one!", "Todavía no hay niveles. ¡Crea el primero!"],
	# HUD
	"nivel_de": ["Level %d / %d", "Nivel %d / %d"],
	"volteos": ["Moves: %d   (par: %d)", "Volteos: %d   (par: %d)"],
	"te_caiste": ["You fell!\nPress R to restart", "¡Te caíste!\nPulsa R para reiniciar"],
	"atascado": ["Stuck!\nPress R to restart", "¡Atascado!\nPulsa R para reiniciar"],
	"sin_tiempo": ["Time's up!\nPress R to try again", "¡Se acabó el tiempo!\nPulsa R para reintentar"],
	"llevar_parado": ["Bring the block STANDING into the hole", "Lleva el bloque PARADO hasta el hoyo"],
	"contra_reloj": ["Beat the clock! You have %d:%02d", "¡Contra el reloj!  Tienes %d:%02d"],
	# PRUEBAS IAN
	"msg_derretir": ["Melt ALL the ice before going into the hole", "Derrite TODO el hielo antes de entrar al hoyo"],
	"msg_resbaloso": ["Shiny ice: you slide until something stops you", "Hielo brillante: resbalas hasta que algo te frene"],
	"msg_portal": ["Stand on a portal to come out through its pair", "Párate en un portal para salir por su pareja"],
	"msg_color": ["Paint the block to open the doors of that color", "Pinta el bloque para abrir las puertas de ese color"],
	"msg_interruptor": ["Step on the round switch to raise the bridge", "Pisa el interruptor redondo para subir el puente"],
	"msg_pesado": ["The cross switch only works with the block STANDING on it", "El interruptor de cruz solo funciona con el bloque PARADO encima"],
	"msg_tamano": ["Embers melt the block, frost makes it grow. The hole only takes the right size", "La brasa derrite el bloque y la escarcha lo hace crecer. El hoyo solo acepta el tamaño justo"],
	"tamano": ["Size: %d   ·   the hole needs: %d", "Tamaño: %d   ·   el hoyo pide: %d"],
	"no_cabe": ["Wrong size for the hole!", "¡Ese tamaño no entra en el hoyo!"],
	"controles": ["R restart   ·   F11 fullscreen", "R reiniciar   ·   F11 pantalla completa"],
	"pantalla": ["Fullscreen", "Pantalla completa"],
	"si": ["On", "Sí"],
	"no": ["Off", "No"],
	"faltan": ["Ice left: %d", "Hielo que falta: %d"],
	"ayuda_mover": ["Use W A S D or the arrows to flip the block", "Usa  W A S D  o las flechas para voltear el bloque"],
	"espacio_cubo": ["Space switches cube", "Espacio cambia de cubo"],
	"musica_vol": ["Music: %s    ( -  +  M )", "Música: %s    ( -  +  M )"],
	"silenciada": ["muted", "silenciada"],
	# VICTORIA Y PAUSA
	"lo_lograste": ["Level complete!", "¡Lo lograste!"],
	"pulsa_espacio": ["Press Space to continue", "Pulsa Espacio para seguir"],
	"pausa": ["Paused", "Pausa"],
	"continuar": ["Resume", "Continuar"],
	"reiniciar": ["Restart level", "Reiniciar nivel"],
	"menu_principal": ["Main menu", "Menú principal"],
	"esc_otra_vez": ["Esc again: main menu", "Esc otra vez: menú principal"],
}

# NOMBRES DE LOS NIVELES EN INGLÉS (EN LOS ARCHIVOS DE NIVELES ESTÁN EN ESPAÑOL)
const NIVELES_EN := {
	"Primeros pasos": "First steps", "Paso a paso": "Step by step", "Dando vueltas": "Going around",
	"El pasillo largo": "The long hall", "La esquina": "The corner",
	"El desvío": "The detour", "Tres islas": "Three islands", "Puente angosto": "Narrow bridge",
	"La gran curva": "The big bend", "Ida y vuelta": "There and back", "El muelle": "The pier",
	"Nieve fresca": "Fresh snow", "Doble pasillo": "Double hallway", "Escalones": "Steps",
	"El atajo": "The shortcut", "La bahía": "The bay", "La vuelta larga": "The long loop",
	"La península": "The peninsula", "El islote": "The islet", "Tierra firme": "Solid ground",
	"El zigzag": "Zigzag", "El cruce": "The crossing", "Ventisca": "Blizzard",
	"El faro": "The lighthouse", "Archipiélago": "Archipelago", "Paso lateral": "Side step",
	"La herradura": "The horseshoe", "Media luna": "Half moon", "La cumbre": "The summit",
	"Último copo": "Last snowflake",
	"Primer hielo": "First ice", "Camino que se gasta": "A path that wears out", "La primera grieta": "The first crack",
	"Elegir ruta": "Pick a route", "Sin red": "No safety net",
	"Pisa suave": "Tread lightly", "Escarcha": "Frost", "Lago helado": "Frozen lake",
	"Dos pasadas": "Two passes", "Patinaje": "Skating", "Charco congelado": "Frozen puddle",
	"Témpano": "Ice floe", "Puente de hielo": "Ice bridge", "Sin repetir": "No repeats",
	"Cuenta los pasos": "Count your steps", "Río congelado": "Frozen river", "Glaciar": "Glacier",
	"Brillo azul": "Blue shine", "Aliento frío": "Cold breath", "Camino de vidrio": "Glass path",
	"Escarcha doble": "Double frost", "El deshielo": "The thaw", "La orilla": "The shore",
	"Iceberg": "Iceberg", "Cristales": "Crystals", "Pista resbalosa": "Slippery track",
	"Invierno largo": "Long winter", "Bajo cero": "Below zero", "Ventanas de hielo": "Ice windows",
	"Última capa": "Last layer",
	"El centro": "The center", "Grietas por todos lados": "Cracks everywhere", "Un solo camino": "Only one way",
	"Grietas viejas": "Old cracks", "Mil grietas": "A thousand cracks",
	"Crujido": "Creak", "Telaraña": "Spiderweb", "Vidrio roto": "Broken glass",
	"Un solo intento": "One shot", "Fisuras": "Fissures", "Suelo frágil": "Fragile floor",
	"Paso en falso": "Misstep", "Grietas en cadena": "Chain of cracks",
	"Puente quebrado": "Broken bridge", "Mosaico": "Mosaic", "A la deriva": "Adrift",
	"El abismo": "The abyss", "Hielo gastado": "Worn ice", "Bajo presión": "Under pressure",
	"Agua negra": "Black water", "Cuarteado": "Cracked all over", "Tormenta": "Storm",
	"Polo norte": "North Pole", "Pasos contados": "Numbered steps", "La fractura": "The fracture",
	"Noche polar": "Polar night", "Sin margen": "No margin", "Rompehielos": "Icebreaker",
	"Todo o nada": "All or nothing", "El final": "The end",
	"Hielo viejo": "Old ice", "Dos caminos": "Two paths", "El rodeo": "The long way round",
	"Sin vuelta atrás": "No way back", "Última carrera": "Last run",
	"El primer interruptor": "The first switch", "Con todo el peso": "With all your weight",
	"Uno y luego otro": "One, then the other", "Dos mitades": "Two halves", "Todo junto": "All together",
	"Laberinto de hielo": "Ice maze",
	"Naranja": "Orange", "El falso atajo": "The fake shortcut", "Islas": "Islands",
	"El laberinto": "The maze", "La cruz": "The cross",
	"Derrite todo": "Melt it all", "Sin dejar rastro": "Leave no trace", "Hasta el último": "Every last one",
	"Primer resbalón": "First slip", "Choca y frena": "Bump to stop", "Pista de hielo": "Ice rink",
	"Del otro lado": "The other side", "Salto doble": "Double jump", "Tres portales": "Three portals",
	"Rojo pasa": "Red goes through", "Dos colores": "Two colors", "Pinta y pasa": "Paint and pass",
	"Derretido": "Melted", "Más largo": "Longer", "Peso pluma": "Featherweight", "Cambio de talla": "Shapeshifter",
	"Cuenta regresiva": "Countdown", "Contrarreloj": "Against the clock", "A toda prisa": "In a hurry",
	"Sin tiempo": "Out of time", "Último segundo": "Last second", "Reloj de arena": "Hourglass",
	"Prisa helada": "Frozen rush", "Carrera blanca": "White race", "Minuto final": "Final minute",
	"Tic tac": "Tick tock", "Sprint": "Sprint", "Vuelta rápida": "Fast lap", "Hora punta": "Rush hour",
	"Paso ligero": "Light step", "Récord": "Record", "Cronómetro": "Stopwatch",
	"Segundos contados": "Counted seconds", "Al límite": "On the edge", "Sin respiro": "No breather",
	"Meta volante": "Flying finish", "Relevos": "Relay", "Fotofinish": "Photo finish",
	"Tiempo extra": "Overtime", "Muerte súbita": "Sudden death", "La última vuelta": "The last lap",
	"Doble puente": "Double bridge", "El botón escondido": "The hidden button",
	"Paso cerrado": "Closed path", "Separados": "Apart", "Interruptor lejano": "Distant switch",
	"Peso justo": "Just the right weight", "Uno abre, otro pasa": "One opens, one crosses",
	"Cruce de puentes": "Bridge crossing", "Dos botones": "Two buttons",
	"La compuerta": "The floodgate", "Trabajo en equipo": "Teamwork", "Puente levadizo": "Drawbridge",
	"Circuito": "Circuit", "Por partes": "Piece by piece", "Cadena": "Chain",
	"Contrapeso": "Counterweight", "Cada uno por su lado": "Each on its own", "Palanca": "Lever",
	"Interruptor doble": "Double switch", "Reencuentro": "Reunion",
	"El desvío largo": "The long detour", "Abre y pasa": "Open and go",
	"Mitad y mitad": "Half and half", "Tres llaves": "Three keys",
	"No confíes": "Don't trust it", "Casi": "Almost", "Te lo advertí": "I warned you",
	"Suelo traicionero": "Treacherous floor", "Sonrisa falsa": "Fake smile", "La trampa": "The trap",
	"Sin salida": "Dead end", "Pisa con cuidado": "Watch your step", "Naranja amarga": "Bitter orange",
	"Engaño": "Deception", "Callejón": "Alley", "Error fatal": "Fatal error",
	"¿Seguro?": "Are you sure?", "Ni lo pienses": "Don't even think about it", "Paciencia": "Patience",
	"Laberinto naranja": "Orange maze", "Doble filo": "Double-edged", "Hielo mentiroso": "Lying ice",
	"Último error": "Last mistake", "Imposible": "Impossible", "Casi imposible": "Almost impossible",
	"Tú puedes": "You can do it", "Sin piedad": "No mercy", "El jefe final": "The final boss",
	"Ni una gota": "Not a drop", "Camino único": "Only way", "Deshielo total": "Total thaw",
	"Tierra quemada": "Scorched earth", "Todo se va": "Everything goes", "El gran deshielo": "The great thaw",
	"Patinazo": "Skid", "Sin frenos": "No brakes", "Curling": "Curling",
	"Billar helado": "Frozen pool", "Derrape": "Drift", "Pista olímpica": "Olympic rink",
	"Atajo morado": "Purple shortcut", "Ida sin vuelta": "One-way trip", "Puertas gemelas": "Twin doors",
	"Salto triple": "Triple jump", "Red de portales": "Portal network", "Agujero de gusano": "Wormhole",
	"Semáforo": "Traffic light", "Brocha gorda": "Broad brush", "Mezcla": "Mix",
	"Arcoíris": "Rainbow", "Tres pinturas": "Three paints", "Obra maestra": "Masterpiece",
	"Dieta": "Diet", "Estirón": "Growth spurt", "Talla única": "One size",
	"Frío y calor": "Hot and cold", "Metamorfosis": "Metamorphosis", "Tres tallas": "Three sizes",
}

static func t(clave: String) -> String:
	_cargar()
	if not TEXTOS.has(clave):
		return clave
	return TEXTOS[clave][IDIOMAS.find(codigo)]

static func nivel(nombre: String) -> String:
	_cargar()
	if codigo == "en":
		return NIVELES_EN.get(nombre, nombre)
	return nombre

# PASA AL SIGUIENTE IDIOMA Y LO GUARDA
static func cambiar() -> void:
	_cargar()
	codigo = IDIOMAS[(IDIOMAS.find(codigo) + 1) % IDIOMAS.size()]
	var cfg := ConfigFile.new()
	cfg.load(RUTA)   # SI NO EXISTE NO PASA NADA: SE CREA AL GUARDAR
	cfg.set_value("general", "idioma", codigo)
	cfg.save(RUTA)

static func _cargar() -> void:
	if codigo != "":
		return
	var cfg := ConfigFile.new()
	codigo = "en"
	if cfg.load(RUTA) == OK:
		codigo = str(cfg.get_value("general", "idioma", "en"))
	if not codigo in IDIOMAS:
		codigo = "en"
