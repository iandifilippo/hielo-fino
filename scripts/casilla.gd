class_name Casilla
extends Node3D
 
# Una casilla del tablero: nieve, hielo, hielo agrietado o hoyo meta.
# La malla (Malla) y las grietas (Grieta) están en la escena casilla.tscn.
# Los tres materiales se escogen en el Inspector.
# EXTENSIÓN: O INTERRUPTOR SUAVE, X INTERRUPTOR PESADO, B PUENTE, T PARTE EL BLOQUE EN DOS
# A PUENTE QUE EMPIEZA ABIERTO (EL INTERRUPTOR LO PUEDE HUNDIR)
# F FRÁGIL (NARANJA): AGUANTA EL BLOQUE ACOSTADO, PERO SI SE PARA ENCIMA SE DESPLOMA
 
@export var mat_nieve: Material
@export var mat_hielo: Material
@export var mat_meta: Material
@export var mat_pared: Material
 
var tipo := "N"
var golpes := 0          # cuántas veces ha aterrizado el bloque encima
var roto := false
var abierto := true      # SOLO PARA PUENTES (B): EMPIEZAN CERRADOS
var _y := 0.0            # ALTURA NORMAL DE LA CASILLA
var _adorno: Node3D      # EL DIBUJO DE ENCIMA (INTERRUPTOR O PARTIDOR)
 
@onready var malla: MeshInstance3D = $Malla
@onready var grieta: Node3D = $Grieta
var _latido: Tween
 
func configurar(t: String) -> void:
	tipo = t
	_y = position.y
	if tipo == "B" or tipo == "A":
		_hacer_puente()
		abierto = tipo == "A"
	elif tipo == "O" or tipo == "X" or tipo == "T":
		malla.material_override = mat_nieve
		_hacer_adorno()
	if tipo == "F":
		_hacer_fragil()
	elif tipo == "M":
		_latir()
	elif tipo == "H" or tipo == "G":
		malla.material_override = mat_hielo
	elif tipo == "B" or tipo == "A" or tipo == "O" or tipo == "X" or tipo == "T":
		pass   # YA SE ARMARON ARRIBA
	elif tipo == "P":
		# PARED ALTA QUE NO SE PUEDE PASAR
		var alta := BoxMesh.new()
		alta.size = Vector3(0.96, 1.6, 0.96)
		malla.mesh = alta
		malla.position.y = 0.65
		malla.material_override = mat_pared
	else:
		malla.material_override = mat_nieve
	actualizar()
	Casilla.al_tablero(self)
 
func capacidad() -> int:
	if tipo == "H":
		return 2
	if tipo == "G":
		return 1
	return 999   # nieve, inicio y meta no se rompen
 
# Le quedan aterrizajes antes de romperse
func restantes() -> int:
	return capacidad() - golpes
 
func aterrizar() -> void:
	golpes += 1
	actualizar()
 
# Se llama cuando el bloque se va de esta casilla
func al_salir() -> void:
	if golpes >= capacidad():
		roto = true
		actualizar()
 
# EL BLOQUE SE PUEDE PARAR ENCIMA: NO ESTÁ ROTA Y, SI ES PUENTE, ESTÁ ABIERTO
func sostiene() -> bool:
	return not roto and abierto

func actualizar() -> void:
	visible = not roto and abierto
	# Grietas negras cuando solo le queda 1 aterrizaje
	grieta.visible = (tipo == "H" or tipo == "G") and restantes() == 1

# TIEMBLA MEDIO SEGUNDO PARA AVISAR QUE SE VA A ROMPER
func temblar() -> void:
	var tw := create_tween()
	for i in 10:
		tw.tween_property(malla, "position:x", randf_range(-0.04, 0.04), 0.045)
	tw.tween_property(malla, "position:x", 0.0, 0.05)

# SUBE DESDE EL AGUA AL EMPEZAR EL NIVEL
func entrar(retraso: float) -> void:
	var destino := position.y
	position.y = destino - 1.5
	var tw := create_tween()
	tw.tween_interval(retraso)
	tw.tween_property(self, "position:y", destino, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# LA META BRILLA Y LATE PARA QUE EL OJO SE VAYA A ELLA.
# LATE EL BRILLO DEL MATERIAL, SIN LUZ EXTRA: UNA OmniLight3D EN COMPATIBILITY BAJA MUCHO LOS FPS
func _latir() -> void:
	var m := mat_meta.duplicate() as StandardMaterial3D
	malla.material_override = m
	_latido = create_tween().set_loops()
	_latido.tween_property(m, "emission_energy_multiplier", 0.9, 0.7).set_trans(Tween.TRANS_SINE)
	_latido.tween_property(m, "emission_energy_multiplier", 0.2, 0.7).set_trans(Tween.TRANS_SINE)

# LA META SE PONE VERDE AL GANAR
func celebrar() -> void:
	var verde := StandardMaterial3D.new()
	verde.albedo_color = Color(0.3, 0.85, 0.4)
	verde.emission_enabled = true
	verde.emission = Color(0.2, 0.9, 0.35)
	verde.emission_energy_multiplier = 0.5
	if _latido:
		_latido.kill()
	malla.material_override = verde
	_fijar(verde)

# ---------- EXTENSIÓN ----------

# FRÁGIL: NIEVE NARANJA
func _hacer_fragil() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.98, 0.58, 0.32)
	mat.roughness = 0.7
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.5, 0.2)
	mat.emission_energy_multiplier = 0.25
	malla.material_override = mat

