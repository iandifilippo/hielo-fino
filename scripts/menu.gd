extends Control

# MENÚ PRINCIPAL Y MENÚ DE DIFICULTAD

# EL JUEGO SE CARGA AL ABRIR EL MENÚ Y NO AL HACER CLIC
const JUEGO := preload("res://escenas/juego.tscn")

var caja_principal: VBoxContainer
var caja_dificultad: VBoxContainer
var btn_jugar: Button
var btn_facil: Button
var _degradado: Gradient
var fundido: Fundido

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	# FONDO EN DEGRADADO: NOCHE ARRIBA, AZUL HIELO ABAJO
	var degradado := Gradient.new()
	degradado.set_color(0, Color(0.02, 0.04, 0.1))
	degradado.set_color(1, Color(0.1, 0.2, 0.38))
	_degradado = degradado
	_pintar_fondo()
	var textura := GradientTexture2D.new()
	textura.gradient = degradado
	textura.fill_from = Vector2(0, 0)
	textura.fill_to = Vector2(0, 1)
	var fondo := TextureRect.new()
	fondo.texture = textura
	fondo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fondo.stretch_mode = TextureRect.STRETCH_SCALE
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)

	_crear_nieve()

	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(centro)

	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 20)
	centro.add_child(caja)

	var titulo := Label.new()
	titulo.text = "HIELO FINO"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 72)
	titulo.add_theme_color_override("font_color", Color(0.8, 0.93, 1.0))
	titulo.add_theme_constant_override("outline_size", 14)
	titulo.add_theme_color_override("font_outline_color", Color(0.1, 0.25, 0.5))
	caja.add_child(titulo)
	# EL TÍTULO RESPIRA DESPACIO
	var respirar := titulo.create_tween().set_loops()
	respirar.tween_property(titulo, "modulate:a", 0.8, 2.5).set_trans(Tween.TRANS_SINE)
	respirar.tween_property(titulo, "modulate:a", 1.0, 2.5).set_trans(Tween.TRANS_SINE)

	var lema := Label.new()
	lema.text = "Un puzzle de hielo que se rompe"
	lema.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lema.add_theme_font_size_override("font_size", 20)
	lema.add_theme_color_override("font_color", Color(0.6, 0.75, 0.9))
	caja.add_child(lema)

	# MENÚ 1: JUGAR / SALIR
	caja_principal = VBoxContainer.new()
	caja_principal.add_theme_constant_override("separation", 20)
	caja.add_child(caja_principal)
	btn_jugar = _boton("Jugar", _on_jugar)
	caja_principal.add_child(btn_jugar)
	caja_principal.add_child(_boton("Salir", _on_salir))

	# MENÚ 2: DIFICULTAD
	caja_dificultad = VBoxContainer.new()
	caja_dificultad.add_theme_constant_override("separation", 20)
	caja_dificultad.visible = false
	caja.add_child(caja_dificultad)

	var subtitulo := Label.new()
	subtitulo.text = "Elige la dificultad"
	subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitulo.add_theme_font_size_override("font_size", 28)
	caja_dificultad.add_child(subtitulo)

	# FILA: DIFICULTADES A LA IZQUIERDA, EXTENSIÓN CUADRADA A LA DERECHA
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 20)
	caja_dificultad.add_child(fila)

	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 20)
	fila.add_child(columna)
	btn_facil = _boton("Fácil", _elegir.bind("facil"))
	columna.add_child(btn_facil)
	columna.add_child(_boton("Intermedio", _elegir.bind("intermedio")))
	columna.add_child(_boton("Difícil", _elegir.bind("dificil")))
	var reto := _boton("Reto", _elegir.bind("reto"))
	reto.tooltip_text = "Contra el reloj: cada nivel con menos tiempo"
	columna.add_child(reto)

	var extension := _boton("Extensión\n\nniveles con\nparedes", _elegir.bind("extension"))
	extension.custom_minimum_size = Vector2(220, 220)
	extension.add_theme_font_size_override("font_size", 22)
	fila.add_child(extension)

	var troll := _boton("Troll\n\nniveles\ncomplejísimos", _elegir.bind("troll"))
	troll.custom_minimum_size = Vector2(220, 220)
	troll.add_theme_font_size_override("font_size", 22)
	troll.tooltip_text = "Interruptores de una sola vía, casillas frágiles y trampas"
	fila.add_child(troll)

	caja_dificultad.add_child(_boton("Volver", _on_volver))

	btn_jugar.grab_focus()

	# VA DE ÚLTIMO PARA QUEDAR ENCIMA DE TODO
	fundido = Fundido.new()
	add_child(fundido)
	await _precalentar_juego()
	fundido.aclarar()

