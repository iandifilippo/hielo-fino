class_name Opciones
extends RefCounted

# OPCIONES DE SÍ O NO QUE EL JUGADOR CAMBIA EN AJUSTES. SE GUARDAN EN user://ajustes.cfg
# (EL MISMO ARCHIVO DEL VOLUMEN, EL IDIOMA Y LA PANTALLA)

const RUTA := "user://ajustes.cfg"
const POR_DEFECTO := {"sacudida": true, "camara_lenta": true}

static var _valores := {}

static func activa(nombre: String) -> bool:
	_cargar()
	return bool(_valores.get(nombre, POR_DEFECTO.get(nombre, true)))

static func alternar(nombre: String) -> void:
	_valores[nombre] = not activa(nombre)
	var cfg := ConfigFile.new()
	cfg.load(RUTA)   # SE LEE ANTES PARA NO BORRAR LO DEMÁS
	cfg.set_value("opciones", nombre, _valores[nombre])
	cfg.save(RUTA)

static func _cargar() -> void:
	if not _valores.is_empty():
		return
	var cfg := ConfigFile.new()
	cfg.load(RUTA)
	for nombre in POR_DEFECTO:
		_valores[nombre] = bool(cfg.get_value("opciones", nombre, POR_DEFECTO[nombre]))