# LA FRÁGIL SE VA AL AGUA CON EL BLOQUE ENCIMA
func desplomar() -> void:
	roto = true
	var tw := create_tween()
	tw.tween_property(self, "position:y", _y - 3.2, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(hide)

# PUENTE: TABLAS MÁS OSCURAS. EMPIEZA CERRADO (ESCONDIDO BAJO EL AGUA)
func _hacer_puente() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.58, 0.68, 0.86)
	mat.roughness = 0.8
	mat.emission_enabled = true
	mat.emission = mat.albedo_color
	mat.emission_energy_multiplier = 0.2
	malla.material_override = mat
	# DOS RANURAS PARA QUE SE VEA COMO TABLAS
	for x in [-0.16, 0.16]:
		var ranura := MeshInstance3D.new()
		var caja := BoxMesh.new()
		caja.size = Vector3(0.03, 0.02, 0.9)
		ranura.mesh = caja
		var oscuro := StandardMaterial3D.new()
		oscuro.albedo_color = Color(0.3, 0.36, 0.48)
		ranura.material_override = oscuro
		ranura.position = Vector3(x, 0.16, 0)
		add_child(ranura)
	abierto = false

# EL DIBUJO DE ENCIMA: O = DISCO REDONDO, X = CRUZ, T = DOS CUADRITOS (EL BLOQUE PARTIDO)
func _hacer_adorno() -> void:
	_adorno = Node3D.new()
	_adorno.position.y = 0.17
	add_child(_adorno)
	var mat := StandardMaterial3D.new()
	mat.emission_enabled = true
	if tipo == "O":
		mat.albedo_color = Color(0.55, 0.62, 0.72)
		mat.emission = Color(0.4, 0.6, 0.9)
		var disco := CylinderMesh.new()
		disco.top_radius = 0.28
		disco.bottom_radius = 0.31
		disco.height = 0.05
		_pieza(disco, mat, Vector3.ZERO, 0.0)
	elif tipo == "X":
		mat.albedo_color = Color(0.5, 0.56, 0.66)
		mat.emission = Color(0.9, 0.5, 0.3)
		var barra := BoxMesh.new()
		barra.size = Vector3(0.66, 0.05, 0.16)
		_pieza(barra, mat, Vector3.ZERO, PI / 4)
		_pieza(barra, mat, Vector3.ZERO, -PI / 4)
	else:
		mat.albedo_color = Color(0.62, 0.48, 0.9)
		mat.emission = Color(0.55, 0.35, 0.95)
		var cuadro := BoxMesh.new()
		cuadro.size = Vector3(0.26, 0.05, 0.26)
		_pieza(cuadro, mat, Vector3(-0.17, 0, 0), 0.0)
		_pieza(cuadro, mat, Vector3(0.17, 0, 0), 0.0)
	mat.emission_energy_multiplier = 0.15

func _pieza(malla_pieza: Mesh, mat: Material, donde: Vector3, giro: float) -> void:
	var m := MeshInstance3D.new()
	m.mesh = malla_pieza
	m.material_override = mat
	m.position = donde
	m.rotation.y = giro
	_adorno.add_child(m)

# EL INTERRUPTOR SE HUNDE UN POQUITO Y BRILLA AL PISARLO
func pulsar() -> void:
	if _adorno == null:
		return
	var mat := (_adorno.get_child(0) as MeshInstance3D).material_override as StandardMaterial3D
	var tw := create_tween()
	tw.tween_property(_adorno, "position:y", 0.13, 0.06)
	tw.parallel().tween_property(mat, "emission_energy_multiplier", 1.2, 0.06)
	tw.tween_property(_adorno, "position:y", 0.17, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(mat, "emission_energy_multiplier", 0.15, 0.5)

# EL PUENTE SUBE DEL AGUA AL ABRIRSE Y SE HUNDE AL CERRARSE
func poner_abierto(valor: bool) -> void:
	if (tipo != "B" and tipo != "A") or abierto == valor:
		return
	abierto = valor
	var tw := create_tween()
	if abierto:
		position.y = _y - 1.2
		visible = true
		tw.tween_property(self, "position:y", _y, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		tw.tween_property(self, "position:y", _y - 1.2, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(hide)

# ---------- LUZ PROPIA DEL TABLERO ----------

# LAS CASILLAS, EL BLOQUE Y LOS CUBOS VAN EN LA CAPA 2. AHÍ SOLO LLEGA LA LUZ FIJA DEL TABLERO (ambiente.gd),
# SIN EL COLOR DEL CICLO DE DÍA, SIN NIEBLA Y SIN LA LUZ DEL CIELO. ASÍ EL NIVEL SE VE IGUAL A CUALQUIER HORA
# Y EL CIELO Y EL AGUA SIGUEN CAMBIANDO DE COLOR
const CAPA_TABLERO := 2

static func al_tablero(nodo: Node) -> void:
	if nodo is VisualInstance3D:
		(nodo as VisualInstance3D).layers = CAPA_TABLERO
	if nodo is MeshInstance3D:
		var m := nodo as MeshInstance3D
		_fijar(m.material_override)
		if m.mesh:
			for i in m.mesh.get_surface_count():
				_fijar(m.mesh.surface_get_material(i))
	for hijo in nodo.get_children():
		al_tablero(hijo)

static func _fijar(mat: Material) -> void:
	if mat is BaseMaterial3D:
		mat.set("disable_fog", true)
		mat.set("disable_ambient_light", true)
