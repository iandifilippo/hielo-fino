class_name HUD
extends CanvasLayer

# TODA LA INTERFAZ DE LA PARTIDA VIVE AQUÍ.
# juego.gd NO TOCA LOS LABELS: SOLO LLAMA A ESTOS MÉTODOS.
# ASÍ SE PUEDE REDISEÑAR LA INTERFAZ SIN ENTRAR EN LAS REGLAS DEL JUEGO.
#
# TODO VA SOBRE PLACAS DE HIELO (losa.gd), IGUALES A LAS CASILLAS DEL TABLERO.
# LA PLACA DE LOS MOVIMIENTOS SE AGRIETA CADA VEZ QUE SE PIERDE UNA ESTRELLA.

signal reintentar
signal al_menu

# LOS DOS QUE TIENEN SCRIPT PROPIO SE DEJAN A LA VISTA
@onready var reloj: Reloj = $Tiempo
@onready var victoria: Victoria = $Victoria

@onready var _titulo: Label = $Titulo
@onready var _info: Label = $Info
@onready var _mensaje: Label = $Mensaje
@onready var _ayuda: Label = $Ayuda
@onready var _progreso: Label = $Progreso
@onready var _aviso: Label = $Aviso

const TINTA := Losa.TINTA
const TITULO := preload("res://fuentes/titulo.tres")

var _losa_nivel: Losa
var _losa_volteos: Losa
var _losa_tiempo: Losa
var _losa_mensaje: Losa
var _losa_ayuda: Losa
var _losa_derrota: Losa
var _modo: Label
var _par: Label
var _medidor: Medidor
var _estrellas: Array[Estrella] = []
var _ganadas := 3
var _caption_tiempo: Label
var _marca: Label
var _capa_derrota: Control
var _sub_aviso: Label
var _derrota: HBoxContainer   # BOTONES QUE SALEN AL PERDER

func _ready() -> void:
	_crear_arriba_izquierda()
	_crear_tiempo()
	_crear_abajo()
	_crear_teclas()
	_crear_derrota()

# ---------- PIEZAS ----------

func _texto(t: String, tam: int, color := TINTA, grueso := false) -> Label:
	var l := Label.new()
	l.text = t
	_vestir(l, tam, color, grueso)
	return l

# LOS TEXTOS VAN EN TINTA OSCURA SOBRE EL HIELO, SIN CONTORNO
func _vestir(l: Label, tam: int, color := TINTA, grueso := false) -> void:
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 0)
	if grueso:
		l.add_theme_font_override("font", TITULO)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _losa(canto: Color, semilla: int) -> Losa:
	var l := Losa.new()
	l.canto = canto
	l.semilla = semilla
	return l

func _caja(vertical: bool, separacion: int) -> BoxContainer:
	var c: BoxContainer = VBoxContainer.new() if vertical else HBoxContainer.new()
	c.add_theme_constant_override("separation", separacion)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

# ---------- ARRIBA A LA IZQUIERDA: NIVEL Y MOVIMIENTOS ----------

func _crear_arriba_izquierda() -> void:
	var columna := _caja(true, 12)
	columna.position = Vector2(20, 18)
	add_child(columna)
	move_child(columna, 0)

	# PLACA DEL NIVEL: MODO Y NÚMERO EN PEQUEÑO, EL NOMBRE GRANDE
	_losa_nivel = _losa(Color(0.52, 0.7, 0.92), 3)
	_losa_nivel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_losa_nivel.margenes(20, 10, 24, 12)
	columna.add_child(_losa_nivel)
	var v := _caja(true, -2)
	_losa_nivel.add_child(v)
	var fila := _caja(false, 8)
	v.add_child(fila)
	_modo = _texto("", 15, TINTA, true)
	fila.add_child(_modo)
	_progreso.reparent(fila, false)
	_vestir(_progreso, 15, Color(TINTA, 0.5))
	_titulo.reparent(v, false)
	_vestir(_titulo, 30, TINTA, true)

	# PLACA DE LOS MOVIMIENTOS: EL NÚMERO, EL PAR, LAS ESTRELLAS Y UNA BARRA HASTA EL PAR
	_losa_volteos = _losa(Color(0.52, 0.7, 0.92), 8)
	_losa_volteos.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_losa_volteos.custom_minimum_size = Vector2(290, 0)
	_losa_volteos.margenes(20, 8, 20, 12)
	columna.add_child(_losa_volteos)
	var w := _caja(true, 4)
	_losa_volteos.add_child(w)
	var cuenta := _caja(false, 10)
	w.add_child(cuenta)
	_info.reparent(cuenta, false)
	_vestir(_info, 46, TINTA, true)
	_info.custom_minimum_size = Vector2(56, 0)
	var pie := _caja(true, -4)
	pie.alignment = BoxContainer.ALIGNMENT_CENTER
	cuenta.add_child(pie)
	pie.add_child(_texto(Idioma.t("h_movimientos"), 16, Color(TINTA, 0.55)))
	_par = _texto("", 18, TINTA)
	pie.add_child(_par)
	var hueco := Control.new()
	hueco.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hueco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cuenta.add_child(hueco)
	var astros := _caja(false, 3)
	astros.alignment = BoxContainer.ALIGNMENT_CENTER
	cuenta.add_child(astros)
	for i in 3:
		var e := Estrella.new(28.0)
		e.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		astros.add_child(e)
		_estrellas.append(e)
	_medidor = Medidor.new()
	w.add_child(_medidor)

