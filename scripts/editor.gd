extends Control

# MODO CREATIVO: EL JUGADOR PINTA SU NIVEL EN UNA CUADRÍCULA, LO PRUEBA Y LO GUARDA.
# REGLA: SOLO SE PUEDE GUARDAR UN NIVEL QUE SU AUTOR YA GANÓ. EL PAR ES SU MEJOR MARCA.
# CLIC IZQUIERDO PINTA CON LA CASILLA ELEGIDA; CLIC DERECHO BORRA

const LADO := 52   # TAMAÑO DE CADA CELDA EN PANTALLA
# LETRA, NOMBRE (CLAVE DE IDIOMA) Y COLOR DE CADA CASILLA DE LA PALETA
const PALETA := [
	["N", "ed_nieve", Color(0.93, 0.96, 1.0)],
	["H", "ed_hielo", Color(0.55, 0.85, 1.0)],
	["G", "ed_grieta", Color(0.35, 0.65, 0.95)],
	["F", "ed_fragil", Color(1.0, 0.6, 0.25)],
	["P", "ed_pared", Color(0.45, 0.5, 0.65)],
	["R", "ed_resbaloso", Color(0.8, 0.97, 1.0)],
	["D", "ed_brasa", Color(1.0, 0.4, 0.3)],
	["E", "ed_escarcha", Color(0.5, 0.7, 1.0)],
	["I", "ed_inicio", Color(0.3, 0.55, 1.0)],
	["M", "ed_meta", Color(1.0, 0.87, 0.3)],
	[".", "ed_borrar", Color(0.15, 0.2, 0.35)],
]
# LA MARCA QUE SE DIBUJA ENCIMA DE ALGUNAS CASILLAS PARA DISTINGUIRLAS
const MARCAS := {"G": "✱", "F": "!", "P": "■", "R": "≈", "D": "▼", "E": "▲", "I": "●", "M": "○"}

var fundido: Fundido
var _elegida := "N"
var _lienzo: Control
var _botones := {}        # LETRA -> BOTÓN DE LA PALETA
var _estado: Label
var _nombre: LineEdit
var _guardar: Button
var _hoyo: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Musica.ver_indicador(false)   # SI NO, TAPA EL BOTÓN PROBAR
	tree_exiting.connect(Musica.ver_indicador.bind(true))
	var fondo := ColorRect.new()
	fondo.color = Color(0.012, 0.03, 0.06)   # LA MISMA NOCHE DEL JUEGO
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fondo)

	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(centro)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 12)
	centro.add_child(caja)

	# ARRIBA: TÍTULO Y NOMBRE DEL NIVEL
	var arriba := HBoxContainer.new()
	arriba.add_theme_constant_override("separation", 16)
	caja.add_child(arriba)
	arriba.add_child(_texto(Idioma.t("creativo"), 34))
	_nombre = LineEdit.new()
	_nombre.placeholder_text = Idioma.t("ed_nombre")
	_nombre.text = MisNiveles.nombre
	_nombre.max_length = 24
	_nombre.custom_minimum_size = Vector2(320, 44)
	_nombre.add_theme_font_size_override("font_size", 22)
	_nombre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_nombre.text_changed.connect(func(t: String) -> void: MisNiveles.nombre = t.strip_edges())
	arriba.add_child(_nombre)

	# EN MEDIO: LA PALETA A LA IZQUIERDA Y LA CUADRÍCULA A LA DERECHA
	var medio := HBoxContainer.new()
	medio.add_theme_constant_override("separation", 16)
	caja.add_child(medio)
	var paleta := VBoxContainer.new()
	paleta.add_theme_constant_override("separation", 4)
	medio.add_child(paleta)
	for p in PALETA:
		var letra: String = p[0]
		var b := Button.new()
		b.text = "  " + Idioma.t(p[1])
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(190, 38)
		Estilo.boton(b, 18)
		b.icon = _muestra(p[2])
		b.pressed.connect(_elegir.bind(letra))
		paleta.add_child(b)
		_botones[letra] = b
	_lienzo = Control.new()
	_lienzo.custom_minimum_size = Vector2(MisNiveles.COLUMNAS * LADO, MisNiveles.FILAS * LADO)
	_lienzo.draw.connect(_dibujar)
	_lienzo.gui_input.connect(_al_tocar)
	medio.add_child(_lienzo)

	# ABAJO: EL ESTADO Y LOS BOTONES
	_estado = _texto("", 20)
	_estado.add_theme_color_override("font_color", Color(0.75, 0.88, 1.0))
	caja.add_child(_estado)
	var abajo := HBoxContainer.new()
	abajo.alignment = BoxContainer.ALIGNMENT_CENTER
	abajo.add_theme_constant_override("separation", 12)
	caja.add_child(abajo)
	abajo.add_child(_boton(Idioma.t("ed_probar"), _probar))
	_guardar = _boton(Idioma.t("ed_guardar"), _guardar_nivel)
	abajo.add_child(_guardar)
	_hoyo = _boton("", _cambiar_hoyo)
	abajo.add_child(_hoyo)
	abajo.add_child(_boton(Idioma.t("ed_limpiar"), _limpiar))
	abajo.add_child(_boton(Idioma.t("volver"), _salir))

	_elegir("N")
	_refrescar()
	fundido = Fundido.new()
	add_child(fundido)
	fundido.aclarar()

