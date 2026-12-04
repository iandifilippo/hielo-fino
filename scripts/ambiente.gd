class_name Ambiente
extends Node3D

# AMBIENTE DEL JUEGO: NIEVE SUAVE Y CICLO DE DÍA (CIELO, LUZ, AGUA Y NIEBLA CAMBIAN DE COLOR DESPACIO).
# TOMA LOS NODOS WorldEnvironment, Luz Y Agua DE juego.tscn, ASÍ NO HAY QUE TOCAR juego.gd.
# TODO USA SHADERS SIN TEXTURAS Y PARTÍCULAS DE CPU: FUNCIONA EN EL RENDERIZADOR COMPATIBILITY (WEB).
# TRUCO: MANTENER PULSADA LA TECLA T ACELERA EL DÍA PARA VER TODOS LOS COLORES.

@export var cantidad := 110
@export var altura := 7.0     # DESDE QUÉ ALTURA CAEN LOS COPOS
@export var radio := 14.0     # CUÁNTO SE EXTIENDE LA NIEVE ALREDEDOR DEL TABLERO

var _nieve: CPUParticles3D
var _camara: CamaraJuego
var _entorno: Environment
var _cielo: ShaderMaterial
var _luz: DirectionalLight3D
var _agua: ShaderMaterial
var _espera := 0.0

func _ready() -> void:
	var padre := get_parent()
	_camara = padre.get_node_or_null("Camara") as CamaraJuego
	var mundo := padre.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if mundo and mundo.environment:
		_entorno = mundo.environment
		if _entorno.sky:
			_cielo = _entorno.sky.sky_material as ShaderMaterial
			# EL CIELO CAMBIA DE COLOR TODO EL TIEMPO: EN MODO "CALIDAD" GODOT LO RECALCULA ENTERO
			# CADA VEZ Y EL JUEGO DA TIRONES. EN MODO INCREMENTAL LO HACE DE A POCO ENTRE VARIOS FRAMES
			_entorno.sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	_luz = padre.get_node_or_null("Luz") as DirectionalLight3D
	var malla := padre.get_node_or_null("Agua") as MeshInstance3D
	if malla and malla.mesh is PlaneMesh:
		_agua = (malla.mesh as PlaneMesh).material as ShaderMaterial
	_crear_luces_tablero()
	_crear_nieve()
	_aplicar_ciclo()
	_seguir()

func _process(delta: float) -> void:
	var rapido := 40.0 if Input.is_key_pressed(KEY_T) else 1.0
	CicloDia.avanzar(delta * rapido)
	# LOS COLORES CAMBIAN MUY DESPACIO: BASTA CON ACTUALIZARLOS DOS VECES POR SEGUNDO
	_espera -= delta
	if _espera <= 0.0:
		_espera = 0.5   # EL CAMBIO ES TAN LENTO QUE MEDIO SEGUNDO NO SE NOTA
		_aplicar_ciclo()
	_seguir()

# ---------- CICLO DE DÍA ----------

func _aplicar_ciclo() -> void:
	var e := CicloDia.estado(Niveles.pack)   # CON EL TINTE DEL MODO QUE SE ESTÁ JUGANDO
	var sol := CicloDia.direccion_sol()
	if _cielo:
		_cielo.set_shader_parameter("color_arriba", e["arriba"])
		_cielo.set_shader_parameter("color_horizonte", e["horizonte"])
		_cielo.set_shader_parameter("color_sol", e["sol"])
		_cielo.set_shader_parameter("color_nubes", e["nubes"])
		_cielo.set_shader_parameter("direccion_sol", sol)
		_cielo.set_shader_parameter("fuerza_sol", e["fuerza_sol"])
		_cielo.set_shader_parameter("fuerza_nubes", e["fuerza_nubes"])
		_cielo.set_shader_parameter("estrellas", e["estrellas"])
		_cielo.set_shader_parameter("fuerza_luna", e["luna"])
	if _entorno:
		_entorno.ambient_light_color = e["ambiente"]
		_entorno.ambient_light_energy = e["energia_ambiente"]
		# LA NIEBLA TIENE EL COLOR DEL HORIZONTE: EL AGUA LEJANA SE FUNDE CON EL CIELO
		_entorno.fog_light_color = e["horizonte"]
	if _luz:
		# DE DÍA ALUMBRA EL SOL, DE NOCHE LA LUNA (EL LADO CONTRARIO). AL CRUZAR EL HORIZONTE
		# LA LUZ BAJA UN POCO (NUNCA A MENOS DEL 70 %) PARA QUE EL CAMBIO NO SE NOTE
		var fuente := sol if sol.y >= 0.0 else -sol
		fuente.y = maxf(fuente.y, 0.25)    # NUNCA TAN RASANTE QUE OSCUREZCA LAS CASILLAS
		fuente = fuente.normalized()
		_luz.basis = Basis.looking_at(-fuente, Vector3.UP)
		_luz.light_color = e["luz"]
		_luz.light_energy = float(e["energia_luz"]) * lerpf(0.7, 1.0, smoothstep(0.0, 0.08, absf(sol.y)))
	if _agua:
		_agua.set_shader_parameter("color_cielo", e["horizonte"])
		_agua.set_shader_parameter("color_luz", e["luz"])

