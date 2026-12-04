class_name HUD
extends CanvasLayer

# TODA LA INTERFAZ DE LA PARTIDA VIVE AQUÍ.
# juego.gd NO TOCA LOS LABELS: SOLO LLAMA A ESTOS MÉTODOS.
# ASÍ SE PUEDE REDISEÑAR LA INTERFAZ SIN ENTRAR EN LAS REGLAS DEL JUEGO.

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
var _derrota: HBoxContainer   # BOTONES QUE SALEN AL PERDER
var _teclas: Label            # RECORDATORIO DE TECLAS, ABAJO Y TENUE

# DOS PANELES TRANSPARENTES ARRIBA: EL NIVEL A LA IZQUIERDA Y EL TIEMPO A LA DERECHA
func _ready() -> void:
	_placa([_titulo, _info], false)
	_placa([reloj, _progreso], true)
	_titulo.add_theme_font_size_override("font_size", 28)
	_info.add_theme_font_size_override("font_size", 20)
	reloj.add_theme_font_size_override("font_size", 40)
	_progreso.add_theme_font_size_override("font_size", 20)
	for l in [_mensaje, _ayuda]:
		l.add_theme_font_size_override("font_size", 22)
	_mensaje.offset_top = 120
	_ayuda.offset_top = 156
	_aviso.add_theme_font_size_override("font_size", 44)
	_crear_derrota()
	_teclas = Label.new()
	_teclas.text = Idioma.t("teclas")
	_teclas.add_theme_font_size_override("font_size", 16)
	_teclas.add_theme_color_override("font_color", Color(0.8, 0.9, 1.0))
	_teclas.add_theme_constant_override("outline_size", 6)
	_teclas.add_theme_color_override("font_outline_color", Color(0.03, 0.06, 0.14))
	_teclas.modulate.a = 0.45
	_teclas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_teclas.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_teclas.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_teclas.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_teclas.offset_right = -20
	_teclas.offset_bottom = -14
	add_child(_teclas)
	# EL AVISO GRANDE (TE CAÍSTE, SE ACABÓ EL TIEMPO) RESPIRA PARA LLAMAR LA ATENCIÓN
	var tw := _aviso.create_tween().set_loops()
	tw.tween_property(_aviso, "modulate", Color(1.0, 0.9, 0.75), 0.6).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_aviso, "modulate", Color(1, 1, 1), 0.6).set_trans(Tween.TRANS_SINE)

# AL PERDER SALEN DOS BOTONES DEBAJO DEL AVISO: OTRA VEZ O VOLVER AL MENÚ
func _crear_derrota() -> void:
	_derrota = HBoxContainer.new()
	_derrota.alignment = BoxContainer.ALIGNMENT_CENTER
	_derrota.add_theme_constant_override("separation", 12)
	_derrota.anchor_top = 0.3
	_derrota.anchor_bottom = 0.3
	_derrota.anchor_right = 1.0
	_derrota.offset_top = 150
	_derrota.offset_bottom = 206
	_derrota.visible = false
	add_child(_derrota)
	for par in [["reintentar", reintentar], ["menu", al_menu]]:
		var b := Button.new()
		b.text = Idioma.t(par[0])
		b.custom_minimum_size = Vector2(190, 54)
		Estilo.boton(b, 22)
		b.pressed.connect((par[1] as Signal).emit)
		_derrota.add_child(b)

func derrota() -> void:
	_derrota.visible = true
	_derrota.modulate.a = 0.0
	var tw := _derrota.create_tween()
	tw.tween_interval(0.25)
	tw.tween_property(_derrota, "modulate:a", 1.0, 0.3)
	(_derrota.get_child(0) as Button).grab_focus()

# METE LOS TEXTOS EN UNA PLACA DE HIELO OSCURO, PEGADA A LA ESQUINA DE ARRIBA
func _placa(textos: Array, derecha: bool) -> void:
	var placa := PanelContainer.new()
	placa.add_theme_stylebox_override("panel", Estilo.placa())
	placa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if derecha:
		placa.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		placa.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		placa.offset_right = -16
	else:
		placa.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
		placa.offset_left = 16
	placa.offset_top = 14
	add_child(placa)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 0)
	placa.add_child(caja)
	for t in textos:
		var l := t as Label
		l.reparent(caja, false)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if derecha else HORIZONTAL_ALIGNMENT_LEFT
	move_child(placa, 0)

# ARRIBA A LA IZQUIERDA: QUÉ NIVEL SE ESTÁ JUGANDO
func titulo(pack: String, numero: int, nombre: String) -> void:
	_titulo.text = "%s %d: %s" % [pack, numero, nombre]
	# EL NOMBRE DEL NIVEL APARECE SUAVE
	_titulo.self_modulate.a = 0.0
	_titulo.create_tween().tween_property(_titulo, "self_modulate:a", 1.0, 0.6).set_trans(Tween.TRANS_SINE)

# ARRIBA A LA DERECHA: NIVEL ACTUAL SOBRE EL TOTAL
func progreso(actual: int, total: int) -> void:
	_progreso.text = Idioma.t("nivel_de") % [actual, total]

# VOLTEOS QUE LLEVA Y LOS QUE DAN TRES ESTRELLAS
func info(volteos: int, par: int) -> void:
	_info.text = Idioma.t("volteos") % [volteos, par]
	# CADA VOLTEO EL CONTADOR DA UN BRINQUITO; SI YA SE PASÓ DEL PAR, SE PONE NARANJA
	_info.add_theme_color_override("font_color", Color(1.0, 0.75, 0.45) if volteos > par else Color.WHITE)
	if volteos > 0:
		_info.pivot_offset = Vector2(0, _info.size.y / 2.0)
		_info.scale = Vector2(1.12, 1.12)
		_info.create_tween().tween_property(_info, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# AVISO NARANJA AL EMPEZAR EL NIVEL
func mensaje(texto: String) -> void:
	_mensaje.text = texto
	if texto != "":
		_mensaje.self_modulate.a = 0.0
		var tw := _mensaje.create_tween()
		tw.tween_interval(0.5)
		tw.tween_property(_mensaje, "self_modulate:a", 1.0, 0.5).set_trans(Tween.TRANS_SINE)

# PISTA QUE SALE SI EL JUGADOR SE QUEDA QUIETO
func ayuda(texto: String) -> void:
	_ayuda.text = texto

# TEXTO GRANDE EN EL CENTRO: TE CAÍSTE, SE ACABÓ EL TIEMPO. APARECE CON UN SALTITO, NO DE GOLPE
func aviso(texto: String) -> void:
	_aviso.text = texto
	if texto == "":
		return
	_aviso.pivot_offset = _aviso.size / 2.0
	_aviso.self_modulate.a = 0.0
	_aviso.scale = Vector2(0.85, 0.85)
	var tw := _aviso.create_tween().set_parallel()
	tw.tween_property(_aviso, "self_modulate:a", 1.0, 0.35).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_aviso, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# DEJA LA PANTALLA LIMPIA PARA EMPEZAR UN NIVEL
func limpiar() -> void:
	_mensaje.text = ""
	_ayuda.text = ""
	_aviso.text = ""
	_derrota.visible = false
	victoria.ocultar()