# LA PRIMERA VEZ QUE GODOT DIBUJA ALGO PREPARA SUS SHADERS Y SE TRABA UN MOMENTO.
# POR ESO, AL ABRIR EL MENÚ SE DIBUJA EL JUEGO UNA VEZ EN UNA VISTA ESCONDIDA (DETRÁS DE LA PANTALLA OSCURA).
# ASÍ AL DARLE A JUGAR YA ESTÁ TODO LISTO
static var _juego_listo := false

func _precalentar_juego() -> void:
	if _juego_listo:
		return
	_juego_listo = true
	var vista := SubViewport.new()
	vista.size = Vector2i(320, 180)
	vista.own_world_3d = true
	vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vista)
	vista.add_child(JUEGO.instantiate())
	for i in 6:
		await get_tree().process_frame
	vista.queue_free()

# EL FONDO SIGUE LA HORA DEL DÍA, IGUAL QUE EL JUEGO (ciclo_dia.gd)
func _process(delta: float) -> void:
	CicloDia.avanzar(delta)
	_pintar_fondo()

func _pintar_fondo() -> void:
	var e := CicloDia.estado()
	var oscuro := Color(0.06, 0.1, 0.22)   # UN POCO MÁS OSCURO PARA QUE EL TEXTO CLARO SE LEA SIEMPRE
	_degradado.set_color(0, (e["arriba"] as Color).lerp(oscuro, 0.3))
	_degradado.set_color(1, (e["horizonte"] as Color).lerp(oscuro, 0.3))

func _boton(texto: String, accion: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(260, 60)
	Estilo.boton(b)
	b.pressed.connect(accion)
	return b

func _unhandled_input(event: InputEvent) -> void:
	# ESC EN DIFICULTAD VUELVE AL MENÚ 1
	if event.is_action_pressed("ui_cancel") and caja_dificultad.visible:
		_on_volver()
		get_viewport().set_input_as_handled()

func _on_jugar() -> void:
	caja_principal.visible = false
	caja_dificultad.visible = true
	btn_facil.grab_focus()

func _on_volver() -> void:
	caja_dificultad.visible = false
	caja_principal.visible = true
	btn_jugar.grab_focus()

func _elegir(pack: String) -> void:
	Niveles.pack = pack
	Niveles.actual = 0
	await fundido.oscurecer()
	get_tree().change_scene_to_packed(JUEGO)

func _on_salir() -> void:
	get_tree().quit()

# COPOS DE NIEVE CAYENDO DESPACIO DETRÁS DEL MENÚ
func _crear_nieve() -> void:
	var ancho := get_viewport_rect().size.x
	var copos := CPUParticles2D.new()
	copos.amount = 90
	copos.lifetime = 14.0
	copos.preprocess = 14.0
	copos.position = Vector2(ancho / 2.0, -20)
	copos.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	copos.emission_rect_extents = Vector2(ancho / 2.0 + 40, 4)
	copos.direction = Vector2(0, 1)
	copos.spread = 15.0
	copos.gravity = Vector2(0, 8)
	copos.initial_velocity_min = 25.0
	copos.initial_velocity_max = 50.0
	copos.scale_amount_min = 2.0
	copos.scale_amount_max = 5.0
	copos.color = Color(1, 1, 1, 0.7)
	add_child(copos)
