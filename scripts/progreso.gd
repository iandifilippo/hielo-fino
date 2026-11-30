class_name Progreso
extends RefCounted

# ESTRELLAS GANADAS EN CADA NIVEL. SE GUARDAN EN user://progreso.cfg Y SE VEN EN LA SELECCIÓN DE NIVEL

const RUTA := "user://progreso.cfg"

static var _cfg: ConfigFile

static func estrellas(pack: String, nivel: int) -> int:
	_cargar()
	return int(_cfg.get_value(pack, str(nivel), 0))

# SOLO SE GUARDA SI ES MEJOR QUE LO QUE YA TENÍA
static func guardar(pack: String, nivel: int, cuantas: int) -> void:
	_cargar()
	if cuantas > estrellas(pack, nivel):
		_cfg.set_value(pack, str(nivel), cuantas)
		_cfg.save(RUTA)

static func total(pack: String, cantidad: int) -> int:
	var suma := 0
	for i in cantidad:
		suma += estrellas(pack, i)
	return suma

static func _cargar() -> void:
	if _cfg != null:
		return
	_cfg = ConfigFile.new()
	_cfg.load(RUTA)
