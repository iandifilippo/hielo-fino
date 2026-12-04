class_name Victoria
extends Control

# PANTALLA DE VICTORIA: UNA PLACA DE HIELO CAE EN EL CENTRO Y LAS ESTRELLAS SALEN UNA POR UNA

signal estrella_mostrada(numero: int)
signal siguiente
signal reintentar
signal menu

const TINTA := Losa.TINTA
const TITULO := preload("res://fuentes/titulo.tres")

var _losa: Losa
var _estrellas: Array[Estrella] = []
var _detalle: Label     # MOVIMIENTOS Y TIEMPO DE ESTA PARTIDA
var _marca: Label       # LA MEJOR MARCA DEL NIVEL, O EL AVISO DE RÉCORD
var _botones: HBoxContainer
var _seguir: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

	var velo := ColorRect.new()
	velo.color = Color(0.02, 0.04, 0.12, 0.25)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(velo)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centro)

	# LA PLACA TIENE EL CANTO DORADO: ES LA ÚNICA DE ESE COLOR EN TODO EL JUEGO
	_losa = Losa.new()
	_losa.canto = Color(1.0, 0.76, 0.25)
	_losa.semilla = 29
	_losa.grosor = 12.0
	_losa.astilla = 18.0
	_losa.margenes(44, 22, 44, 26)
	centro.add_child(_losa)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 6)
	_losa.add_child(caja)

	caja.add_child(_texto(Idioma.t("lo_lograste"), 46, TINTA, true))

	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 14)
	caja.add_child(fila)
	for i in 3:
		var e := Estrella.new(76.0)
		fila.add_child(e)
		_estrellas.append(e)

	_detalle = _texto("", 22, TINTA)
	caja.add_child(_detalle)
	_marca = _texto("", 18, Color(TINTA, 0.6))
	caja.add_child(_marca)
	var aire := Control.new()
	aire.custom_minimum_size = Vector2(0, 8)
	caja.add_child(aire)
	# SIGUIENTE, REPETIR O SALIR: CON EL MOUSE O CON EL TECLADO (ESPACIO SIGUE SIENDO SIGUIENTE)
	_botones = HBoxContainer.new()
	_botones.alignment = BoxContainer.ALIGNMENT_CENTER
	_botones.add_theme_constant_override("separation", 12)
	caja.add_child(_botones)
	_seguir = _boton(Idioma.t("siguiente"), siguiente, 220)
	_boton(Idioma.t("reintentar"), reintentar, 160)
	_boton(Idioma.t("menu"), menu, 120)

func _boton(texto: String, aviso: Signal, ancho: int) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(ancho, 52)
	Estilo.boton(b, 22)
	b.pressed.connect(aviso.emit)
	_botones.add_child(b)
	return b

func _texto(t: String, tam: int, color: Color, grueso := false) -> Label:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	if grueso:
		l.add_theme_font_override("font", TITULO)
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
		_marca.add_theme_color_override("font_color", Color(0.8, 0.5, 0.0))
	elif not marca.is_empty():
		var seg := int(marca["tiempo"])
		_marca.text = Idioma.t("mejor") % [int(marca["volteos"]), seg / 60, seg % 60]
		_marca.add_theme_color_override("font_color", Color(TINTA, 0.6))
	for e in _estrellas:
		e.llena = false
		e.scale = Vector2.ONE
	# LA PLACA CAE DESDE ARRIBA Y REBOTA
	modulate.a = 0.0
	await get_tree().process_frame
	var y := _losa.position.y
	_losa.position.y = y - 50.0
	var cae := create_tween().set_parallel()
	cae.tween_property(self, "modulate:a", 1.0, 0.2)
	cae.tween_property(_losa, "position:y", y, 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	# CADA ESTRELLA GANADA SALTA CON UN PEQUEÑO REBOTE
	for i in cuantas:
		await get_tree().create_timer(0.35).timeout
		if not visible:
			return
		var e := _estrellas[i]
		e.llena = true
		e.scale = Vector2(0.3, 0.3)
		var tw := create_tween()
		tw.tween_property(e, "scale", Vector2(1.25, 1.25), 0.15)
		tw.tween_property(e, "scale", Vector2.ONE, 0.12)
		estrella_mostrada.emit(i)
	await get_tree().create_timer(0.3).timeout
	if visible:
		create_tween().tween_property(_botones, "modulate:a", 1.0, 0.25)
		_seguir.grab_focus()
