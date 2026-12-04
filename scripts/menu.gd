extends Control

# MENÚ DE THIN ICE: PANTALLA PRINCIPAL, MODOS, SELECCIÓN DE NIVEL Y AJUSTES.
# TODO SE ARMA AQUÍ CON CÓDIGO, CON LOS MISMOS BOTONES DE HIELO DEL JUEGO (estilo.gd)

# EL JUEGO SE CARGA AL ABRIR EL MENÚ Y NO AL HACER CLIC
const JUEGO := preload("res://escenas/juego.tscn")
const MODOS := ["facil", "intermedio", "dificil", "reto", "extension", "troll", "pruebas", "mios"]
const TITULO := "THIN ICE"
# CADA MODO TIENE SU COLOR: SE USA EN SU TARJETA, EN EL TÍTULO DE SU LISTA Y EN SUS NIVELES
const COLOR_MODO := {
	"facil": Color(0.6, 0.88, 1.0), "intermedio": Color(0.35, 0.72, 1.0), "dificil": Color(0.5, 0.55, 1.0),
	"reto": Color(1.0, 0.8, 0.35), "extension": Color(0.45, 0.9, 0.6), "troll": Color(0.82, 0.55, 1.0),
	"pruebas": Color(0.35, 0.9, 0.85), "mios": Color(1.0, 0.65, 0.4),
}
const BARRA_ABAJO := 44.0   # FRANJA LIBRE ABAJO: AHÍ VIVE EL TEXTO DEL VOLUMEN (musica.gd)

static var _niveles_desde := "modos"   # A QUÉ PANTALLA VUELVE LA LISTA DE NIVELES (MIS NIVELES SE ABRE DESDE LA PRINCIPAL)
static var _abrir_ajustes := false   # AL CAMBIAR DE IDIOMA EL MENÚ SE RECARGA Y VUELVE A AJUSTES

var fundido: Fundido
var _degradado: Gradient
var _pantallas := {}          # NOMBRE -> PANTALLA
var _foco := {}               # NOMBRE -> EL BOTÓN QUE TOMA EL FOCO AL ABRIRLA
var _actual := ""
var _rejilla_niveles: GridContainer
var _scroll_niveles: ScrollContainer
var _titulo_niveles: Label
var _nombre_nivel: Label
var _vol_musica: Label
var _vol_efectos: Label
var _caja: VBoxContainer
var _fila_mios: HBoxContainer   # BOTONES QUE SOLO SALEN EN "MIS NIVELES"
var _elegido := -1              # EL NIVEL SOBRE EL QUE ESTÁ EL MOUSE O EL FOCO
var _boton_pantalla: Button
var _titulo: Label
var _lema: Control
var _botones_opcion := {}       # NOMBRE DE LA OPCIÓN -> SU BOTÓN EN AJUSTES
var _boton_borrar: Button
var _boton_piel: Button
var _piel_vista := 0            # LA PIEL QUE SE ESTÁ MOSTRANDO EN EL BOTÓN (PUEDE ESTAR BLOQUEADA)
var _borrar_armado := false     # BORRAR EL PROGRESO PIDE DOS CLICS

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_crear_fondo()
	_crear_nieve()

	# LA CAJA VA SUELTA (NO DENTRO DE UN CONTENEDOR): ASÍ _ajustar PUEDE ACHICARLA Y CENTRARLA.
	# UN CONTENEDOR LE DEVOLVERÍA EL TAMAÑO NORMAL Y EL MENÚ SE SALDRÍA DE LA PANTALLA
	var caja := VBoxContainer.new()
	caja.alignment = BoxContainer.ALIGNMENT_CENTER
	caja.add_theme_constant_override("separation", 10)
	add_child(caja)
	_caja = caja
	get_viewport().size_changed.connect(_ajustar)
	# CUANDO CAMBIA LO QUE HAY ADENTRO (OTRA PANTALLA, MÁS NIVELES) SE VUELVE A MEDIR
	caja.minimum_size_changed.connect(_ajustar)

	_titulo = _crear_titulo()
	caja.add_child(_titulo)
	_lema = _crear_lema()
	caja.add_child(_lema)

	_pantallas["principal"] = _pantalla_principal()
	_pantallas["modos"] = _pantalla_modos()
	_pantallas["niveles"] = _pantalla_niveles()
	_pantallas["ajustes"] = _pantalla_ajustes()
	for p in _pantallas.values():
		p.visible = false
		caja.add_child(p)

	# AL SALIR DE UN NIVEL SE VUELVE A SU LISTA. AL CAMBIAR EL IDIOMA, A AJUSTES
	if Niveles.volver_a_niveles:
		Niveles.volver_a_niveles = false
		# SE VUELVE A LA LISTA SIN OLVIDAR DESDE DÓNDE SE HABÍA ABIERTO
		_llenar_niveles()
		_mostrar("niveles")
	elif _abrir_ajustes:
		_abrir_ajustes = false
		_mostrar("ajustes")
	else:
		_mostrar("principal")

	# VA DE ÚLTIMO PARA QUEDAR ENCIMA DE TODO
	fundido = Fundido.new()
	add_child(fundido)
	await _precalentar_juego()
	fundido.aclarar()

