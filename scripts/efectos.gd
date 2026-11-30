class_name Efectos
extends RefCounted

# EFECTOS VISUALES QUE SE CREAN Y SE BORRAN SOLOS.
# LAS MALLAS SE HACEN UNA SOLA VEZ Y SE REUSAN: ASÍ NO SE TRABA CADA VEZ QUE SALEN

static var _gota: SphereMesh
static var _trozo: BoxMesh
static var _aro: PlaneMesh
static var _mat_agua: StandardMaterial3D
static var _curva: Curve

# ---------- CHAPUZÓN ----------

# CUANDO ALGO CAE AL AGUA: UNA COLUMNA DE GOTAS, GOTITAS DE LADO Y UNA ONDA
# pos ES EL PUNTO DONDE TOCA EL AGUA
static func salpicadura(padre: Node3D, pos: Vector3) -> void:
	_gotas(padre, pos, 36, 3.5, 5.5, 14.0, 1.0)   # COLUMNA: SUBEN CASI DERECHO
	_gotas(padre, pos, 22, 1.5, 2.8, 65.0, 0.7)   # GOTITAS QUE SALEN DE LADO
	onda(padre, pos)

static func _gotas(padre: Node3D, pos: Vector3, cantidad: int, vel_min: float, vel_max: float, abertura: float, tam: float) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.amount = cantidad
	p.lifetime = 0.75
	p.explosiveness = 0.95
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.25
	p.direction = Vector3.UP
	p.spread = abertura
	p.initial_velocity_min = vel_min
	p.initial_velocity_max = vel_max
	p.gravity = Vector3(0, -14.0, 0)
	p.scale_amount_min = 0.7 * tam
	p.scale_amount_max = 1.3 * tam
	p.scale_amount_curve = _encoger()   # CADA GOTA SE ACHICA HASTA DESAPARECER
	p.mesh = _malla_gota()
	# LA POSICIÓN VA ANTES DE add_child: SI NO, LA PRIMERA RÁFAGA SALE EN (0, 0, 0)
	p.position = pos
	padre.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)

# ONDA PLANA SOBRE EL AGUA: UN ARO BLANCO QUE SE ABRE Y SE BORRA
static func onda(padre: Node3D, pos: Vector3) -> void:
	var aro := MeshInstance3D.new()
	aro.mesh = _malla_aro()
	var mat := _material_aro()
	aro.material_override = mat
	aro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	aro.position = pos + Vector3(0, 0.03, 0)
	aro.scale = Vector3(0.4, 1, 0.4)
	padre.add_child(aro)
	var tw := aro.create_tween().set_parallel()
	tw.tween_property(aro, "scale", Vector3(3.0, 1, 3.0), 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(aro.queue_free)

# ---------- HIELO QUE SE ROMPE ----------

# PEDACITOS DE HIELO QUE SALTAN Y SE HUNDEN EN EL AGUA
static func pedazos(padre: Node3D, pos: Vector3) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.amount = 18
	p.lifetime = 1.3
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = 60.0
	p.initial_velocity_min = 1.5
	p.initial_velocity_max = 3.0
	p.gravity = Vector3(0, -9.8, 0)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.2
	p.mesh = _malla_trozo()
	p.position = pos
	padre.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)

# ---------- MALLAS (SE HACEN UNA VEZ) ----------

static func _malla_gota() -> SphereMesh:
	if _gota == null:
		_gota = SphereMesh.new()
		_gota.radius = 0.07
		_gota.height = 0.14
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.8, 0.93, 1.0)
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_gota.material = mat
	return _gota

static func _malla_trozo() -> BoxMesh:
	if _trozo == null:
		_trozo = BoxMesh.new()
		_trozo.size = Vector3(0.12, 0.06, 0.12)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.7, 0.88, 1.0)
		mat.metallic = 0.2
		mat.roughness = 0.1
		_trozo.material = mat
	return _trozo

# UN CUADRO PLANO ACOSTADO SOBRE EL AGUA; EL ARO LO DIBUJA LA TEXTURA
static func _malla_aro() -> PlaneMesh:
	if _aro == null:
		_aro = PlaneMesh.new()
		_aro.size = Vector2(1, 1)
	return _aro

# TEXTURA REDONDA: TRANSPARENTE EN EL CENTRO, UN ARO BLANCO SUAVE Y TRANSPARENTE AL BORDE.
# CADA ONDA LLEVA SU COPIA DEL MATERIAL PARA BORRARSE POR SU CUENTA
static func _material_aro() -> StandardMaterial3D:
	if _mat_agua == null:
		var degradado := Gradient.new()
		degradado.offsets = PackedFloat32Array([0.0, 0.62, 0.8, 0.9, 1.0])
		degradado.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0), Color(1, 1, 1, 0.9), Color(1, 1, 1, 0.25), Color(1, 1, 1, 0)])
		var textura := GradientTexture2D.new()
		textura.gradient = degradado
		textura.fill = GradientTexture2D.FILL_RADIAL
		textura.fill_from = Vector2(0.5, 0.5)
		textura.fill_to = Vector2(1.0, 0.5)
		textura.width = 128
		textura.height = 128
		_mat_agua = StandardMaterial3D.new()
		_mat_agua.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mat_agua.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_mat_agua.albedo_texture = textura
		_mat_agua.albedo_color = Color(0.9, 0.97, 1.0, 0.8)
	return _mat_agua.duplicate() as StandardMaterial3D

# DE TAMAÑO NORMAL A NADA, A LO LARGO DE LA VIDA DE LA GOTA
static func _encoger() -> Curve:
	if _curva == null:
		_curva = Curve.new()
		_curva.add_point(Vector2(0, 1))
		_curva.add_point(Vector2(1, 0))
	return _curva

# AL CARGAR EL JUEGO SE HACEN TODOS LOS EFECTOS UNA VEZ, MUY ABAJO DEL AGUA DONDE NO SE VEN.
# GODOT PREPARA LOS SHADERS LA PRIMERA VEZ QUE DIBUJA ALGO: ASÍ ESO PASA AL CARGAR Y NO EN LA PRIMERA CAÍDA
static func precalentar(padre: Node3D) -> void:
	var escondido := Vector3(0, -20, 0)
	salpicadura(padre, escondido)
	pedazos(padre, escondido)
