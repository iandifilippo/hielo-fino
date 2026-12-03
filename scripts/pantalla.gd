class_name Pantalla
extends RefCounted

# PANTALLA COMPLETA O VENTANA. SE CAMBIA CON F11 O EN AJUSTES Y SE GUARDA EN user://ajustes.cfg
# (EL MISMO ARCHIVO DEL VOLUMEN Y EL IDIOMA)

const RUTA := "user://ajustes.cfg"

static func completa() -> bool:
	return DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN

static func alternar() -> void:
	poner(not completa())

static func poner(valor: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if valor else DisplayServer.WINDOW_MODE_WINDOWED)
	var cfg := ConfigFile.new()
	cfg.load(RUTA)   # SE LEE ANTES PARA NO BORRAR LO DEMÁS
	cfg.set_value("general", "pantalla_completa", valor)
	cfg.save(RUTA)

# AL ABRIR EL JUEGO SE PONE COMO QUEDÓ LA ÚLTIMA VEZ
static func aplicar_guardado() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(RUTA) == OK and bool(cfg.get_value("general", "pantalla_completa", false)):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