# ---------- PANTALLAS ----------

func _pantalla_principal() -> Control:
	var v := _columna(14)
	v.add_child(_espacio(6))
	var jugar := _boton(Idioma.t("jugar"), _mostrar.bind("modos"), Vector2(520, 80), 36)
	_destacar(jugar, Color(0.45, 0.8, 1.0))
	v.add_child(jugar)
	var rejilla := HBoxContainer.new()
	rejilla.alignment = BoxContainer.ALIGNMENT_CENTER
	rejilla.add_theme_constant_override("separation", 14)
	v.add_child(rejilla)
	rejilla.add_child(_boton_doble(Idioma.t("creativo"), Idioma.t("desc_mios"), _abrir_mios, COLOR_MODO["mios"]))
	rejilla.add_child(_boton_doble(Idioma.t("ajustes"), Idioma.t("desc_ajustes"), _mostrar.bind("ajustes"), Color(0.6, 0.75, 0.95)))
	v.add_child(_centrado(_boton(Idioma.t("salir"), get_tree().quit, Vector2(200, 50), 22)))
	_foco["principal"] = jugar
	return v

# BOTÓN DE DOS RENGLONES: EL NOMBRE GRANDE Y UNA LÍNEA PEQUEÑA DEBAJO, CON EL COLOR DE LO QUE ABRE
func _boton_doble(arriba: String, abajo: String, accion: Callable, color: Color) -> Button:
	var b := _boton("", accion, Vector2(253, 80))
	_tenir(b, color)
	var dentro := _columna(0)
	dentro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dentro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dentro.add_child(_texto(arriba, 24))
	var linea := _texto(abajo, 15)
	linea.add_theme_color_override("font_color", color.lerp(Color.WHITE, 0.35))
	dentro.add_child(linea)
	b.add_child(dentro)
	return b

# PINTA UN BOTÓN CON UN COLOR: FONDO OSCURO DE ESE TONO Y BORDE CLARO
func _tenir(b: Button, color: Color) -> void:
	var fondo := Color(0.05, 0.09, 0.2).lerp(color, 0.2)
	fondo.a = 0.92
	b.add_theme_stylebox_override("normal", Estilo.caja(fondo, color.darkened(0.15)))
	b.add_theme_stylebox_override("hover", Estilo.caja(fondo.lerp(color, 0.18), color.lerp(Color.WHITE, 0.4)))
	b.add_theme_stylebox_override("pressed", Estilo.caja(fondo.darkened(0.25), color))

