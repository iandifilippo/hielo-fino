class_name Estilo
extends RefCounted

# ESTILO DE LOS BOTONES: HIELO CON BORDES REDONDOS

# CADA MODO TIENE SU COLOR: SE USA EN SU TARJETA, EN EL CANTO DE LAS PLACAS DEL HUD, EN EL TÍTULO DE SU LISTA Y EN SUS NIVELES
const COLOR_MODO := {
	"facil": Color(0.6, 0.88, 1.0), "intermedio": Color(0.35, 0.72, 1.0), "dificil": Color(0.5, 0.55, 1.0),
	"reto": Color(1.0, 0.8, 0.35), "extension": Color(0.45, 0.9, 0.6), "troll": Color(0.82, 0.55, 1.0),
	"pruebas": Color(0.35, 0.9, 0.85), "mios": Color(1.0, 0.65, 0.4), "editor": Color(1.0, 0.65, 0.4),
}


static func caja(fondo: Color, borde: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fondo
	s.border_color = borde
	s.set_border_width_all(2)
	s.set_corner_radius_all(14)
	s.content_margin_left = 16
	s.content_margin_right = 16
	return s

static func boton(b: Button, tam := 26) -> void:
	b.add_theme_stylebox_override("normal", caja(Color(0.12, 0.22, 0.4), Color(0.45, 0.7, 1.0)))
	b.add_theme_stylebox_override("hover", caja(Color(0.18, 0.32, 0.55), Color(0.75, 0.9, 1.0)))
	b.add_theme_stylebox_override("pressed", caja(Color(0.08, 0.16, 0.3), Color(0.45, 0.7, 1.0)))
	b.add_theme_stylebox_override("disabled", caja(Color(0.1, 0.13, 0.2), Color(0.25, 0.3, 0.4)))
	var foco := caja(Color(0, 0, 0, 0), Color(0.9, 0.97, 1.0))
	foco.draw_center = false
	foco.set_border_width_all(3)
	b.add_theme_stylebox_override("focus", foco)
	b.add_theme_font_size_override("font_size", tam)
	b.add_theme_color_override("font_color", Color(0.9, 0.96, 1.0))
	b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	# EL BOTÓN CRECE UN POQUITO CUANDO EL RATÓN O EL FOCO ESTÁN ENCIMA
	b.mouse_entered.connect(_escalar.bind(b, 1.05))
	b.mouse_exited.connect(_escalar.bind(b, 1.0))
	b.focus_entered.connect(_escalar.bind(b, 1.05))
	b.focus_exited.connect(_escalar.bind(b, 1.0))
	b.button_down.connect(_escalar.bind(b, 0.96))
	b.button_up.connect(_escalar.bind(b, 1.05))
	# SI EL MENÚ LE CAMBIA EL TAMAÑO, EL CENTRO SE VUELVE A CALCULAR (SI NO, EL BOTÓN QUEDA CORRIDO)
	b.resized.connect(_centrar.bind(b))

static func _centrar(b: Button) -> void:
	if is_instance_valid(b):
		b.pivot_offset = b.size / 2.0

static func _escalar(b: Button, cuanto: float) -> void:
	if not is_instance_valid(b) or not b.is_inside_tree():
		return
	b.pivot_offset = b.size / 2.0
	b.create_tween().tween_property(b, "scale", Vector2(cuanto, cuanto), 0.12).set_trans(Tween.TRANS_SINE)

# PANEL OSCURO Y TRANSPARENTE CON ESQUINAS SUAVES: PARA EL HUD, LA PAUSA Y LA VICTORIA.
# DEJA VER EL JUEGO DETRÁS Y COMBINA CON LOS BOTONES
static func placa() -> StyleBoxFlat:
	var s := caja(Color(0.04, 0.08, 0.18, 0.62), Color(0.55, 0.75, 1.0, 0.35))
	s.set_border_width_all(1)
	s.content_margin_left = 20
	s.content_margin_right = 20
	s.content_margin_top = 10
	s.content_margin_bottom = 12
	return s
