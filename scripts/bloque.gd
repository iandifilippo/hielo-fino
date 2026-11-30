class_name Bloque
extends Node3D
 
# El bloque de hielo de 1 x 1 x 2. Parado ocupa 1 casilla, acostado ocupa 2.
# o = "S" parado, "X" acostado a lo largo de X, "Z" acostado a lo largo de Z.
# La malla (Malla) está en la escena bloque.tscn.
 
signal termino_volteo
signal aparecio
signal toco_agua(donde: Vector3)
signal se_hundio

const AGUA := -0.8           # ALTURA DEL AGUA (NODO Agua EN juego.tscn)
 
@export var duracion := 0.2   # segundos por volteo
 
var bx := 0
var bz := 0
var o := "S"
var moviendo := false
var _hundir: Tween
var _entrada: Tween
var _caida: Tween
var _rebote: Tween
var _salpico := false

func _ready() -> void:
	Casilla.al_tablero(self)
 
func colocar(x: int, z: int, ori: String) -> void:
	bx = x
	bz = z
	o = ori
	if _hundir and _hundir.is_valid():
		_hundir.kill()
	for tw in [_entrada, _caida, _rebote]:
		if tw and tw.is_valid():
			tw.kill()
	_forma(1.0)
	transform = transform_de(x, z, ori)
	visible = true
 
func celdas() -> Array[Vector2i]:
	return celdas_de(bx, bz, o)
 
static func celdas_de(x: int, z: int, ori: String) -> Array[Vector2i]:
	if ori == "S":
		return [Vector2i(x, z)]
	if ori == "X":
		return [Vector2i(x, z), Vector2i(x + 1, z)]
	return [Vector2i(x, z), Vector2i(x, z + 1)]
 
# A dónde queda el bloque si se voltea hacia dir (x a la derecha, y hacia la cámara)
static func siguiente(x: int, z: int, ori: String, dir: Vector2i) -> Array:
	if ori == "S":
		if dir.x == 1: return [x + 1, z, "X"]
		if dir.x == -1: return [x - 2, z, "X"]
		if dir.y == 1: return [x, z + 1, "Z"]
		return [x, z - 2, "Z"]
	if ori == "X":
		if dir.x == 1: return [x + 2, z, "S"]
		if dir.x == -1: return [x - 1, z, "S"]
		return [x, z + dir.y, "X"]
	# ori == "Z"
	if dir.y == 1: return [x, z + 2, "S"]
	if dir.y == -1: return [x, z - 1, "S"]
	return [x + dir.x, z, "Z"]
 
static func transform_de(x: int, z: int, ori: String) -> Transform3D:
	if ori == "S":
		return Transform3D(Basis(), Vector3(x + 0.5, 1.0, z + 0.5))
	if ori == "X":
		return Transform3D(Basis(Vector3(0, 0, 1), PI / 2), Vector3(x + 1.0, 0.5, z + 0.5))
	return Transform3D(Basis(Vector3(1, 0, 0), PI / 2), Vector3(x + 0.5, 0.5, z + 1.0))
 
func voltear(dir: Vector2i, nuevo: Array) -> void:
	moviendo = true
	var d3 := Vector3(dir.x, 0, dir.y)
	# El bloque gira sobre el borde de abajo que está hacia donde se mueve
	var centro := Vector3.ZERO
	for c in celdas():
		centro += Vector3(c.x + 0.5, 0, c.y + 0.5)
	centro /= celdas().size()
	var mitad := 0.5
	if (o == "X" and dir.x != 0) or (o == "Z" and dir.y != 0):
		mitad = 1.0
	var pivote := centro + d3 * mitad
	var eje := Vector3.UP.cross(d3)
	var inicio := transform
	var tw := create_tween()
	tw.tween_method(_rodar.bind(inicio, pivote, eje), 0.0, PI / 2, duracion)
	await tw.finished
	colocar(nuevo[0], nuevo[1], nuevo[2])
	moviendo = false
	termino_volteo.emit()
 
func _rodar(angulo: float, inicio: Transform3D, pivote: Vector3, eje: Vector3) -> void:
	var giro := Transform3D(Basis(eje, angulo), Vector3.ZERO)
	transform = Transform3D(Basis(), pivote) * giro * Transform3D(Basis(), -pivote) * inicio

# ---------- CAÍDA AL AGUA ----------
# TODA LA CAÍDA ES UNA SOLA ANIMACIÓN DE PRINCIPIO A FIN (SIN PARTES PEGADAS),
# ASÍ NO HAY SALTOS: GIRA SOBRE UN PUNTO Y A LA VEZ BAJA, EMPEZANDO Y TERMINANDO SUAVE

# MEDIO BLOQUE SIGUE SOBRE EL HIELO: SE VUELCA SOBRE ESE BORDE, RESBALA HACIA AFUERA Y SE HUNDE
# empuje: SI VENÍA RODANDO HACIA ESE LADO, ARRANCA YA EN MOVIMIENTO (NO DESDE QUIETO)
func volcar(pivote: Vector3, hacia: Vector3, empuje: float) -> void:
	_caer(pivote, Vector3.UP.cross(hacia), PI / 2 + 0.7, hacia * 1.0, 0.3, 0.8, empuje)