# ---------- LUZ DEL TABLERO ----------

# LA LUZ DEL CICLO SOLO ALUMBRA EL AGUA (CAPA 1). EL TABLERO (CAPA 2) TIENE DOS LUCES BLANCAS QUE NO CAMBIAN:
# UNA PRINCIPAL CASI DESDE ARRIBA CON SOMBRA, COMO EN BLOXORZ, Y UNA DE RELLENO SUAVE PARA QUE LOS LADOS NO QUEDEN NEGROS.
# LA CARA DE ARRIBA QUEDA BLANCA Y LOS LADOS MÁS OSCUROS: ASÍ SE VE LA LÍNEA ENTRE CADA CASILLA
func _crear_luces_tablero() -> void:
	if _luz:
		_luz.light_cull_mask = 1
		_luz.shadow_enabled = false
	var principal := DirectionalLight3D.new()
	principal.light_color = Color(1.0, 0.98, 0.95)
	principal.light_energy = 0.9
	principal.light_cull_mask = Casilla.CAPA_TABLERO
	principal.shadow_enabled = true
	principal.shadow_opacity = 0.55
	principal.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	principal.directional_shadow_max_distance = 40.0
	add_child(principal)
	principal.basis = Basis.looking_at(-Vector3(-0.35, 1.0, 0.2).normalized(), Vector3.UP)
	var relleno := DirectionalLight3D.new()
	relleno.light_color = Color(0.9, 0.94, 1.0)
	relleno.light_energy = 0.3
	relleno.light_cull_mask = Casilla.CAPA_TABLERO
	add_child(relleno)
	relleno.basis = Basis.looking_at(-Vector3(0.5, 0.5, 0.7).normalized(), Vector3.UP)

# ---------- NIEVE ----------

func _crear_nieve() -> void:
	# COPO REDONDO Y BLANDO: UN CUADRITO CON UN DEGRADADO RADIAL
	var degradado := Gradient.new()
	degradado.set_color(0, Color(1, 1, 1, 1))
	degradado.set_color(1, Color(1, 1, 1, 0))
	var textura := GradientTexture2D.new()
	textura.gradient = degradado
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(1.0, 0.5)
	textura.width = 32
	textura.height = 32

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.albedo_texture = textura
	mat.albedo_color = Color(1, 1, 1, 0.7)

	var cuadro := QuadMesh.new()
	cuadro.size = Vector2(0.13, 0.13)
	cuadro.material = mat

	_nieve = CPUParticles3D.new()
	_nieve.amount = cantidad
	_nieve.lifetime = 10.0
	_nieve.preprocess = 10.0           # EMPIEZA YA LLENO DE COPOS
	_nieve.local_coords = false
	_nieve.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_nieve.emission_box_extents = Vector3(radio, 0.2, radio)
	_nieve.direction = Vector3(0.1, -1.0, 0.05)
	_nieve.spread = 8.0
	_nieve.initial_velocity_min = 0.5
	_nieve.initial_velocity_max = 0.9
	_nieve.gravity = Vector3(0.12, -0.05, 0.05)   # UNA BRISA LEVE
	_nieve.scale_amount_min = 0.5
	_nieve.scale_amount_max = 1.3
	_nieve.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_nieve.mesh = cuadro
	add_child(_nieve)

func _seguir() -> void:
	if _camara == null or _nieve == null:
		return
	_nieve.global_position = _camara.centro + Vector3(0, altura, 0)
