class_name CicloDia
extends RefCounted

# CICLO DE DÍA: LA LUZ VA PASANDO POR NOCHE, AMANECER ROSADO, MAÑANA AZUL, TARDE, ATARDECER ROSA Y CREPÚSCULO.
# LA HORA ES ESTÁTICA: SIGUE CORRIENDO AL CAMBIAR DE NIVEL Y DE MENÚ A JUEGO.
# LA USAN ambiente.gd (CIELO, LUZ, AGUA, NIEBLA) Y menu.gd (FONDO).
# PARA CAMBIAR LOS COLORES SOLO SE TOCA LA LISTA CLAVES.

const DURACION := 360.0        # SEGUNDOS QUE DURA UN DÍA COMPLETO
static var hora := 0.55        # 0.0 = NOCHE, 0.25 = SALE EL SOL, 0.5 = MEDIODÍA, 0.75 = SE PONE. EMPIEZA EN LA TARDE

# CADA CLAVE ES UN MOMENTO DEL DÍA. ENTRE DOS CLAVES SE MEZCLA SOLO. LA ÚLTIMA REPITE LA PRIMERA
const CLAVES := [
	{"t": 0.00,   # NOCHE
		"arriba": Color(0.015, 0.03, 0.09), "horizonte": Color(0.07, 0.13, 0.26),
		"sol": Color(0.4, 0.5, 0.9), "fuerza_sol": 0.0,
		"nubes": Color(0.18, 0.24, 0.45), "fuerza_nubes": 0.18,
		"luz": Color(0.6, 0.7, 1.0), "energia_luz": 0.3,
		"ambiente": Color(0.45, 0.55, 0.8), "energia_ambiente": 0.42,
		"estrellas": 1.0, "luna": 1.0},
	{"t": 0.22,   # AMANECER ROSADO
		"arriba": Color(0.2, 0.22, 0.5), "horizonte": Color(0.82, 0.5, 0.62),
		"sol": Color(1.0, 0.65, 0.55), "fuerza_sol": 0.8,
		"nubes": Color(0.95, 0.6, 0.72), "fuerza_nubes": 0.55,
		"luz": Color(1.0, 0.76, 0.72), "energia_luz": 0.55,
		"ambiente": Color(0.62, 0.58, 0.8), "energia_ambiente": 0.5,
		"estrellas": 0.1, "luna": 0.0},
	{"t": 0.40,   # MAÑANA AZUL
		"arriba": Color(0.28, 0.4, 0.76), "horizonte": Color(0.5, 0.6, 0.85),
		"sol": Color(1.0, 0.95, 0.85), "fuerza_sol": 0.5,
		"nubes": Color(0.9, 0.86, 0.97), "fuerza_nubes": 0.4,
		"luz": Color(1.0, 0.97, 0.93), "energia_luz": 0.7,
		"ambiente": Color(0.66, 0.74, 0.9), "energia_ambiente": 0.5,
		"estrellas": 0.0, "luna": 0.0},
	{"t": 0.58,   # TARDE
		"arriba": Color(0.28, 0.33, 0.7), "horizonte": Color(0.72, 0.58, 0.76),
		"sol": Color(1.0, 0.8, 0.6), "fuerza_sol": 0.7,
		"nubes": Color(0.95, 0.7, 0.8), "fuerza_nubes": 0.5,
		"luz": Color(1.0, 0.86, 0.78), "energia_luz": 0.65,
		"ambiente": Color(0.64, 0.6, 0.82), "energia_ambiente": 0.5,
		"estrellas": 0.0, "luna": 0.0},
	{"t": 0.72,   # ATARDECER ROSA
		"arriba": Color(0.26, 0.22, 0.58), "horizonte": Color(0.9, 0.46, 0.6),
		"sol": Color(1.0, 0.55, 0.4), "fuerza_sol": 1.0,
		"nubes": Color(1.0, 0.55, 0.68), "fuerza_nubes": 0.65,
		"luz": Color(1.0, 0.68, 0.66), "energia_luz": 0.55,
		"ambiente": Color(0.58, 0.5, 0.76), "energia_ambiente": 0.5,
		"estrellas": 0.0, "luna": 0.0},
	{"t": 0.82,   # CREPÚSCULO VIOLETA
		"arriba": Color(0.12, 0.11, 0.36), "horizonte": Color(0.4, 0.28, 0.58),
		"sol": Color(0.8, 0.4, 0.6), "fuerza_sol": 0.3,
		"nubes": Color(0.55, 0.38, 0.72), "fuerza_nubes": 0.4,
		"luz": Color(0.72, 0.62, 0.96), "energia_luz": 0.38,
		"ambiente": Color(0.48, 0.48, 0.78), "energia_ambiente": 0.44,
		"estrellas": 0.5, "luna": 0.5},
	{"t": 1.00,   # NOCHE OTRA VEZ
		"arriba": Color(0.015, 0.03, 0.09), "horizonte": Color(0.07, 0.13, 0.26),
		"sol": Color(0.4, 0.5, 0.9), "fuerza_sol": 0.0,
		"nubes": Color(0.18, 0.24, 0.45), "fuerza_nubes": 0.18,
		"luz": Color(0.6, 0.7, 1.0), "energia_luz": 0.3,
		"ambiente": Color(0.45, 0.55, 0.8), "energia_ambiente": 0.42,
		"estrellas": 1.0, "luna": 1.0},
]

static func avanzar(delta: float) -> void:
	hora = fposmod(hora + delta / DURACION, 1.0)

# TODOS LOS COLORES Y VALORES DE ESTE MOMENTO, MEZCLADOS ENTRE LAS DOS CLAVES MÁS CERCANAS
static func estado() -> Dictionary:
	var a: Dictionary = CLAVES[0]
	var b: Dictionary = CLAVES[CLAVES.size() - 1]
	for i in CLAVES.size() - 1:
		if hora >= float(CLAVES[i]["t"]) and hora <= float(CLAVES[i + 1]["t"]):
			a = CLAVES[i]
			b = CLAVES[i + 1]
			break
	var k := inverse_lerp(float(a["t"]), float(b["t"]), hora)
	k = k * k * (3.0 - 2.0 * k)
	var r := {}
	for clave in a:
		if clave == "t":
			continue
		r[clave] = lerp(a[clave], b[clave], k)
	return r

# HACIA DÓNDE ESTÁ EL SOL (LA CÁMARA MIRA HACIA -Z, ASÍ QUE SALE POR LA DERECHA Y SE PONE POR LA IZQUIERDA)
static func direccion_sol() -> Vector3:
	var a := (hora - 0.25) * TAU
	return Vector3(cos(a), sin(a) * 0.8, -0.55).normalized()
