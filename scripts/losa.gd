class_name Losa
extends PanelContainer

# PLACA DE HIELO: EL FONDO DE TODO EL HUD. SE DIBUJA COMO LAS CASILLAS DEL TABLERO:
# CARA DE NIEVE ARRIBA, CANTO DE COLOR ABAJO Y ESQUINAS ASTILLADAS, FLOTANDO SOBRE SU SOMBRA.
# TAMBIÉN SE PUEDE AGRIETAR (agrietar), COMO EL HIELO DEL JUEGO.

const TINTA := Color(0.09, 0.14, 0.3)          # COLOR DE LOS TEXTOS SOBRE LA PLACA

@export var canto := Color(0.52, 0.7, 0.92)     # COLOR DEL GROSOR (ABAJO)
@export var grosor := 9.0                       # CUÁNTO SE VE EL CANTO
@export var astilla := 12.0                     # TAMAÑO DE LAS ESQUINAS CORTADAS
@export var semilla := 1                        # CADA PLACA TIENE SUS ESQUINAS UN POCO DISTINTAS
@export var opaca := 0.94

var _grietas: Array = []      # CADA GRIETA: {"puntos": PackedVector2Array, "parte": 0..1}
var _vacio := StyleBoxEmpty.new()   # SOLO DA LOS MÁRGENES: EL DIBUJO LO HACE _draw
var _abajo := 12.0

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	margenes(20, 12, 20, 12)
	add_theme_stylebox_override("panel", _vacio)
	resized.connect(queue_redraw)

func _ready() -> void:
	_vacio.content_margin_bottom = _abajo + grosor   # POR SI EL GROSOR CAMBIÓ DESPUÉS DE LOS MÁRGENES

func margenes(izq: float, arriba: float, der: float, abajo: float) -> void:
	_abajo = abajo
	_vacio.content_margin_left = izq
	_vacio.content_margin_top = arriba
	_vacio.content_margin_right = der
	_vacio.content_margin_bottom = abajo + grosor

# EL CONTORNO DE LA CARA DE ARRIBA: UN RECTÁNGULO CON LAS CUATRO ESQUINAS CORTADAS, CADA CORTE DE OTRO TAMAÑO
func contorno() -> PackedVector2Array:
	var r := Rect2(Vector2.ZERO, size - Vector2(0, grosor))
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	var c := []
	for i in 4:
		c.append(astilla * azar.randf_range(0.45, 1.25))
	var a := r.position
	var b := r.end
	return PackedVector2Array([
		Vector2(a.x + c[0], a.y), Vector2(b.x - c[1], a.y), Vector2(b.x, a.y + c[1] * 0.8),
		Vector2(b.x, b.y - c[2] * 0.7), Vector2(b.x - c[2], b.y), Vector2(a.x + c[3], b.y),
		Vector2(a.x, b.y - c[3] * 0.7), Vector2(a.x, a.y + c[0] * 0.8),
	])

