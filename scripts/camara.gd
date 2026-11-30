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
	_fuerza = maxf(_fuerza, fuerza)

func _process(delta: float) -> void:
	if _fuerza <= 0.001:
		h_offset = 0.0
		v_offset = 0.0
		return
	h_offset = randf_range(-_fuerza, _fuerza)
	v_offset = randf_range(-_fuerza, _fuerza)
	_fuerza = move_toward(_fuerza, 0.0, delta * 0.4)
