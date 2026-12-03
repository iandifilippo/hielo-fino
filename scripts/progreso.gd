class_name Progreso
extends RefCounted

# ESTRELLAS GANADAS EN CADA NIVEL. SE GUARDAN EN user://progreso.cfg Y SE VEN EN LA SELECCIÓN DE NIVEL

const RUTA := "user://progreso.cfg"

static var _cfg: ConfigFile

# SE GUARDAN POR EL NOMBRE DEL NIVEL, NO POR SU NÚMERO: ASÍ NO SE PIERDEN NI SE CRUZAN
# CUANDO SE AGREGAN NIVELES O SE CAMBIA EL ORDEN. (LO GUARDADO ANTES POR NÚMERO SE SIGUE LEYENDO)
static func estrellas(pack: String, nivel: int) -> int:
	_cargar()
	var por_nombre := int(_cfg.get_value(pack, _nombre(pack, nivel), -1))
	if por_nombre >= 0:
		return por_nombre
	return int(_cfg.get_value(pack, str(nivel), 0))

static func _nombre(pack: String, nivel: int) -> String:
	var lista := Niveles.lista_de(pack)
	if nivel < 0 or nivel >= lista.size():
		return str(nivel)
	return str((lista[nivel] as Dictionary)["nombre"])

# SOLO SE GUARDA SI ES MEJOR QUE LO QUE YA TENÍA
static func guardar(pack: String, nivel: int, cuantas: int) -> void:
	_cargar()
	if cuantas > estrellas(pack, nivel):
		_cfg.set_value(pack, _nombre(pack, nivel), cuantas)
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