# ---------- ARRIBA A LA DERECHA: EL TIEMPO ----------

func _crear_tiempo() -> void:
	_losa_tiempo = _losa(Color(0.52, 0.7, 0.92), 5)
	_losa_tiempo.margenes(22, 8, 22, 10)
	_losa_tiempo.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_losa_tiempo.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_losa_tiempo.offset_right = -20
	_losa_tiempo.offset_top = 18
	_losa_tiempo.custom_minimum_size = Vector2(150, 0)
	add_child(_losa_tiempo)
	move_child(_losa_tiempo, 0)
	var v := _caja(true, -4)
	_losa_tiempo.add_child(v)
	_caption_tiempo = _texto(Idioma.t("h_tiempo"), 14, Color(TINTA, 0.55))
	_caption_tiempo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(_caption_tiempo)
	reloj.reparent(v, false)
	_vestir(reloj, 42, TINTA, true)
	reloj.color_normal = TINTA
	reloj.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_marca = _texto("", 15, Color(TINTA, 0.65))
	_marca.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(_marca)

# ---------- ABAJO: AVISOS DEL NIVEL ----------

# ABAJO EN EL CENTRO, PARA NO TAPAR EL TABLERO: EL AVISO DEL NIVEL (CANTO NARANJA) Y LA AYUDA (CANTO AZUL)
func _crear_abajo() -> void:
	var v := _caja(true, 10)
	v.alignment = BoxContainer.ALIGNMENT_END
	v.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	v.grow_horizontal = Control.GROW_DIRECTION_BOTH
	v.grow_vertical = Control.GROW_DIRECTION_BEGIN
	v.offset_bottom = -54
	add_child(v)
	move_child(v, 0)
	_losa_mensaje = _losa(Color(1.0, 0.7, 0.3), 11)
	_losa_mensaje.margenes(26, 8, 26, 10)
	_losa_mensaje.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(_losa_mensaje)
	_mensaje.reparent(_losa_mensaje, false)
	_vestir(_mensaje, 22, TINTA)
	_losa_ayuda = _losa(Color(0.52, 0.7, 0.92), 13)
	_losa_ayuda.margenes(22, 6, 22, 8)
	_losa_ayuda.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(_losa_ayuda)
	_ayuda.reparent(_losa_ayuda, false)
	_vestir(_ayuda, 19, TINTA)
	for l in [_mensaje, _ayuda]:
		(l as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_losa_mensaje.visible = false
	_losa_ayuda.visible = false

# ABAJO A LA DERECHA: LAS DOS TECLAS QUE HAY QUE SABER, EN UNA PLACA PEQUEÑA Y TENUE
func _crear_teclas() -> void:
	var l := _losa(Color(0.52, 0.7, 0.92), 17)
	l.grosor = 5.0
	l.astilla = 7.0
	l.opaca = 0.75
	l.margenes(12, 5, 14, 6)
	l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	l.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	l.grow_vertical = Control.GROW_DIRECTION_BEGIN
	l.offset_right = -20
	l.offset_bottom = -14
	add_child(l)
	move_child(l, 0)
	var fila := _caja(false, 6)
	l.add_child(fila)
	for par in [["R", "h_reiniciar"], ["Esc", "h_pausa"]]:
		var tecla := PanelContainer.new()
		var s := StyleBoxFlat.new()
		s.bg_color = Color(1, 1, 1)
		s.border_color = Color(TINTA, 0.55)
		s.set_border_width_all(1)
		s.border_width_bottom = 3
		s.set_corner_radius_all(5)
		s.content_margin_left = 7
		s.content_margin_right = 7
		s.content_margin_bottom = 1
		tecla.add_theme_stylebox_override("panel", s)
		tecla.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tecla.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tecla.add_child(_texto(par[0], 14, TINTA, true))
		fila.add_child(tecla)
		var que := _texto(Idioma.t(par[1]), 15, Color(TINTA, 0.7))
		que.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		fila.add_child(que)

# ---------- DERROTA ----------

# AL PERDER: EL JUEGO SE OSCURECE UN POCO Y CAE UNA PLACA ROTA CON EL AVISO Y DOS BOTONES
func _crear_derrota() -> void:
	_capa_derrota = Control.new()
	_capa_derrota.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_capa_derrota.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_capa_derrota.visible = false
	add_child(_capa_derrota)
	move_child(_capa_derrota, victoria.get_index())   # DEBAJO DE LA VICTORIA Y LA PAUSA
	var velo := ColorRect.new()
	velo.color = Color(0.02, 0.04, 0.12, 0.3)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_capa_derrota.add_child(velo)
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_capa_derrota.add_child(centro)
	_losa_derrota = _losa(Color(0.95, 0.5, 0.45), 21)
	_losa_derrota.grosor = 12.0
	_losa_derrota.astilla = 18.0
	_losa_derrota.margenes(40, 22, 40, 26)
	centro.add_child(_losa_derrota)
	var v := _caja(true, 4)
	_losa_derrota.add_child(v)
	_aviso.reparent(v, false)
	_vestir(_aviso, 50, TINTA, true)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub_aviso = _texto("", 18, Color(TINTA, 0.6))
	_sub_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_sub_aviso)
	var aire := Control.new()
	aire.custom_minimum_size = Vector2(0, 12)
	v.add_child(aire)
	_derrota = HBoxContainer.new()
	_derrota.alignment = BoxContainer.ALIGNMENT_CENTER
	_derrota.add_theme_constant_override("separation", 12)
	v.add_child(_derrota)
	for par in [["reintentar", reintentar], ["menu", al_menu]]:
		var b := Button.new()
		b.text = Idioma.t(par[0])
		b.custom_minimum_size = Vector2(170, 52)
		Estilo.boton(b, 22)
		b.pressed.connect((par[1] as Signal).emit)
		_derrota.add_child(b)