# EL BOTÓN MÁS IMPORTANTE DE LA PANTALLA: RELLENO DEL COLOR Y LETRA OSCURA
func _destacar(b: Button, color: Color) -> void:
	b.add_theme_stylebox_override("normal", Estilo.caja(color.darkened(0.1), color.lerp(Color.WHITE, 0.6)))
	b.add_theme_stylebox_override("hover", Estilo.caja(color.lerp(Color.WHITE, 0.25), Color.WHITE))
	b.add_theme_stylebox_override("pressed", Estilo.caja(color.darkened(0.3), color))
	for nombre in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(nombre, Color(0.04, 0.1, 0.24))

# UNA TARJETA POR MODO, CADA UNA DE SU COLOR: NOMBRE, DE QUÉ SE TRATA Y CUÁNTAS ESTRELLAS LLEVAS
func _pantalla_modos() -> Control:
	var v := _columna(16)
	v.add_child(_texto(Idioma.t("elige_modo"), 30))
	var rejilla := GridContainer.new()
	rejilla.columns = 4
	rejilla.add_theme_constant_override("h_separation", 14)
	rejilla.add_theme_constant_override("v_separation", 14)
	v.add_child(rejilla)
	for m in MODOS:
		var lista: Array = _lista_de(m)
		var color: Color = COLOR_MODO[m]
		var tarjeta := _boton("", _elegir_modo.bind(m), Vector2(270, 150))
		_tenir(tarjeta, color)
		var dentro := _columna(4)
		dentro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		dentro.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dentro.add_child(_texto(Idioma.t(m), 28))
		var desc := _texto(Idioma.t("desc_" + m), 16)
		desc.add_theme_color_override("font_color", color.lerp(Color.WHITE, 0.35))
		dentro.add_child(desc)
		var ganadas := Progreso.total(m, lista.size())
		var todas := lista.size() * 3
		var est := _texto("★ %d / %d" % [ganadas, todas], 18)
		est.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		dentro.add_child(est)
		dentro.add_child(_barra(ganadas / float(maxi(todas, 1)), color))
		tarjeta.add_child(dentro)
		rejilla.add_child(tarjeta)
		if not _foco.has("modos"):
			_foco["modos"] = tarjeta
	v.add_child(_centrado(_boton(Idioma.t("volver"), _mostrar.bind("principal"), Vector2(220, 52))))
	return v

# BARRITA DE AVANCE: QUÉ TANTO DEL MODO ESTÁ COMPLETO
func _barra(parte: float, color: Color) -> Control:
	var centro := CenterContainer.new()
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fondo := Panel.new()
	fondo.custom_minimum_size = Vector2(200, 8)
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var riel := Estilo.caja(Color(0, 0, 0, 0.35), Color(0, 0, 0, 0))
	riel.set_corner_radius_all(4)
	fondo.add_theme_stylebox_override("panel", riel)
	var lleno := Panel.new()
	lleno.size = Vector2(200.0 * clampf(parte, 0.0, 1.0), 8)
	lleno.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var relleno := Estilo.caja(color, color)
	relleno.set_corner_radius_all(4)
	relleno.set_border_width_all(0)
	lleno.add_theme_stylebox_override("panel", relleno)
	lleno.visible = parte > 0.0
	fondo.add_child(lleno)
	centro.add_child(fondo)
	return centro

