class_name Pausa
extends Control

# MENÚ DE PAUSA: SE ABRE CON ESC. MIENTRAS ESTÁ ABIERTO EL JUEGO SE QUEDA QUIETO

signal reiniciar
signal salir

var _continuar: Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # ESTE MENÚ SIGUE FUNCIONANDO CON EL JUEGO EN PAUSA
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)   # OCUPA TODA LA PANTALLA
	visible = false

	var fondo := ColorRect.new()
	fondo.color = Color(0.02, 0.04, 0.1, 0.65)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)

	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(centro)

	var placa := PanelContainer.new()
	placa.add_theme_stylebox_override("panel", Estilo.placa())
	centro.add_child(placa)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 18)
	placa.add_child(caja)

	var titulo := Label.new()
	titulo.text = Idioma.t("pausa")
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 56)
	titulo.add_theme_color_override("font_color", Color(0.8, 0.93, 1.0))
	titulo.add_theme_constant_override("outline_size", 12)
	titulo.add_theme_color_override("font_outline_color", Color(0.1, 0.25, 0.5))
	caja.add_child(titulo)

	_continuar = _boton(Idioma.t("continuar"), cerrar)
	caja.add_child(_continuar)
	caja.add_child(_boton(Idioma.t("reiniciar"), _on_reiniciar))
	caja.add_child(_boton(Idioma.t("menu_principal"), _on_salir))
	var pista := Label.new()
	pista.text = Idioma.t("esc_otra_vez")
	pista.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pista.add_theme_font_size_override("font_size", 18)
	pista.modulate = Color(0.75, 0.88, 1.0)
	caja.add_child(pista)
	var controles := Label.new()
	controles.text = Idioma.t("controles")
	controles.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controles.add_theme_font_size_override("font_size", 16)
	controles.modulate = Color(0.75, 0.88, 1.0, 0.8)
	caja.add_child(controles)

func _boton(texto: String, accion: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(320, 64)
	Estilo.boton(b)
	b.pressed.connect(accion)
	return b

func abrir() -> void:
	visible = true
	# APARECE SUAVE EN VEZ DE SALIR DE GOLPE
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_SINE)
	get_tree().paused = true
	_continuar.grab_focus()

func cerrar() -> void:
	visible = false
	get_tree().paused = false

func _on_reiniciar() -> void:
	cerrar()
	reiniciar.emit()

func _on_salir() -> void:
	cerrar()
	salir.emit()

# ESC DOS VECES SALE AL MENÚ: EL PRIMERO ABRE LA PAUSA Y EL SEGUNDO SALE
func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_salir()
