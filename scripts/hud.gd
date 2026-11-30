class_name HUD
extends CanvasLayer

# TODA LA INTERFAZ DE LA PARTIDA VIVE AQUÍ.
# juego.gd NO TOCA LOS LABELS: SOLO LLAMA A ESTOS MÉTODOS.
# ASÍ SE PUEDE REDISEÑAR LA INTERFAZ SIN ENTRAR EN LAS REGLAS DEL JUEGO.

# LOS DOS QUE TIENEN SCRIPT PROPIO SE DEJAN A LA VISTA
@onready var reloj: Reloj = $Tiempo
@onready var victoria: Victoria = $Victoria

@onready var _titulo: Label = $Titulo
@onready var _info: Label = $Info
@onready var _mensaje: Label = $Mensaje
@onready var _ayuda: Label = $Ayuda
@onready var _progreso: Label = $Progreso
@onready var _aviso: Label = $Aviso

# ARRIBA A LA IZQUIERDA: QUÉ NIVEL SE ESTÁ JUGANDO
func titulo(pack: String, numero: int, nombre: String) -> void:
	_titulo.text = "%s %d: %s" % [pack, numero, nombre]

# ARRIBA A LA DERECHA: NIVEL ACTUAL SOBRE EL TOTAL
func progreso(actual: int, total: int) -> void:
	_progreso.text = "Nivel %d / %d" % [actual, total]

# VOLTEOS QUE LLEVA Y LOS QUE DAN TRES ESTRELLAS
func info(volteos: int, par: int) -> void:
	_info.text = "Volteos: %d   (par: %d)" % [volteos, par]

# AVISO NARANJA AL EMPEZAR EL NIVEL
func mensaje(texto: String) -> void:
	_mensaje.text = texto

# PISTA QUE SALE SI EL JUGADOR SE QUEDA QUIETO
func ayuda(texto: String) -> void:
	_ayuda.text = texto

# TEXTO GRANDE EN EL CENTRO: TE CAÍSTE, SE ACABÓ EL TIEMPO
func aviso(texto: String) -> void:
	_aviso.text = texto

# DEJA LA PANTALLA LIMPIA PARA EMPEZAR UN NIVEL
func limpiar() -> void:
	_mensaje.text = ""
	_ayuda.text = ""
	_aviso.text = ""
	victoria.ocultar()