# ---------- PALETA Y CUADRÍCULA ----------

func _elegir(letra: String) -> void:
	_elegida = letra
	for l in _botones:
		(_botones[l] as Button).modulate = Color.WHITE if l == letra else Color(0.7, 0.7, 0.75)

func _al_tocar(evento: InputEvent) -> void:
	var boton := 0
	var donde := Vector2.ZERO
	var clic := evento as InputEventMouseButton
	var arrastre := evento as InputEventMouseMotion
	if clic != null and clic.pressed:
		boton = clic.button_index
		donde = clic.position
	elif arrastre != null and arrastre.button_mask != 0:
		boton = MOUSE_BUTTON_RIGHT if arrastre.button_mask & MOUSE_BUTTON_MASK_RIGHT else MOUSE_BUTTON_LEFT
		donde = arrastre.position
	else:
		return
	var c := Vector2i(floori(donde.x / LADO), floori(donde.y / LADO))
	if c.x < 0 or c.y < 0 or c.x >= MisNiveles.COLUMNAS or c.y >= MisNiveles.FILAS:
		return
	pintar(c, "." if boton == MOUSE_BUTTON_RIGHT else _elegida)

func pintar(c: Vector2i, letra: String) -> void:
	if str(MisNiveles.celdas.get(c, ".")) == letra:
		return
	# SOLO PUEDE HABER UN INICIO Y UNA META: EL ANTERIOR SE VUELVE NIEVE
	if letra == "I" or letra == "M":
		for otra in MisNiveles.celdas:
			if MisNiveles.celdas[otra] == letra:
				MisNiveles.celdas[otra] = "N"
	if letra == ".":
		MisNiveles.celdas.erase(c)
	else:
		MisNiveles.celdas[c] = letra
	MisNiveles.ganado = 0   # CUALQUIER CAMBIO OBLIGA A GANARLO OTRA VEZ
	_refrescar()

func _dibujar() -> void:
	var fuente := get_theme_default_font()
	for z in MisNiveles.FILAS:
		for x in MisNiveles.COLUMNAS:
			var r := Rect2(x * LADO + 1, z * LADO + 1, LADO - 2, LADO - 2)
			var letra: String = str(MisNiveles.celdas.get(Vector2i(x, z), "."))
			var color := Color(0.13, 0.17, 0.32)
			for p in PALETA:
				if p[0] == letra and letra != ".":
					color = p[2]
			_lienzo.draw_rect(r, color)
			if MARCAS.has(letra):
				var oscuro := Color(0.05, 0.08, 0.2)
				_lienzo.draw_string(fuente, r.position + Vector2(0, LADO * 0.68), MARCAS[letra], HORIZONTAL_ALIGNMENT_CENTER, LADO - 2, 26, oscuro)

# ---------- BOTONES ----------

func _refrescar() -> void:
	_lienzo.queue_redraw()
	_guardar.disabled = MisNiveles.ganado == 0
	var pide := MisNiveles.meta_largo
	_hoyo.text = Idioma.t("ed_hoyo") % (Idioma.t("ed_cualquiera") if pide == 0 else str(pide))
	if MisNiveles.ganado > 0:
		_estado.text = Idioma.t("ed_ganado") % MisNiveles.ganado
	else:
		_estado.text = Idioma.t("ed_ayuda")

func _cambiar_hoyo() -> void:
	MisNiveles.meta_largo = (MisNiveles.meta_largo + 1) % 4
	MisNiveles.ganado = 0
	_refrescar()

func _limpiar() -> void:
	MisNiveles.limpiar_borrador()
	_nombre.text = ""
	_refrescar()

func _probar() -> void:
	if MisNiveles.cuenta("I") != 1 or MisNiveles.cuenta("M") != 1:
		_estado.text = Idioma.t("ed_falta")
		return
	Niveles.pack = "editor"
	Niveles.actual = 0
	await fundido.oscurecer()
	get_tree().change_scene_to_file("res://escenas/juego.tscn")

func _guardar_nivel() -> void:
	if MisNiveles.ganado == 0:
		return
	MisNiveles.agregar(MisNiveles.nivel_borrador())
	MisNiveles.limpiar_borrador()
	_salir()

func _salir() -> void:
	Niveles.pack = "mios"
	Niveles.volver_a_niveles = true
	await fundido.oscurecer()
	get_tree().change_scene_to_file("res://escenas/menu.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_salir()

# ---------- PIEZAS ----------

func _texto(t: String, tam: int) -> Label:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color(0.03, 0.06, 0.14))
	return l

func _boton(t: String, accion: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(150, 50)
	Estilo.boton(b, 20)
	b.pressed.connect(accion)
	return b

# UN CUADRITO DEL COLOR DE LA CASILLA, PARA EL BOTÓN DE LA PALETA
func _muestra(color: Color) -> Texture2D:
	var img := Image.create(22, 22, false, Image.FORMAT_RGBA8)
	img.fill(color)
	return ImageTexture.create_from_image(img)