func _pantalla_niveles() -> Control:
	var v := _columna(16)
	_titulo_niveles = _texto("", 34)
	v.add_child(_titulo_niveles)
	# LA REJILLA VA DENTRO DE UN SCROLL: SE VEN 3 FILAS Y EL RESTO SE BAJA CON LA RUEDA DEL MOUSE,
	# ARRASTRANDO LA BARRA O MOVIÉNDOSE CON LAS FLECHAS (EL SCROLL SIGUE AL BOTÓN ELEGIDO)
	_scroll_niveles = ScrollContainer.new()
	_scroll_niveles.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll_niveles.follow_focus = true
	v.add_child(_scroll_niveles)
	var margen := MarginContainer.new()   # AIRE PARA QUE LOS BOTONES PUEDAN CRECER AL PASAR EL MOUSE
	for lado in ["left", "right", "top", "bottom"]:
		margen.add_theme_constant_override("margin_" + lado, 8)
	margen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll_niveles.add_child(margen)
	_rejilla_niveles = GridContainer.new()
	_rejilla_niveles.add_theme_constant_override("h_separation", 10)
	_rejilla_niveles.add_theme_constant_override("v_separation", 10)
	margen.add_child(_rejilla_niveles)
	_nombre_nivel = _texto(" ", 22)
	_nombre_nivel.add_theme_color_override("font_color", Color(0.75, 0.88, 1.0))
	v.add_child(_nombre_nivel)
	# SOLO EN "MIS NIVELES": CREAR UNO NUEVO O BORRAR EL ELEGIDO
	_fila_mios = HBoxContainer.new()
	_fila_mios.alignment = BoxContainer.ALIGNMENT_CENTER
	_fila_mios.add_theme_constant_override("separation", 12)
	_fila_mios.add_child(_boton(Idioma.t("crear_nivel"), _abrir_editor, Vector2(220, 52), 22))
	_fila_mios.add_child(_boton(Idioma.t("borrar_nivel"), _borrar_elegido, Vector2(160, 52), 22))
	# COMPARTIR: EL NIVEL ELEGIDO SE COPIA COMO CÓDIGO, Y UN CÓDIGO COPIADO SE CONVIERTE EN NIVEL
	_fila_mios.add_child(_boton(Idioma.t("copiar_codigo"), _copiar_codigo, Vector2(200, 52), 22))
	_fila_mios.add_child(_boton(Idioma.t("importar_codigo"), _importar_codigo, Vector2(220, 52), 22))
	v.add_child(_fila_mios)
	v.add_child(_centrado(_boton(Idioma.t("volver"), _volver_de_niveles, Vector2(220, 56))))
	return v

# UN BLOQUE DE HIELO POR NIVEL, CON SU NÚMERO Y SUS ESTRELLAS. AL PASAR POR ENCIMA SALE EL NOMBRE
func _llenar_niveles() -> void:
	# SE SACAN YA DE LA REJILLA PARA QUE EL TAMAÑO DEL MENÚ SE CALCULE SIN ELLOS
	for hijo in _rejilla_niveles.get_children():
		_rejilla_niveles.remove_child(hijo)
		hijo.queue_free()
	var color: Color = COLOR_MODO.get(Niveles.pack, Color.WHITE)
	_titulo_niveles.text = Idioma.t(Niveles.pack)
	_titulo_niveles.add_theme_color_override("font_color", color.lerp(Color.WHITE, 0.3))
	_nombre_nivel.text = " "
	var lista := _lista_de(Niveles.pack)
	_elegido = -1
	_fila_mios.visible = Niveles.pack == "mios"
	if Niveles.pack == "mios" and lista.is_empty():
		_nombre_nivel.text = Idioma.t("sin_niveles")
		_foco["niveles"] = _fila_mios.get_child(0)
	# CON 30 NIVELES VAN 10 POR FILA (3 FILAS); CON MENOS, 6 POR FILA
	_rejilla_niveles.columns = 10 if lista.size() > 18 else 6
	# EL SCROLL MIDE LO QUE OCUPAN 3 FILAS (O MENOS SI NO HAY TANTAS); SI HAY MÁS, APARECE LA BARRA
	var columnas := _rejilla_niveles.columns
	var filas := ceili(lista.size() / float(columnas))
	var ancho := columnas * 84 + (columnas - 1) * 10 + 16
	var alto := mini(filas, 3) * 94 - 10 + 16
	if filas > 3:
		ancho += 18   # LA BARRA
		alto += 40    # SE ASOMA MEDIA FILA: ASÍ SE NOTA QUE HAY MÁS ABAJO
	_scroll_niveles.custom_minimum_size = Vector2(ancho, alto)
	_scroll_niveles.scroll_vertical = 0
	for i in lista.size():
		var datos: Dictionary = lista[i]
		var b := _boton("", _jugar_nivel.bind(i), Vector2(84, 84))
		_tenir(b, color)
		var dentro := _columna(0)
		dentro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		dentro.alignment = BoxContainer.ALIGNMENT_CENTER
		dentro.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dentro.add_child(_texto(str(i + 1), 30))
		var fila := HBoxContainer.new()
		fila.alignment = BoxContainer.ALIGNMENT_CENTER
		fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ganadas := Progreso.estrellas(Niveles.pack, i)
		for e in 3:
			var est := _texto("★", 14)
			est.add_theme_color_override("font_color", Color(1.0, 0.85, 0.25) if e < ganadas else Color(0.3, 0.4, 0.6))
			fila.add_child(est)
		dentro.add_child(fila)
		b.add_child(dentro)
		var nombre := "%s   ·   par %d" % [Idioma.nivel(datos["nombre"]), int(datos["par"])]
		# SI YA SE GANÓ, TAMBIÉN SALE LA MEJOR MARCA
		var marca := Progreso.marca(Niveles.pack, i)
		if not marca.is_empty():
			var seg := int(marca["tiempo"])
			nombre += "   ·   " + Idioma.t("mejor") % [int(marca["volteos"]), seg / 60, seg % 60]
		b.mouse_entered.connect(_al_senalar.bind(i, nombre))
		b.focus_entered.connect(_al_senalar.bind(i, nombre))
		_rejilla_niveles.add_child(b)
		if i == 0:
			_foco["niveles"] = b