func _draw() -> void:
	if size.x < 4.0 or size.y < 4.0:
		return
	var cara := contorno()
	if Geometry2D.triangulate_polygon(cara).is_empty():
		return   # TODAVÍA NO TIENE UN TAMAÑO DE VERDAD
	# SOMBRA SOBRE EL AGUA
	var sombra := PackedVector2Array()
	for p in cara:
		sombra.append(p + Vector2(5, grosor + 7))
	draw_colored_polygon(sombra, Color(0.02, 0.03, 0.12, 0.22 * opaca))
	# CANTO: LA MISMA FORMA, CORRIDA HACIA ABAJO, MÁS OSCURA EN EL BORDE
	var lado := PackedVector2Array()
	for p in cara:
		lado.append(p + Vector2(0, grosor))
	draw_colored_polygon(lado, Color(canto.darkened(0.18), opaca))
	for i in cara.size():
		var p := cara[i]
		var q := cara[(i + 1) % cara.size()]
		if (p.y > size.y * 0.3 or q.y > size.y * 0.3) and absf(p.x - q.x) > 0.5:
			var tira := PackedVector2Array([p, q, q + Vector2(0, grosor), p + Vector2(0, grosor)])
			draw_colored_polygon(tira, Color(canto, opaca))
	# CARA: NIEVE CON UN POCO DE AZUL ABAJO
	var colores := PackedColorArray()
	for p in cara:
		var k := clampf(p.y / maxf(size.y - grosor, 1.0), 0.0, 1.0)
		colores.append(Color(Color(0.98, 0.995, 1.0).lerp(Color(0.86, 0.92, 0.99), k), opaca))
	draw_polygon(cara, colores)
	# DOS REFLEJOS EN DIAGONAL, COMO EL BRILLO DEL HIELO
	var alto := size.y - grosor
	for d in [[0.12, 0.05], [0.2, 0.025]]:
		var x0: float = size.x * float(d[0])
		var w: float = size.x * float(d[1]) + 6.0
		var brillo := PackedVector2Array([Vector2(x0 + alto * 0.5, 2), Vector2(x0 + alto * 0.5 + w, 2), Vector2(x0 + w, alto - 2), Vector2(x0, alto - 2)])
		var dentro := _recortar(brillo)
		if dentro.size() >= 3 and not Geometry2D.triangulate_polygon(dentro).is_empty():
			draw_colored_polygon(dentro, Color(1, 1, 1, 0.35 * opaca))
	# FILO DE ARRIBA ILUMINADO
	draw_line(cara[0] + Vector2(0, 1.5), cara[1] + Vector2(0, 1.5), Color(1, 1, 1, 0.9 * opaca), 2.0)
	# GRIETAS
	for g in _grietas:
		var pts: PackedVector2Array = g["puntos"]
		var hasta := int(ceil(pts.size() * float(g["parte"])))
		if hasta >= 2:
			var trozo := pts.slice(0, hasta)
			draw_polyline(trozo, Color(1, 1, 1, 0.9), 4.0, true)
			draw_polyline(trozo, Color(TINTA, 0.75), 2.0, true)

# EL REFLEJO NO DEBE SALIRSE DE LA PLACA
func _recortar(poligono: PackedVector2Array) -> PackedVector2Array:
	var dentro := Geometry2D.intersect_polygons(poligono, contorno())
	return dentro[0] if dentro.size() > 0 else PackedVector2Array()

# UNA GRIETA NUEVA QUE CRECE DESDE UN BORDE. cual CAMBIA EL DIBUJO PARA QUE DOS GRIETAS NO SEAN IGUALES
func agrietar(cual: int) -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla * 31 + cual * 7
	var alto := size.y - grosor
	var inicio := Vector2(size.x * azar.randf_range(0.55, 0.85), 0.0) if cual % 2 == 0 else Vector2(size.x, alto * azar.randf_range(0.3, 0.6))
	var puntos := PackedVector2Array([inicio])
	var p := inicio
	var rumbo := Vector2(-0.45, 1.0).normalized() if cual % 2 == 0 else Vector2(-1.0, 0.35).normalized()
	for i in 7:
		rumbo = rumbo.rotated(azar.randf_range(-0.6, 0.6))
		p += rumbo * azar.randf_range(10.0, 18.0)
		p = p.clamp(Vector2(2, 2), Vector2(size.x - 2, alto - 2))
		puntos.append(p)
	var grieta := {"puntos": puntos, "parte": 0.0}
	_grietas.append(grieta)
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void:
		grieta["parte"] = v
		queue_redraw(), 0.0, 1.0, 0.25)
	# LA PLACA SE SACUDE UN POCO AL QUEBRARSE
	var antes := position
	var temblor := create_tween()
	for i in 4:
		temblor.tween_property(self, "position", antes + Vector2(randf_range(-3, 3), randf_range(-2, 2)), 0.03)
	temblor.tween_property(self, "position", antes, 0.04)

func sanar() -> void:
	_grietas.clear()
	queue_redraw()

func grietas() -> int:
	return _grietas.size()
