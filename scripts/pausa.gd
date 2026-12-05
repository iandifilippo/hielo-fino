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

	add_child(Estilo.velo(0.88))

	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(centro)
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 6)
	centro.add_child(caja)

	var titulo := Estilo.texto(Idioma.t("pausa").to_upper(), 48, Estilo.BLANCO, Estilo.TITULO)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caja.add_child(titulo)
	var aire := Control.new()
	aire.custom_minimum_size = Vector2(0, 14)
	caja.add_child(aire)

	_continuar = _boton(Idioma.t("continuar"), cerrar)
	caja.add_child(_continuar)
	caja.add_child(_boton(Idioma.t("reiniciar"), _on_reiniciar))
	caja.add_child(_boton(Idioma.t("menu_principal"), _on_salir))
	var aire2 := Control.new()
	aire2.custom_minimum_size = Vector2(0, 12)
	caja.add_child(aire2)
	var pista := Estilo.texto(Idioma.t("esc_otra_vez"), 15, Estilo.TENUE)
	pista.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caja.add_child(pista)
	var controles := Estilo.texto(Idioma.t("controles"), 14, Color(Estilo.TENUE, 0.6))
	controles.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caja.add_child(controles)

func _boton(texto: String, accion: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(300, 52)
	Estilo.boton(b, 22)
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