func _al_senalar(i: int, nombre: String) -> void:
	_elegido = i
	_nombre_nivel.text = nombre

func _abrir_editor() -> void:
	await fundido.oscurecer()
	get_tree().change_scene_to_file("res://escenas/editor.tscn")

func _borrar_elegido() -> void:
	if Niveles.pack != "mios" or _elegido < 0:
		return
	MisNiveles.borrar(_elegido)
	_llenar_niveles()
	_ajustar.call_deferred()

func _copiar_codigo() -> void:
	if Niveles.pack != "mios" or _elegido < 0:
		return
	DisplayServer.clipboard_set(MisNiveles.codigo(_elegido))
	_nombre_nivel.text = Idioma.t("codigo_copiado")

func _importar_codigo() -> void:
	if not MisNiveles.importar(DisplayServer.clipboard_get()):
		_nombre_nivel.text = Idioma.t("codigo_malo")
		return
	_llenar_niveles()
	_nombre_nivel.text = Idioma.t("codigo_listo")
	_ajustar.call_deferred()

func _pantalla_ajustes() -> Control:
	var v := _columna(14)
	v.add_child(_texto(Idioma.t("ajustes"), 30))
	var rejilla := GridContainer.new()
	rejilla.columns = 2
	rejilla.add_theme_constant_override("h_separation", 14)
	rejilla.add_theme_constant_override("v_separation", 14)
	v.add_child(rejilla)
	var idioma := _boton("%s:  %s" % [Idioma.t("idioma"), Idioma.t("nombre_idioma")], _cambiar_idioma, Vector2(330, 56), 22)
	rejilla.add_child(idioma)
	_boton_pantalla = _boton("", _cambiar_pantalla, Vector2(330, 56), 22)
	rejilla.add_child(_boton_pantalla)
	_pintar_pantalla()
	# OPCIONES DE SÍ O NO (opciones.gd)
	for nombre in ["sacudida", "camara_lenta"]:
		var b := _boton("", _cambiar_opcion.bind(nombre), Vector2(330, 56), 22)
		_botones_opcion[nombre] = b
		rejilla.add_child(b)
	_pintar_opciones()
	_vol_musica = _texto("", 24)
	v.add_child(_fila_volumen(Idioma.t("musica"), _vol_musica, _mover_musica))
	_vol_efectos = _texto("", 24)
	v.add_child(_fila_volumen(Idioma.t("efectos"), _vol_efectos, _mover_efectos))
	_pintar_volumen()
	# COLOR DEL BLOQUE: CADA CLIC PASA AL SIGUIENTE; LOS QUE FALTAN DICEN CUÁNTAS ESTRELLAS PIDEN
	_boton_piel = _boton("", _cambiar_piel, Vector2(674, 52), 22)
	_piel_vista = Pieles.elegida()
	v.add_child(_centrado(_boton_piel))
	_pintar_piel()
	_boton_borrar = _boton(Idioma.t("borrar_progreso"), _borrar_progreso, Vector2(330, 50), 20)
	_tenir(_boton_borrar, Color(1.0, 0.45, 0.4))
	v.add_child(_centrado(_boton_borrar))
	v.add_child(_centrado(_boton(Idioma.t("volver"), _mostrar.bind("principal"), Vector2(220, 52))))
	_foco["ajustes"] = idioma
	return v

