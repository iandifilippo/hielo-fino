extends Node

# MÚSICA DE FONDO. ES UN AUTOLOAD («Musica» EN project.godot): SIGUE SONANDO AL CAMBIAR DE ESCENA.
# BUSES (default_bus_layout.tres): «Musica» PARA LA CANCIÓN Y «Efectos» PARA LOS SONIDOS.
#
# PARA EL CONTROL DE VOLUMEN DE OPCIONES (VALORES DE 0.0 A 1.0, SE GUARDAN SOLOS):
#   Musica.poner_volumen_musica(slider.value)     Musica.volumen_musica()
#   Musica.poner_volumen_efectos(slider.value)    Musica.volumen_efectos()
#
# DENTRO DE CUALQUIER ESCENA (MENÚ Y NIVELES): TECLAS - Y + SUBEN Y BAJAN LA MÚSICA, M LA SILENCIA.
# ABAJO A LA IZQUIERDA SALE EL VOLUMEN. LA SEÑAL volumen_musica_cambiado AVISA AL SLIDER DE OPCIONES.
#
# PARA AGREGAR MÁS CANCIONES: PONER EL .ogg O .mp3 EN res://musica/ Y AÑADIR SU RUTA A PISTAS.
# CON UNA SOLA PISTA SE REPITE EN BUCLE; CON VARIAS SUENAN UNA TRAS OTRA Y VUELVEN A EMPEZAR.

signal volumen_musica_cambiado(valor: float)

const PISTAS := ["res://musica/calma.ogg"]
const VOLUMEN_BASE := -8.0      # dB DEL REPRODUCTOR; EL VOLUMEN DE OPCIONES VA EN EL BUS
const RUTA_AJUSTES := "user://ajustes.cfg"
const PASO := 0.1               # CUÁNTO SUBE O BAJA CON CADA TECLA

var _jugador: AudioStreamPlayer
var _indice := 0
var _musica := 1.0
var _efectos := 1.0
var _antes_de_silenciar := 1.0
var _etiqueta: Label
var _anim_etiqueta: Tween

func _ready() -> void:
	Pantalla.aplicar_guardado()   # ESTE NODO VIVE DESDE QUE ABRE EL JUEGO: BUEN SITIO PARA ESTO
	_cargar_ajustes()
	_aplicar("Musica", _musica)
	_aplicar("Efectos", _efectos)
	_jugador = AudioStreamPlayer.new()
	_jugador.bus = "Musica"
	_jugador.finished.connect(_siguiente)
	add_child(_jugador)
	_crear_indicador()
	_tocar(0)

# ---------- CONTROL DE VOLUMEN CON EL TECLADO ----------

func _unhandled_input(event: InputEvent) -> void:
	var tecla := event as InputEventKey
	if tecla == null or not tecla.pressed or tecla.echo:
		return
	match tecla.keycode:
		KEY_F11:
			Pantalla.alternar()
		KEY_MINUS, KEY_KP_SUBTRACT:
			poner_volumen_musica(snappedf(_musica - PASO, PASO))
			_mostrar_volumen()
		KEY_PLUS, KEY_EQUAL, KEY_KP_ADD:
			poner_volumen_musica(snappedf(_musica + PASO, PASO))
			_mostrar_volumen()
		KEY_M:
			if _musica > 0.001:
				_antes_de_silenciar = _musica
				poner_volumen_musica(0.0)
			else:
				poner_volumen_musica(_antes_de_silenciar)
			_mostrar_volumen()

# PLACA PEQUEÑA ABAJO A LA IZQUIERDA (LA MISMA DEL HUD): SE VE TENUE Y SE ILUMINA UN MOMENTO AL CAMBIAR
var _placa: Losa

func _crear_indicador() -> void:
	var capa := CanvasLayer.new()
	capa.layer = 100
	add_child(capa)
	_placa = Losa.new()
	_placa.grosor = 5.0
	_placa.astilla = 7.0
	_placa.semilla = 19
	_placa.margenes(12, 4, 14, 6)
	_placa.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_placa.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_placa.offset_left = 20.0
	_placa.offset_bottom = -14.0
	capa.add_child(_placa)
	_etiqueta = Label.new()
	_etiqueta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_etiqueta.add_theme_font_size_override("font_size", 15)
	_etiqueta.add_theme_color_override("font_color", Color(Losa.TINTA, 0.75))
	_placa.add_child(_etiqueta)
	_actualizar_texto()
	_placa.modulate.a = 0.75