func derrota() -> void:
	_derrota.modulate.a = 0.0
	var tw := _derrota.create_tween()
	tw.tween_interval(0.3)
	tw.tween_property(_derrota, "modulate:a", 1.0, 0.3)
	(_derrota.get_child(0) as Button).grab_focus()

# ---------- LO QUE LLAMA juego.gd ----------

# ARRIBA A LA IZQUIERDA: QUÉ NIVEL SE ESTÁ JUGANDO. EL CANTO DE LAS PLACAS TOMA EL COLOR DEL MODO
func titulo(pack: String, numero: int, nombre: String) -> void:
	var color: Color = Estilo.COLOR_MODO.get(Niveles.pack, Color(0.52, 0.7, 0.92))
	for l in [_losa_nivel, _losa_volteos, _losa_tiempo]:
		(l as Losa).canto = color
		(l as Losa).queue_redraw()
	_modo.text = pack.to_upper()
	_modo.add_theme_color_override("font_color", color.darkened(0.45))
	_titulo.text = nombre
	_progreso.text = "· %d" % numero
	# EL NOMBRE DEL NIVEL APARECE SUAVE
	_titulo.self_modulate.a = 0.0
	_titulo.create_tween().tween_property(_titulo, "self_modulate:a", 1.0, 0.6).set_trans(Tween.TRANS_SINE)

# JUNTO AL MODO: QUÉ NÚMERO DE NIVEL ES Y CUÁNTOS HAY
func progreso(actual: int, total: int) -> void:
	_progreso.text = "· %d / %d" % [actual, total]

