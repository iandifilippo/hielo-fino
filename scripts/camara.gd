class_name CamaraJuego
extends Camera3D

# CÁMARA DEL JUEGO: GIRA CON ← → Y SE SACUDE EN LOS GOLPES

@export var velocidad_giro := 1.8      # RADIANES POR SEGUNDO
@export var zoom_inicial := 0.5        # 0.5 = LA VISTA CERCANA
@export var distancia_minima := 8.0    # NUNCA MÁS CERCA QUE ESTO (EN METROS)

var centro := Vector3.ZERO
var lejos := 8.0
var angulo := 0.0
var zoom := 1.0
var _fuerza := 0.0

# APUNTA AL CENTRO DEL TABLERO Y VUELVE A LA VISTA DE FRENTE
func enfocar(c: Vector3, tam: float) -> void:
	centro = c
	lejos = tam
	angulo = 0.0
	zoom = zoom_inicial
	_ubicar()

func _ubicar() -> void:
	var d := Vector3(0, lejos * 0.75 + 3.0, lejos * 0.55 + 3.0) * zoom
	# EN TABLEROS PEQUEÑOS NO SE PEGA AL BLOQUE
	if d.length() < distancia_minima:
		d = d.normalized() * distancia_minima
	position = centro + d.rotated(Vector3.UP, angulo)
	look_at(centro)

# CUÁNTOS CUARTOS DE VUELTA LLEVA (0 A 3), PARA QUE W SIEMPRE SEA "ADELANTE"
func cuartos() -> int:
	return posmod(roundi(angulo / (PI / 2.0)), 4)

func sacudir(fuerza: float) -> void:
	_fuerza = maxf(_fuerza, fuerza)

func _process(delta: float) -> void:
	# ← → GIRAN ALREDEDOR DEL TABLERO
	var giro := 0.0
	if Input.is_key_pressed(KEY_LEFT):
		giro -= 1.0
	if Input.is_key_pressed(KEY_RIGHT):
		giro += 1.0
	if giro != 0.0:
		angulo += giro * velocidad_giro * delta
		_ubicar()

	# SACUDIDA
	if _fuerza <= 0.001:
		h_offset = 0.0
		v_offset = 0.0
		return
	h_offset = randf_range(-_fuerza, _fuerza)
	v_offset = randf_range(-_fuerza, _fuerza)
	_fuerza = move_toward(_fuerza, 0.0, delta * 0.4)