# EL EDITOR USA TODA LA PANTALLA: AHÍ LA PLACA DEL VOLUMEN SE ESCONDE
func ver_indicador(ver: bool) -> void:
	if _placa:
		_placa.visible = ver

func _actualizar_texto() -> void:
	var texto := Idioma.t("silenciada") if _musica <= 0.001 else "%d %%" % roundi(_musica * 100.0)
	_etiqueta.text = Idioma.t("musica_vol") % texto

# AL CAMBIAR DE IDIOMA EN AJUSTES
func refrescar_texto() -> void:
	if _etiqueta:
		_actualizar_texto()

func _mostrar_volumen() -> void:
	_actualizar_texto()
	if _anim_etiqueta and _anim_etiqueta.is_valid():
		_anim_etiqueta.kill()
	_placa.modulate.a = 1.0
	_anim_etiqueta = create_tween()
	_anim_etiqueta.tween_interval(1.5)
	_anim_etiqueta.tween_property(_placa, "modulate:a", 0.75, 0.8)

# ---------- VOLUMEN (PARA LAS OPCIONES) ----------

func volumen_musica() -> float:
	return _musica

func volumen_efectos() -> float:
	return _efectos

func poner_volumen_musica(v: float) -> void:
	_musica = clampf(v, 0.0, 1.0)
	_aplicar("Musica", _musica)
	_guardar_ajustes()
	if _etiqueta:
		_actualizar_texto()
	volumen_musica_cambiado.emit(_musica)

func poner_volumen_efectos(v: float) -> void:
	_efectos = clampf(v, 0.0, 1.0)
	_aplicar("Efectos", _efectos)
	_guardar_ajustes()

func _aplicar(bus: String, lineal: float) -> void:
	var i := AudioServer.get_bus_index(bus)
	if i < 0:
		return
	AudioServer.set_bus_mute(i, lineal <= 0.001)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(lineal, 0.001)))

func _cargar_ajustes() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(RUTA_AJUSTES) == OK:
		_musica = float(cfg.get_value("audio", "musica", 1.0))
		_efectos = float(cfg.get_value("audio", "efectos", 1.0))

func _guardar_ajustes() -> void:
	var cfg := ConfigFile.new()
	cfg.load(RUTA_AJUSTES)   # SE LEE ANTES PARA NO BORRAR EL IDIOMA QUE TAMBIÉN VIVE AQUÍ
	cfg.set_value("audio", "musica", _musica)
	cfg.set_value("audio", "efectos", _efectos)
	cfg.save(RUTA_AJUSTES)

# ---------- REPRODUCCIÓN ----------

func _tocar(i: int) -> void:
	if PISTAS.is_empty():
		return
	_indice = i % PISTAS.size()
	var ruta: String = PISTAS[_indice]
	if not ResourceLoader.exists(ruta):
		push_warning("Musica: no se encontró " + ruta)
		return
	var flujo: AudioStream = load(ruta)
	_poner_bucle(flujo, PISTAS.size() == 1)
	_jugador.stream = flujo
	# ENTRA CON UN FUNDIDO SUAVE
	_jugador.volume_db = -40.0
	_jugador.play()
	create_tween().tween_property(_jugador, "volume_db", VOLUMEN_BASE, 3.0)

func _siguiente() -> void:
	_tocar(_indice + 1)

# .ogg Y .mp3 USAN loop; .wav USA loop_mode Y NECESITA DÓNDE TERMINA EL BUCLE
func _poner_bucle(flujo: AudioStream, activo: bool) -> void:
	if flujo is AudioStreamWAV:
		var w := flujo as AudioStreamWAV
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD if activo else AudioStreamWAV.LOOP_DISABLED
		var bytes := 2 if w.format == AudioStreamWAV.FORMAT_16_BITS else 1
		if w.stereo:
			bytes *= 2
		w.loop_begin = 0
		w.loop_end = w.data.size() / bytes
	else:
		flujo.set("loop", activo)