func _cambiar_piel() -> void:
	_piel_vista = (_piel_vista + 1) % Pieles.LISTA.size()
	Pieles.elegir(_piel_vista)   # SI ESTÁ BLOQUEADA NO CAMBIA NADA
	_pintar_piel()

func _pintar_piel() -> void:
	var piel: Dictionary = Pieles.LISTA[_piel_vista]
	var texto := "%s:  %s" % [Idioma.t("color_bloque"), Idioma.t(piel["id"])]
	if not Pieles.libre(_piel_vista):
		texto += "   (%s)" % (Idioma.t("pide_estrellas") % int(piel["estrellas"]))
	_boton_piel.text = texto
	_tenir(_boton_piel, piel["claro"] if Pieles.libre(_piel_vista) else Color(0.45, 0.5, 0.6))

func _centrado(c: Control) -> Control:
	var centro := CenterContainer.new()
	centro.add_child(c)
	return centro

func _cambiar_opcion(nombre: String) -> void:
	Opciones.alternar(nombre)
	_pintar_opciones()

func _pintar_opciones() -> void:
	for nombre in _botones_opcion:
		(_botones_opcion[nombre] as Button).text = "%s:  %s" % [Idioma.t("op_" + nombre), Idioma.t("si" if Opciones.activa(nombre) else "no")]

# EL PRIMER CLIC PREGUNTA; EL SEGUNDO BORRA ESTRELLAS Y MARCAS
func _borrar_progreso() -> void:
	if not _borrar_armado:
		_borrar_armado = true
		_boton_borrar.text = Idioma.t("borrar_seguro")
		return
	Progreso.borrar_todo()
	_abrir_ajustes = true
	get_tree().reload_current_scene()   # EL MENÚ SE VUELVE A ARMAR CON LAS ESTRELLAS EN CERO

func _fila_volumen(nombre: String, valor: Label, mover: Callable) -> Control:
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 14)
	var etiqueta := _texto(nombre, 24)
	etiqueta.custom_minimum_size = Vector2(160, 0)
	fila.add_child(etiqueta)
	fila.add_child(_boton("-", mover.bind(-0.1), Vector2(60, 52)))
	valor.custom_minimum_size = Vector2(90, 0)
	fila.add_child(valor)
	fila.add_child(_boton("+", mover.bind(0.1), Vector2(60, 52)))
	return fila

func _cambiar_pantalla() -> void:
	Pantalla.alternar()
	_pintar_pantalla()

func _pintar_pantalla() -> void:
	_boton_pantalla.text = "%s:  %s" % [Idioma.t("pantalla"), Idioma.t("si" if Pantalla.completa() else "no")]

func _mover_musica(cuanto: float) -> void:
	Musica.poner_volumen_musica(Musica.volumen_musica() + cuanto)
	_pintar_volumen()

func _mover_efectos(cuanto: float) -> void:
	Musica.poner_volumen_efectos(Musica.volumen_efectos() + cuanto)
	_pintar_volumen()

func _pintar_volumen() -> void:
	_vol_musica.text = "%d%%" % roundi(Musica.volumen_musica() * 100.0)
	_vol_efectos.text = "%d%%" % roundi(Musica.volumen_efectos() * 100.0)

