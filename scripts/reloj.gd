class_name Reloj
extends Label

# RELOJ DEL HUD. CON LÍMITE CUENTA HACIA ATRÁS (MODO RETO)

var limite := 0.0
var color_normal := Color.WHITE   # EL HUD LO CAMBIA A TINTA OSCURA (VA SOBRE HIELO)
var _ultimo := -1

func mostrar(tiempo: float) -> void:
	var seg := int(tiempo)
	if limite > 0.0:
		seg = ceili(maxf(limite - tiempo, 0.0))
	# SOLO SE REESCRIBE CUANDO CAMBIA EL SEGUNDO
	var clave := seg * 10000 + int(limite)
	if clave == _ultimo:
		return
	_ultimo = clave
	text = "%d:%02d" % [seg / 60, seg % 60]
	# ROJO EN LOS ÚLTIMOS 10 SEGUNDOS
	if limite > 0.0 and limite - tiempo <= 10.0:
		add_theme_color_override("font_color", Color(0.85, 0.2, 0.15))
	else:
		add_theme_color_override("font_color", color_normal)

func se_acabo(tiempo: float) -> bool:
	return limite > 0.0 and tiempo >= limite