# MOVIMIENTOS, PAR, ESTRELLAS QUE QUEDAN Y LA BARRA. CADA ESTRELLA PERDIDA AGRIETA LA PLACA
func info(volteos: int, par: int) -> void:
	_info.text = str(volteos)
	var hay_par := par < 99
	_par.text = Idioma.t("h_par") % par if hay_par else ""
	_medidor.visible = hay_par
	_medidor.poner(volteos, par)
	_info.add_theme_color_override("font_color", Color(0.78, 0.36, 0.1) if volteos > par else TINTA)
	var ganadas := 3
	if volteos > par:
		ganadas = 2 if volteos <= par * 1.5 else 1
	for i in 3:
		_estrellas[i].llena = i < ganadas
		if i >= ganadas and i < _ganadas:
			# ESTA ESTRELLA SE ACABA DE PERDER: DA UN SALTO AL APAGARSE
			_estrellas[i].scale = Vector2(1.6, 1.6)
			_estrellas[i].create_tween().tween_property(_estrellas[i], "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if ganadas < _ganadas:
		for k in range(3 - _ganadas, 3 - ganadas):
			_losa_volteos.agrietar(k)
	if volteos == 0:
		_losa_volteos.sanar()
	_ganadas = ganadas
	# CADA VOLTEO EL NÚMERO DA UN BRINQUITO
	if volteos > 0:
		_info.pivot_offset = Vector2(0, _info.size.y * 0.8)
		_info.scale = Vector2(1.12, 1.12)
		_info.create_tween().tween_property(_info, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# DEBAJO DEL RELOJ: LA MEJOR MARCA DEL NIVEL ({} SI NUNCA SE HA GANADO)
func marca(m: Dictionary) -> void:
	_caption_tiempo.text = Idioma.t("h_restante" if reloj.limite > 0.0 else "h_tiempo")
	_marca.visible = not m.is_empty()
	if m.is_empty():
		return
	var seg := int(m["tiempo"])
	_marca.text = Idioma.t("h_mejor") % [int(m["volteos"]), seg / 60, seg % 60]

# AVISO DEL NIVEL AL EMPEZAR
func mensaje(texto: String) -> void:
	_mensaje.text = texto
	_losa_mensaje.visible = texto != ""
	if texto != "":
		_losa_mensaje.modulate.a = 0.0
		var tw := _losa_mensaje.create_tween()
		tw.tween_interval(0.5)
		tw.tween_property(_losa_mensaje, "modulate:a", 1.0, 0.5).set_trans(Tween.TRANS_SINE)

# PISTA CORTA DEL MOMENTO (FALTA HIELO, TAMAÑO, CÓMO MOVERSE)
func ayuda(texto: String) -> void:
	_ayuda.text = texto
	_losa_ayuda.visible = texto != ""

# PLACA DEL CENTRO: TE CAÍSTE, ATASCADO, SE ACABÓ EL TIEMPO.
# LA PRIMERA LÍNEA VA GRANDE Y LA SEGUNDA PEQUEÑA. LA PLACA CAE, REBOTA Y SE QUIEBRA
func aviso(texto: String) -> void:
	if texto == "":
		_capa_derrota.visible = false
		return
	var partes := texto.split("\n", false, 1)
	_aviso.text = partes[0]
	_sub_aviso.text = partes[1] if partes.size() > 1 else ""
	_sub_aviso.visible = _sub_aviso.text != ""
	_capa_derrota.visible = true
	_capa_derrota.modulate.a = 0.0
	_losa_derrota.sanar()
	await get_tree().process_frame   # LA PLACA YA TIENE SU TAMAÑO
	_losa_derrota.pivot_offset = _losa_derrota.size / 2.0
	_losa_derrota.rotation = deg_to_rad(-1.5)
	var y := _losa_derrota.position.y
	_losa_derrota.position.y = y - 40.0
	var tw := create_tween().set_parallel()
	tw.tween_property(_capa_derrota, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_losa_derrota, "position:y", y, 0.4).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await tw.finished
	if _capa_derrota.visible:
		_losa_derrota.agrietar(0)
		_losa_derrota.agrietar(1)

# DEJA LA PANTALLA LIMPIA PARA EMPEZAR UN NIVEL
func limpiar() -> void:
	mensaje("")
	ayuda("")
	aviso("")
	_ganadas = 3
	_losa_volteos.sanar()
	victoria.ocultar()

# BARRA FINA DENTRO DE LA PLACA DE MOVIMIENTOS: SE LLENA HASTA EL PAR; LO QUE SE PASA VA EN NARANJA
class Medidor extends Control:
	var _volteos := 0
	var _par := 1

	func _init() -> void:
		custom_minimum_size = Vector2(0, 8)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func poner(volteos: int, par: int) -> void:
		_volteos = volteos
		_par = maxi(par, 1)
		queue_redraw()

	func _draw() -> void:
		var tope := _par * 1.5   # HASTA AQUÍ VA LA BARRA: LA SEGUNDA ESTRELLA
		var ancho := size.x
		var alto := size.y
		draw_rect(Rect2(0, 0, ancho, alto), Color(Losa.TINTA, 0.1))
		var en_par := ancho * _par / tope
		var lleno := ancho * minf(_volteos, tope) / tope
		draw_rect(Rect2(0, 0, minf(lleno, en_par), alto), Color(0.3, 0.62, 0.95))
		if lleno > en_par:
			draw_rect(Rect2(en_par, 0, lleno - en_par, alto), Color(0.95, 0.55, 0.2))
		# LA MARCA DEL PAR
		draw_rect(Rect2(en_par - 1, -3, 2, alto + 6), Color(Losa.TINTA, 0.6))
