class_name Estrella
extends Control

# ESTRELLA DIBUJADA (NO ES UNA LETRA): RELLENA Y DORADA SI SE TIENE, SOLO EL BORDE SI NO

var llena := true:
	set(v):
		llena = v
		queue_redraw()
var tinta := Color(0.09, 0.14, 0.3)

func _init(tam := 26.0) -> void:
	custom_minimum_size = Vector2(tam, tam)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void:
	resized.connect(func() -> void: pivot_offset = size / 2.0)
	pivot_offset = size / 2.0

func _draw() -> void:
	var c := size / 2.0
	var r := minf(size.x, size.y) * 0.5
	var puntos := PackedVector2Array()
	for i in 10:
		var radio := r if i % 2 == 0 else r * 0.46
		var a := -PI / 2.0 + i * PI / 5.0
		puntos.append(c + Vector2(cos(a), sin(a)) * radio)
	if llena:
		# SOMBRA, RELLENO Y UN BRILLO ARRIBA
		var sombra := PackedVector2Array()
		for p in puntos:
			sombra.append(p + Vector2(0, r * 0.12))
		draw_colored_polygon(sombra, Color(0.72, 0.42, 0.05))
		draw_colored_polygon(puntos, Color(1.0, 0.78, 0.18))
		var brillo := PackedVector2Array()
		for p in puntos:
			brillo.append(c + (p - c) * 0.55 + Vector2(0, -r * 0.12))
		draw_colored_polygon(brillo, Color(1.0, 0.92, 0.55))
	else:
		puntos.append(puntos[0])
		draw_polyline(puntos, Color(tinta, 0.28), maxf(1.5, r * 0.11), true)
