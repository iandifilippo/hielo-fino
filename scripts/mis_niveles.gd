class_name MisNiveles
extends RefCounted

# LOS NIVELES QUE CREA EL JUGADOR EN EL MODO CREATIVO. SE GUARDAN EN user://mis_niveles.json.
# TAMBIÉN GUARDA EL BORRADOR QUE SE ESTÁ EDITANDO, PARA QUE NO SE PIERDA AL IR A PROBARLO

const RUTA := "user://mis_niveles.json"
const COLUMNAS := 14
const FILAS := 9

static var _lista: Array = []
static var _cargado := false

# EL BORRADOR DEL EDITOR
static var celdas := {}           # Vector2i -> LETRA
static var nombre := ""
static var meta_largo := 0        # 0 = EL HOYO ACEPTA CUALQUIER TAMAÑO
static var ganado := 0            # EN CUÁNTOS MOVIMIENTOS LO GANÓ SU AUTOR (0 = TODAVÍA NO)

static func lista() -> Array:
	_cargar()
	return _lista

static func agregar(nivel: Dictionary) -> void:
	_cargar()
	# DOS NIVELES NO PUEDEN LLAMARSE IGUAL (EL PROGRESO SE GUARDA POR NOMBRE)
	var base: String = nivel["nombre"]
	var n := 2
	while _existe(nivel["nombre"]):
		nivel["nombre"] = "%s %d" % [base, n]
		n += 1
	_lista.append(nivel)
	_guardar()

static func borrar(i: int) -> void:
	_cargar()
	if i >= 0 and i < _lista.size():
		_lista.remove_at(i)
		_guardar()

static func _existe(cual: String) -> bool:
	for n in _lista:
		if n["nombre"] == cual:
			return true
	return false

# EL BORRADOR CONVERTIDO EN UN NIVEL QUE EL JUEGO PUEDE CARGAR (RECORTADO A LO QUE TIENE CASILLAS)
static func nivel_borrador() -> Dictionary:
	var min_x := COLUMNAS
	var min_z := FILAS
	var max_x := -1
	var max_z := -1
	for c in celdas:
		min_x = mini(min_x, c.x)
		max_x = maxi(max_x, c.x)
		min_z = mini(min_z, c.y)
		max_z = maxi(max_z, c.y)
	var filas: Array = []
	for z in range(min_z, max_z + 1):
		var fila := ""
		for x in range(min_x, max_x + 1):
			fila += str(celdas.get(Vector2i(x, z), "."))
		filas.append(fila)
	var nivel := {"nombre": nombre if nombre != "" else "Sin nombre", "par": ganado if ganado > 0 else 99, "filas": filas}   # 99 MIENTRAS NADIE LO HAYA GANADO
	if meta_largo > 0:
		nivel["meta_largo"] = meta_largo
	return nivel

static func cuenta(letra: String) -> int:
	var n := 0
	for c in celdas:
		if celdas[c] == letra:
			n += 1
	return n

static func limpiar_borrador() -> void:
	celdas.clear()
	nombre = ""
	meta_largo = 0
	ganado = 0

# UN NIVEL LEÍDO DE UN ARCHIVO O DE UN CÓDIGO SE REVISA ANTES DE ACEPTARLO. DEVUELVE {} SI NO SIRVE
static func revisar(dato: Variant) -> Dictionary:
	if typeof(dato) != TYPE_DICTIONARY:
		return {}
	var d: Dictionary = dato
	if typeof(d.get("nombre")) != TYPE_STRING or typeof(d.get("filas")) != TYPE_ARRAY:
		return {}
	var filas: Array = d["filas"]
	if filas.is_empty() or filas.size() > FILAS:
		return {}
	var inicios := 0
	var metas := 0
	var ancho := -1
	var limpias: Array = []
	for f in filas:
		if typeof(f) != TYPE_STRING:
			return {}
		var fila: String = f
		if ancho == -1:
			ancho = fila.length()
		if fila.length() != ancho or ancho == 0 or ancho > COLUMNAS:
			return {}
		for letra in fila:
			if not ".NHGFPRDEIM".contains(letra):
				return {}
		inicios += fila.count("I")
		metas += fila.count("M")
		limpias.append(fila)
	if inicios != 1 or metas != 1:
		return {}
	var nivel := {"nombre": String(d["nombre"]).substr(0, 24), "par": maxi(1, int(d.get("par", 1))), "filas": limpias}
	var pide := int(d.get("meta_largo", 0))
	if pide >= 1 and pide <= 3:
		nivel["meta_largo"] = pide
	return nivel

# ---------- CÓDIGOS PARA COMPARTIR ----------

const MARCA := "THINICE1:"   # TODOS LOS CÓDIGOS EMPIEZAN ASÍ; EL 1 ES LA VERSIÓN DEL FORMATO

# EL NIVEL CONVERTIDO EN UN TEXTO CORTO QUE SE PUEDE PEGAR EN UN CHAT
static func codigo(i: int) -> String:
	_cargar()
	if i < 0 or i >= _lista.size():
		return ""
	return MARCA + Marshalls.utf8_to_base64(JSON.stringify(_lista[i]))

# LEE UN CÓDIGO Y AGREGA EL NIVEL. DEVUELVE false SI EL TEXTO NO ES UN CÓDIGO O EL NIVEL NO SIRVE
static func importar(texto: String) -> bool:
	texto = texto.strip_edges()
	if not texto.begins_with(MARCA):
		return false
	var lector := JSON.new()
	if lector.parse(Marshalls.base64_to_utf8(texto.trim_prefix(MARCA))) != OK:
		return false
	var nivel := revisar(lector.data)   # LO QUE VIENE DE AFUERA SIEMPRE SE REVISA
	if nivel.is_empty():
		return false
	agregar(nivel)
	return true

static func _cargar() -> void:
	if _cargado:
		return
	_cargado = true
	if not FileAccess.file_exists(RUTA):
		return
	var texto := FileAccess.get_file_as_string(RUTA)
	var datos: Variant = JSON.parse_string(texto)
	if typeof(datos) != TYPE_ARRAY:
		return
	for d in datos:
		var nivel := revisar(d)
		if not nivel.is_empty():
			_lista.append(nivel)

static func _guardar() -> void:
	var archivo := FileAccess.open(RUTA, FileAccess.WRITE)
	if archivo:
		archivo.store_string(JSON.stringify(_lista, "\t"))
