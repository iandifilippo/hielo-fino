class_name Estrella
extends Control

# ESTRELLA DIBUJADA (NO ES UNA LETRA): PLANA Y DORADA SI SE TIENE, SOLO EL CONTORNO SI NO

var llena := true:
	set(v):
		llena = v
		queue_redraw()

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
		var radio := r if i % 2 == 0 else r * 0.45
		var a := -PI / 2.0 + i * PI / 5.0
		puntos.append(c + Vector2(cos(a), sin(a)) * radio)
	if llena:
		draw_colored_polygon(puntos, Color(1.0, 0.86, 0.45))
	else:
		puntos.append(puntos[0])
		draw_polyline(puntos, Color(1, 1, 1, 0.35), maxf(1.2, r * 0.09), true)