# NO HAY NADA DEBAJO: CAE DERECHO, LADEÁNDOSE UN POCO
func caer_recto(hacia: Vector3) -> void:
	_caer(position, Vector3.UP.cross(hacia), 0.5, Vector3.ZERO, 0.0, 0.7, 0.4)

# vuelta: CUÁNTO GIRA. resbala: CUÁNTO SE CORRE HACIA AFUERA. baja_desde: CUÁNDO EMPIEZA A BAJAR (0 A 1)
func _caer(pivote: Vector3, eje: Vector3, vuelta: float, resbala: Vector3, baja_desde: float, segundos: float, empuje: float) -> void:
	_salpico = false
	_caida = create_tween()
	_caida.tween_method(_paso_caida.bind(transform, pivote, eje.normalized(), vuelta, resbala, baja_desde, empuje), 0.0, 1.0, segundos)
	_caida.tween_callback(hide)
	_caida.tween_callback(se_hundio.emit)

# t VA DE 0 A 1. EL GIRO Y LA BAJADA SON COMO LA GRAVEDAD: VAN CADA VEZ MÁS RÁPIDO
# Y NUNCA FRENAN. CON empuje ARRANCAN CON ALGO DE VELOCIDAD, COMO SI SIGUIERA EL MOVIMIENTO ANTERIOR
func _paso_caida(t: float, inicio: Transform3D, pivote: Vector3, eje: Vector3, vuelta: float, resbala: Vector3, baja_desde: float, empuje: float) -> void:
	var angulo := vuelta * _acelerar(t, empuje)
	var b := clampf((t - baja_desde) / (1.0 - baja_desde), 0.0, 1.0)   # 0 HASTA QUE EMPIEZA A BAJAR
	var bajada := 3.2 * _acelerar(b, empuje)
	var corrida := resbala * b
	var giro := Transform3D(Basis(eje, angulo), Vector3.ZERO)
	transform = Transform3D(Basis(), pivote + corrida + Vector3(0, -bajada, 0)) * giro * Transform3D(Basis(), -pivote) * inicio
	# EL CHAPUZÓN SALE JUSTO CUANDO LA PARTE MÁS BAJA DEL BLOQUE TOCA EL AGUA
	if not _salpico and _punto_mas_bajo() < AGUA:
		_salpico = true
		toco_agua.emit(Vector3(position.x, AGUA + 0.05, position.z))

# DE 0 A 1 ACELERANDO. CON empuje = 0 ARRANCA QUIETO; CON MÁS, ARRANCA YA MOVIÉNDOSE
static func _acelerar(t: float, empuje: float) -> float:
	return empuje * t + (1.0 - empuje) * t * t

# EL BLOQUE MIDE 1 x 2 x 1 (EL LARGO VA EN SU EJE Y): SE SUMA CUÁNTO BAJA CADA LADO SEGÚN CÓMO ESTÉ GIRADO
func _punto_mas_bajo() -> float:
	return position.y - absf(basis.y.y) * 1.0 - absf(basis.x.y) * 0.5 - absf(basis.z.y) * 0.5
 
func hundir(profundidad: float, segundos: float) -> void:
	_hundir = create_tween()
	_hundir.tween_property(self, "position:y", position.y - profundidad, segundos)
	# AL TERMINAR SE ESCONDE, ASÍ NO SE MONTA SOBRE LA CASILLA
	_hundir.tween_callback(hide)

# CAE DEL CIELO AL EMPEZAR EL NIVEL: ARRANCA MUY ARRIBA, FUERA DE LA PANTALLA, Y ENTRA CAYENDO
# (NO APARECE DE LA NADA). BAJA ESTIRADO, SE APLASTA AL TOCAR EL HIELO Y REBOTA SUAVE
func aparecer(retraso: float) -> void:
	var abajo := position.y
	position.y = abajo + 6.0   # JUSTO ENCIMA DE LO QUE VE LA CÁMARA
	visible = false
	moviendo = true
	_forma(1.12)   # ESTIRADO MIENTRAS CAE
	_entrada = create_tween()
	_entrada.tween_interval(retraso)
	_entrada.tween_callback(show)
	_entrada.tween_property(self, "position:y", abajo, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_entrada.tween_callback(_al_aparecer)

func _al_aparecer() -> void:
	moviendo = false
	aparecio.emit()
	# AL TOCAR EL HIELO SE APLASTA RÁPIDO Y VUELVE A SU FORMA PASÁNDOSE UN POQUITO
	_rebote = create_tween()
	_rebote.tween_method(_forma, 1.12, 0.8, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_rebote.tween_method(_forma, 0.8, 1.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# alto = 1 ES LA FORMA NORMAL. SI SE ACHATA SE ENSANCHA (COMO GOMA)
# Y LA BASE SE QUEDA PEGADA AL PISO (EL BLOQUE PARADO MIDE 2: SU MITAD ES 1)
func _forma(alto: float) -> void:
	var m: Node3D = $Malla
	var ancho := 1.0 / sqrt(alto)
	m.scale = Vector3(ancho, alto, ancho)
	m.position = Vector3(0, alto - 1.0, 0)

# SE APLASTA UN POQUITO AL CAER
func aplastar() -> void:
	var m: Node3D = $Malla
	var tw := create_tween()
	tw.tween_property(m, "scale", Vector3(1.08, 0.9, 1.08), 0.06)
	tw.tween_property(m, "scale", Vector3.ONE, 0.12)