# EL IDIOMA CAMBIA Y EL MENÚ SE VUELVE A ARMAR CON LOS TEXTOS NUEVOS
func _cambiar_idioma() -> void:
	Idioma.cambiar()
	Musica.refrescar_texto()
	_abrir_ajustes = true
	get_tree().reload_current_scene()

# ---------- NAVEGACIÓN ----------

# CAMBIA DE PANTALLA CON UN DESLIZ SUAVE DESDE ABAJO
func _mostrar(nombre: String) -> void:
	for n in _pantallas:
		_pantallas[n].visible = n == nombre
	_actual = nombre
	# SOLO LA PANTALLA PRINCIPAL LLEVA EL TÍTULO GRANDE Y EL LEMA; EN LAS DEMÁS SE ACHICA PARA DAR ESPACIO
	_titulo.add_theme_font_size_override("font_size", 84 if nombre == "principal" else 40)
	_lema.visible = nombre == "principal"
	if _borrar_armado:
		_borrar_armado = false
		_boton_borrar.text = Idioma.t("borrar_progreso")
	var p: Control = _pantallas[nombre]
	p.modulate.a = 0.0
	var tw := create_tween().set_parallel()
	tw.tween_property(p, "modulate:a", 1.0, 0.25)
	if _foco.has(nombre):
		(_foco[nombre] as Control).grab_focus.call_deferred()
	_ajustar.call_deferred()

# LA CAJA SE CENTRA EN LA VENTANA. SI NO CABE A LO ALTO O A LO ANCHO, SE ACHICA HASTA QUE QUEPA
func _ajustar() -> void:
	if _caja == null:
		return
	var tam := _caja.get_combined_minimum_size()
	var libre := get_viewport_rect().size - Vector2(0, BARRA_ABAJO)
	var escala := minf(1.0, minf(libre.x * 0.96 / maxf(tam.x, 1.0), libre.y * 0.97 / maxf(tam.y, 1.0)))
	_caja.size = tam
	_caja.pivot_offset = Vector2.ZERO
	_caja.scale = Vector2(escala, escala)
	_caja.position = ((libre - tam * escala) / 2.0).round()

# EL MODO CREATIVO ABRE MIS NIVELES DESDE LA PANTALLA PRINCIPAL: VOLVER DEBE REGRESAR AHÍ
func _abrir_mios() -> void:
	_niveles_desde = "principal"
	Niveles.pack = "mios"
	_llenar_niveles()
	_mostrar("niveles")

func _volver_de_niveles() -> void:
	_mostrar(_niveles_desde)

func _elegir_modo(pack: String) -> void:
	_niveles_desde = "modos"
	Niveles.pack = pack
	_llenar_niveles()
	_mostrar("niveles")

func _jugar_nivel(i: int) -> void:
	Niveles.actual = i
	await fundido.oscurecer()
	get_tree().change_scene_to_packed(JUEGO)

func _lista_de(pack: String) -> Array:
	var antes := Niveles.pack
	Niveles.pack = pack
	var lista := Niveles.lista()
	Niveles.pack = antes
	return lista

# ESC VUELVE UNA PANTALLA ATRÁS
func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	match _actual:
		"niveles":
			_volver_de_niveles()
		"modos", "ajustes":
			_mostrar("principal")
		_:
			return
	get_viewport().set_input_as_handled()

# ---------- TÍTULO, FONDO Y ADORNOS ----------

# EL TÍTULO RESPIRA DESPACIO
func _crear_titulo() -> Label:
	var titulo := _texto(TITULO, 84)
	titulo.add_theme_color_override("font_color", Color(0.8, 0.93, 1.0))
	titulo.add_theme_constant_override("outline_size", 14)
	titulo.add_theme_color_override("font_outline_color", Color(0.1, 0.25, 0.5))
	var respirar := titulo.create_tween().set_loops()
	respirar.tween_property(titulo, "modulate:a", 0.8, 2.5).set_trans(Tween.TRANS_SINE)
	respirar.tween_property(titulo, "modulate:a", 1.0, 2.5).set_trans(Tween.TRANS_SINE)
	return titulo

