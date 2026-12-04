class_name Victoria
extends Control

# PANTALLA DE VICTORIA: LAS ESTRELLAS SALEN UNA POR UNA

signal estrella_mostrada(numero: int)
signal siguiente
signal reintentar
signal menu

var _estrellas: Array[Label] = []
var _detalle: Label     # MOVIMIENTOS Y TIEMPO DE ESTA PARTIDA
var _marca: Label       # LA MEJOR MARCA DEL NIVEL, O EL AVISO DE RÉCORD
var _botones: HBoxContainer
var _seguir: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centro)

	# PLACA DE HIELO DETRÁS DEL MENSAJE
	var placa := PanelContainer.new()
	var fondo := Estilo.placa()
	fondo.bg_color.a = 0.9   # MÁS OPACA QUE EL HUD: AQUÍ HAY TEXTO PEQUEÑO QUE LEER
	placa.add_theme_stylebox_override("panel", fondo)
	centro.add_child(placa)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 10)
	placa.add_child(caja)

	var titulo := _texto(Idioma.t("lo_lograste"), 48)
	caja.add_child(titulo)

	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 12)
	caja.add_child(fila)
	for i in 3:
		var e := _texto("★", 80)
		e.custom_minimum_size = Vector2(96, 96)
		e.pivot_offset = Vector2(48, 48)
		fila.add_child(e)
		_estrellas.append(e)

	_detalle = _texto("", 24)
	caja.add_child(_detalle)
	_marca = _texto("", 20)
	caja.add_child(_marca)
	# SIGUIENTE, REPETIR O SALIR: CON EL MOUSE O CON EL TECLADO (ESPACIO SIGUE SIENDO SIGUIENTE)
	_botones = HBoxContainer.new()
	_botones.alignment = BoxContainer.ALIGNMENT_CENTER
	_botones.add_theme_constant_override("separation", 12)
	caja.add_child(_botones)
	_seguir = _boton(Idioma.t("siguiente"), siguiente, 220)
	_boton(Idioma.t("reintentar"), reintentar, 170)
	_boton(Idioma.t("menu"), menu, 130)

func _boton(texto: String, aviso: Signal, ancho: int) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(ancho, 52)
	Estilo.boton(b, 22)
	b.pressed.connect(aviso.emit)
	_botones.add_child(b)
	return b

func _texto(t: String, tam: int) -> Label:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_constant_override("outline_size", 10)
	l.add_theme_color_override("font_outline_color", Color(0.03, 0.06, 0.14))
	return l

func ocultar() -> void:
	visible = false

# marca ES LA MEJOR MARCA GUARDADA DEL NIVEL ({} SI NO HAY); record, SI ESTA PARTIDA LA MEJORÓ
func mostrar(cuantas: int, volteos := 0, tiempo := 0.0, marca := {}, record := false) -> void:
	visible = true
	_botones.modulate.a = 0.0
	_detalle.text = Idioma.t("resumen") % [volteos, int(tiempo) / 60, int(tiempo) % 60]
	_marca.text = ""
	if record:
		_marca.text = Idioma.t("nuevo_record")
		_marca.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	elif not marca.is_empty():
		var seg := int(marca["tiempo"])
		_marca.text = Idioma.t("mejor") % [int(marca["volteos"]), seg / 60, seg % 60]
		_marca.add_theme_color_override("font_color", Color(0.75, 0.88, 1.0))
	for e in _estrellas:
		e.modulate = Color(1, 1, 1, 0.15)
		e.scale = Vector2.ONE
	# CADA ESTRELLA GANADA SALTA CON UN PEQUEÑO REBOTE
	for i in cuantas:
		await get_tree().create_timer(0.35).timeout
		if not visible:
			return
		var e := _estrellas[i]
		e.modulate = Color(1, 0.85, 0.2)
		e.scale = Vector2(0.3, 0.3)
		var tw := create_tween()
		tw.tween_property(e, "scale", Vector2(1.25, 1.25), 0.15)
		tw.tween_property(e, "scale", Vector2.ONE, 0.12)
		estrella_mostrada.emit(i)
	await get_tree().create_timer(0.3).timeout
	if visible:
		create_tween().tween_property(_botones, "modulate:a", 1.0, 0.25)
		_seguir.grab_focus()
