class_name Fundido
extends ColorRect

# PANTALLA OSCURA PARA ENTRAR Y SALIR DE LAS ESCENAS.
# AL CARGAR EL JUEGO SE TRABA UN MOMENTO: ASÍ ESE MOMENTO PASA CON LA PANTALLA OSCURA Y NO SE VE

func _ready() -> void:
	color = Color(0.02, 0.04, 0.1)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)   # OCUPA TODA LA PANTALLA
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS   # TAMBIÉN FUNCIONA CON EL JUEGO EN PAUSA

func oscurecer() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP   # MIENTRAS SE OSCURECE NO SE PUEDE HACER CLIC
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.2)
	await tw.finished

func aclarar() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.35)