# DEBAJO DEL TÍTULO: EL LEMA Y TODAS LAS ESTRELLAS QUE SE LLEVAN EN EL JUEGO
func _crear_lema() -> Control:
	var v := _columna(2)
	var lema := _texto(Idioma.t("lema"), 20)
	lema.add_theme_color_override("font_color", Color(0.65, 0.8, 0.95))
	v.add_child(lema)
	var ganadas := 0
	var todas := 0
	for m in MODOS:
		if m == "mios":
			continue
		var cuantos := _lista_de(m).size()
		ganadas += Progreso.total(m, cuantos)
		todas += cuantos * 3
	var est := _texto("★ %d / %d" % [ganadas, todas], 20)
	est.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	v.add_child(est)
	return v

func _process(delta: float) -> void:
	CicloDia.avanzar(delta)
	_pintar_fondo()

func _crear_fondo() -> void:
	_degradado = Gradient.new()
	_pintar_fondo()
	var textura := GradientTexture2D.new()
	textura.gradient = _degradado
	textura.width = 4
	textura.height = 256
	textura.fill_from = Vector2(0, 0)
	textura.fill_to = Vector2(0, 1)
	var fondo := TextureRect.new()
	fondo.texture = textura
	fondo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fondo.stretch_mode = TextureRect.STRETCH_SCALE
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)

# EL FONDO SIGUE LA HORA DEL DÍA, IGUAL QUE EL JUEGO (ciclo_dia.gd)
func _pintar_fondo() -> void:
	var e := CicloDia.estado()
	var oscuro := Color(0.06, 0.1, 0.22)   # UN POCO MÁS OSCURO PARA QUE EL TEXTO SE LEA SIEMPRE
	_degradado.set_color(0, (e["arriba"] as Color).lerp(oscuro, 0.35))
	_degradado.set_color(1, (e["horizonte"] as Color).lerp(oscuro, 0.35))

# COPOS DE NIEVE CAYENDO DESPACIO DETRÁS DEL MENÚ
func _crear_nieve() -> void:
	var ancho := get_viewport_rect().size.x
	var copos := CPUParticles2D.new()
	copos.amount = 90
	copos.lifetime = 14.0
	copos.preprocess = 14.0
	copos.position = Vector2(ancho / 2.0, -20)
	copos.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	copos.emission_rect_extents = Vector2(ancho / 2.0 + 40, 4)
	copos.direction = Vector2(0, 1)
	copos.spread = 15.0
	copos.gravity = Vector2(0, 8)
	copos.initial_velocity_min = 25.0
	copos.initial_velocity_max = 50.0
	copos.scale_amount_min = 2.0
	copos.scale_amount_max = 5.0
	copos.color = Color(1, 1, 1, 0.7)
	add_child(copos)

# ---------- PIEZAS ----------

func _texto(t: String, tam: int) -> Label:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color(0.03, 0.06, 0.14))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _boton(t: String, accion: Callable, tam: Vector2, letra := 26) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = tam
	Estilo.boton(b, letra)
	b.pressed.connect(accion)
	return b

func _columna(separacion: int) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", separacion)
	return v

func _espacio(alto: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, alto)
	return c

# LA PRIMERA VEZ QUE GODOT DIBUJA ALGO PREPARA SUS SHADERS Y SE TRABA UN MOMENTO.
# POR ESO, AL ABRIR EL MENÚ SE DIBUJA EL JUEGO UNA VEZ EN UNA VISTA ESCONDIDA (DETRÁS DE LA PANTALLA OSCURA).
# ASÍ AL DARLE A JUGAR YA ESTÁ TODO LISTO
static var _juego_listo := false

func _precalentar_juego() -> void:
	if _juego_listo:
		return
	_juego_listo = true
	var vista := SubViewport.new()
	vista.size = Vector2i(320, 180)
	vista.own_world_3d = true
	vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vista)
	vista.add_child(JUEGO.instantiate())
	for i in 6:
		await get_tree().process_frame
	vista.queue_free()
