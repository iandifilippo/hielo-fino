class_name CamaraJuego
extends Camera3D

# CÁMARA FIJA, COMO EN BLOXORZ: NO GIRA NI HACE ZOOM.
# TODOS LOS NIVELES SE VEN DEL MISMO TAMAÑO: SE ENCUADRA UN TABLERO DE REFERENCIA
# DE 17 x 10 CASILLAS. SI UN NIVEL ES MÁS GRANDE, SE ALEJA LO JUSTO PARA QUE QUEPA.
# LO ÚNICO QUE SE MUEVE ES LA SACUDIDA DE LOS GOLPES.

const ANCHO_REF := 17.0
const ALTO_REF := 10.0
const MARGEN := 0.5                          # CASILLAS DE AIRE ALREDEDOR DEL TABLERO
const DIRECCION := Vector3(0.0, 0.75, 0.55)  # DESDE DÓNDE MIRA (ARRIBA Y AL FRENTE)

var centro := Vector3.ZERO
var _ancho := ANCHO_REF
var _alto := ALTO_REF
var _fuerza := 0.0
var _base := Vector3.ZERO     # DÓNDE QUEDA LA CÁMARA SIN ASOMARSE
var _mira := Vector3.ZERO     # CUÁNTO SE ASOMA HACIA UNA CAÍDA (0 = NADA)
var _mira_puesta := Vector3.ZERO
var _acerca := 0.0            # CUÁNTO SE ACERCA A LO QUE MIRA (0 = NADA, 1 = ENCIMA)
var _acerca_puesta := 0.0
var _asomo: Tween

func _ready() -> void:
	# SI CAMBIA EL TAMAÑO DE LA VENTANA SE VUELVE A ENCUADRAR
	get_viewport().size_changed.connect(_ubicar)

# APUNTA AL CENTRO DEL TABLERO
func enfocar(c: Vector3, ancho: float, alto: float) -> void:
	centro = c
	_ancho = maxf(ancho, ANCHO_REF)
	_alto = maxf(alto, ALTO_REF)
	_ubicar()

func _ubicar() -> void:
	var atras := DIRECCION.normalized()
	position = centro + atras
	look_at(centro)
	position = centro + atras * _distancia()
	_base = position
	# AL ENCUADRAR UN NIVEL NUEVO DEJA DE ASOMARSE
	if _asomo and _asomo.is_valid():
		_asomo.kill()
	_mira = Vector3.ZERO
	_mira_puesta = Vector3.ZERO
	_acerca = 0.0
	_acerca_puesta = 0.0

# ZOOM SUAVE HACIA UN PUNTO (DONDE CAYÓ EL BLOQUE, DONDE SE TRABÓ O LA META AL GANAR):
# LA CÁMARA GIRA A MIRARLO Y SE LE ACERCA. fuerza = 1 ES EL ZOOM DE LA MUERTE; MENOS ES MÁS DISCRETO
func asomarse(punto: Vector3, fuerza := 1.0) -> void:
	var destino := (punto - centro) * 0.6 * fuerza
	if _asomo and _asomo.is_valid():
		_asomo.kill()
	_asomo = create_tween().set_parallel()
	_asomo.tween_property(self, "_mira", destino, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_asomo.tween_property(self, "_acerca", 0.42 * fuerza, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

# LA DISTANCIA MÁS CORTA A LA QUE CABEN LAS CUATRO ESQUINAS (Y EL BLOQUE PARADO)
func _distancia() -> float:
	var tam := get_viewport().get_visible_rect().size
	var ty := tan(deg_to_rad(fov) / 2.0)
	var tx := ty * tam.x / maxf(tam.y, 1.0)
	var b := basis
	var d := 0.0
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			for alto in [0.0, 2.0]:
				var p := Vector3(sx * (_ancho / 2.0 + MARGEN), alto, sz * (_alto / 2.0 + MARGEN))
				var q := Vector3(p.dot(b.x), p.dot(b.y), p.dot(b.z))
				d = maxf(d, maxf(absf(q.x) / tx, absf(q.y) / ty) + q.z)
	return d

func sacudir(fuerza: float) -> void:
	if not Opciones.activa("sacudida"):
		return
	_fuerza = maxf(_fuerza, fuerza)

func _process(delta: float) -> void:
	if _mira != _mira_puesta or _acerca != _acerca_puesta:
		_mira_puesta = _mira
		_acerca_puesta = _acerca
		var objetivo := centro + _mira
		position = _base.lerp(objetivo, _acerca)
		look_at(objetivo)
	if _fuerza <= 0.001:
		h_offset = 0.0
		v_offset = 0.0
		return
	h_offset = randf_range(-_fuerza, _fuerza)
	v_offset = randf_range(-_fuerza, _fuerza)
	_fuerza = move_toward(_fuerza, 0.0, delta * 0.4)
