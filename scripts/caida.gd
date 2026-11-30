class_name Caida
extends RefCounted

# CAÍDA CON FÍSICA SENCILLA, COMO EN BLOXORZ:
# 1. SI QUEDA APOYADO EN UN BORDE, SE VUELCA SOBRE ÉL Y LA GRAVEDAD LO HACE GIRAR CADA VEZ MÁS RÁPIDO
# 2. CUANDO YA PASÓ EL BORDE, SE SUELTA Y VUELA CON EL IMPULSO QUE TRAÍA, SIGUIENDO EL GIRO
# 3. AL ENTRAR AL AGUA FRENA DE GOLPE Y SE HUNDE DESPACIO
# EL DUEÑO (BLOQUE O CUBO) LLAMA paso() CADA FRAME HASTA QUE DEVUELVE false

const GRAVEDAD := 22.0
const AGUA := -0.8
const TIEMPO_EN_AGUA := 0.7

var cuerpo: Node3D
var medio: Vector3            # MITAD DEL TAMAÑO DEL CUERPO EN SUS EJES (EL BLOQUE: 0.5, 1, 0.5)
var pivote := Vector3.ZERO
var volcando := false
var eje := Vector3.FORWARD    # ALREDEDOR DE QUÉ GIRA
var giro := 0.0               # VELOCIDAD DE GIRO EN RADIANES POR SEGUNDO
var vel := Vector3.ZERO       # VELOCIDAD CUANDO YA VA EN EL AIRE
var al_tocar_agua: Callable
var _en_agua := false
var _t_agua := 0.0

func _init(c: Node3D, mitad: Vector3) -> void:
	cuerpo = c
	medio = mitad

# SE VUELCA SOBRE UN BORDE. giro_inicial: CON CUÁNTA VELOCIDAD ARRANCA (SI VENÍA RODANDO, MÁS)
func desde_borde(punto: Vector3, hacia: Vector3, giro_inicial: float) -> void:
	volcando = true
	pivote = punto
	eje = Vector3.UP.cross(hacia).normalized()
	giro = giro_inicial

# NO HAY NADA DEBAJO: SALE YA EN EL AIRE CON EL IMPULSO QUE TRAÍA
func en_el_aire(hacia: Vector3, velocidad: float, giro_inicial: float) -> void:
	volcando = false
	vel = hacia * velocidad
	if hacia.length() > 0.01:
		eje = Vector3.UP.cross(hacia).normalized()
	giro = giro_inicial

func paso(delta: float) -> bool:
	if volcando:
		_volcar(delta)
	else:
		_volar(delta)
	if not _en_agua and _punto_mas_bajo() < AGUA:
		_en_agua = true
		if al_tocar_agua.is_valid():
			al_tocar_agua.call(Vector3(cuerpo.position.x, AGUA + 0.05, cuerpo.position.z))
	if _en_agua:
		_t_agua += delta
	return _t_agua < TIEMPO_EN_AGUA

# GIRA SOBRE EL BORDE. LA GRAVEDAD EMPUJA MÁS MIENTRAS MÁS INCLINADO ESTÁ (COMO UN PALO QUE SE CAE)
func _volcar(delta: float) -> void:
	var r := cuerpo.position - pivote
	var empuje := r.cross(Vector3(0, -GRAVEDAD, 0)).dot(eje)
	giro += empuje / (4.0 / 3.0 * r.length_squared()) * delta
	_girar_alrededor(pivote, giro * delta)
	# CUANDO EL CENTRO YA BAJÓ HASTA EL BORDE, SE SUELTA: SALE CON LA VELOCIDAD QUE LLEVABA EL GIRO
	r = cuerpo.position - pivote
	if r.y <= 0.0:
		volcando = false
		# SOLO SE QUEDA CON PARTE DE ESA VELOCIDAD: SI NO, PARECE QUE EL BLOQUE SALTA LEJOS DEL BORDE
		vel = (eje * giro).cross(r) * 0.5
		giro *= 0.7

# EN EL AIRE: CAE CON GRAVEDAD Y SIGUE GIRANDO. EN EL AGUA EL GIRO Y LA VELOCIDAD SE FRENAN
func _volar(delta: float) -> void:
	if _en_agua:
		var freno := exp(-7.0 * delta)
		vel.x *= freno
		vel.z *= freno
		vel.y = lerpf(-1.5, vel.y, freno)
		giro *= exp(-5.0 * delta)
	else:
		vel.y -= GRAVEDAD * delta
	cuerpo.position += vel * delta
	_girar_alrededor(cuerpo.position, giro * delta)

func _girar_alrededor(punto: Vector3, angulo: float) -> void:
	var b := Basis(eje, angulo)
	cuerpo.position = punto + b * (cuerpo.position - punto)
	cuerpo.basis = (b * cuerpo.basis).orthonormalized()

# CUÁNTO BAJA LA PARTE MÁS BAJA DEL CUERPO SEGÚN CÓMO ESTÉ GIRADO
func _punto_mas_bajo() -> float:
	var b := cuerpo.basis
	return cuerpo.position.y - absf(b.x.y) * medio.x - absf(b.y.y) * medio.y - absf(b.z.y) * medio.z
