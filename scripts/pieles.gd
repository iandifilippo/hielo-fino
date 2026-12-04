class_name Pieles
extends RefCounted

# COLORES DEL BLOQUE. SE VAN DESBLOQUEANDO CON LAS ESTRELLAS GANADAS EN TODO EL JUEGO.
# LA PIEL ELEGIDA SE GUARDA EN user://ajustes.cfg

const RUTA := "user://ajustes.cfg"
const PACKS := ["facil", "intermedio", "dificil", "reto", "extension", "troll", "pruebas"]

# CADA PIEL: SU NOMBRE (CLAVE DE idioma.gd), LAS ESTRELLAS QUE PIDE Y LOS DOS TONOS DEL HIELO
const LISTA := [
	{"id": "piel_hielo", "estrellas": 0, "claro": Color(0.5, 0.7, 0.92), "oscuro": Color(0.28, 0.5, 0.82)},
	{"id": "piel_menta", "estrellas": 30, "claro": Color(0.55, 0.92, 0.78), "oscuro": Color(0.2, 0.65, 0.55)},
	{"id": "piel_coral", "estrellas": 90, "claro": Color(1.0, 0.68, 0.6), "oscuro": Color(0.88, 0.4, 0.42)},
	{"id": "piel_oro", "estrellas": 180, "claro": Color(1.0, 0.88, 0.5), "oscuro": Color(0.9, 0.62, 0.2)},
	{"id": "piel_amatista", "estrellas": 300, "claro": Color(0.8, 0.65, 1.0), "oscuro": Color(0.5, 0.32, 0.85)},
	{"id": "piel_obsidiana", "estrellas": 450, "claro": Color(0.38, 0.42, 0.55), "oscuro": Color(0.12, 0.13, 0.22)},
]

static var _elegida := -1

static func elegida() -> int:
	if _elegida < 0:
		var cfg := ConfigFile.new()
		cfg.load(RUTA)
		_elegida = clampi(int(cfg.get_value("opciones", "piel", 0)), 0, LISTA.size() - 1)
		if not libre(_elegida):
			_elegida = 0   # POR SI SE BORRÓ EL PROGRESO
	return _elegida

static func elegir(i: int) -> void:
	if not libre(i):
		return
	_elegida = i
	var cfg := ConfigFile.new()
	cfg.load(RUTA)   # SE LEE ANTES PARA NO BORRAR LO DEMÁS
	cfg.set_value("opciones", "piel", i)
	cfg.save(RUTA)

static func libre(i: int) -> bool:
	return estrellas() >= int(LISTA[i]["estrellas"])

# TODAS LAS ESTRELLAS GANADAS EN LOS MODOS DEL JUEGO
static func estrellas() -> int:
	var suma := 0
	for pack in PACKS:
		suma += Progreso.total(pack, Niveles.lista_de(pack).size())
	return suma

# PINTA EL HIELO DEL BLOQUE CON LA PIEL ELEGIDA
static func aplicar(material: ShaderMaterial) -> void:
	if material == null:
		return
	var piel: Dictionary = LISTA[elegida()]
	material.set_shader_parameter("color_claro", piel["claro"])
	material.set_shader_parameter("color_oscuro", piel["oscuro"])
