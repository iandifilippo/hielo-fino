extends Node3D

# REGLAS DEL JUEGO Y TECLAS. LO VISUAL ESTÁ EN juego.tscn

@onready var tablero: Node3D = $Tablero
@onready var bloque: Bloque = $Bloque
@onready var camara: CamaraJuego = $Camara
@onready var lbl_titulo: Label = $HUD/Titulo
@onready var lbl_info: Label = $HUD/Info
@onready var lbl_mensaje: Label = $HUD/Mensaje
@onready var lbl_ayuda: Label = $HUD/Ayuda
@onready var reloj: Reloj = $HUD/Tiempo
@onready var sonidos: Sonidos = $Sonidos
@onready var victoria: Victoria = $HUD/Victoria
@onready var lbl_progreso: Label = $HUD/Progreso
@onready var lbl_aviso: Label = $HUD/Aviso

var datos: Dictionary
var casillas := {}            # Vector2i -> Casilla
var meta := Vector2i.ZERO

var volteos := 0
var tiempo := 0.0
var estado := "jugando"       # "jugando", "caido", "gano" O "tiempo"
var quieto := 0.0             # SEGUNDOS SIN TOCAR NADA
var entrando := 0.0           # SEGUNDOS QUE DURA LA ENTRADA DEL NIVEL
var fundido: Fundido
var pausa: Pausa

func _ready() -> void:
	# EMPIEZA OSCURO Y SE ACLARA CUANDO EL NIVEL YA ESTÁ LISTO
	pausa = Pausa.new()
	$HUD.add_child(pausa)
	pausa.reiniciar.connect(cargar_nivel)
	pausa.salir.connect(_ir_al_menu)
	fundido = Fundido.new()
	$HUD.add_child(fundido)
	bloque.aparecio.connect(_al_aparecer_bloque)
	bloque.toco_agua.connect(_al_tocar_agua)
	bloque.se_hundio.connect(_al_hundirse)
	victoria.estrella_mostrada.connect(_al_mostrar_estrella)
	cargar_nivel()
	# LOS EFECTOS SE DIBUJAN UNA VEZ AL EMPEZAR: ASÍ LA PRIMERA CAÍDA NO SE TRABA
	Efectos.precalentar(self)

# EL BLOQUE CAE AL EMPEZAR: GOLPE Y TEMBLOR
func _al_aparecer_bloque() -> void:
	camara.sacudir(0.05)
	sonidos.tocar("golpe", 0.85)

# SALPICADURA CUANDO EL BLOQUE ENTRA AL AGUA
func _al_tocar_agua(donde: Vector3) -> void:
	if estado != "caido":
		return
	Efectos.salpicadura(tablero, donde)   # DENTRO DEL TABLERO: AL REINICIAR SE BORRA
	sonidos.tocar("salpicadura", randf_range(0.95, 1.05))
	camara.sacudir(0.04)

# EL AVISO SALE DESPUÉS DE LA CAÍDA, ASÍ NO TAPA LA ANIMACIÓN
func _al_hundirse() -> void:
	if estado == "caido":
		lbl_aviso.text = "¡Te caíste!\nPulsa R para reiniciar"

# CADA ESTRELLA SUENA MÁS AGUDA QUE LA ANTERIOR
func _al_mostrar_estrella(numero: int) -> void:
	sonidos.tocar("estrella", 1.5 + numero * 0.25)

# ---------- CARGAR NIVEL ----------

func cargar_nivel() -> void:
	# EL TABLERO ESPERA DOS FRAMES QUIETO: LO PESADO DE CARGAR PASA ANTES DE LA ANIMACIÓN DE ENTRADA
	tablero.process_mode = Node.PROCESS_MODE_DISABLED
	bloque.process_mode = Node.PROCESS_MODE_DISABLED
	datos = Niveles.nivel()
	for hijo in tablero.get_children():
		hijo.queue_free()
	casillas.clear()
	var inicio := Vector2i.ZERO
	var filas: Array = datos["filas"]
	for z in filas.size():
		var fila: String = filas[z]
		for x in fila.length():
			var letra := fila[x]
			if letra == ".":
				continue
			var c := preload("res://escenas/casilla.tscn").instantiate() as Casilla
			c.position = Vector3(x + 0.5, -0.15, z + 0.5)
			tablero.add_child(c)
			c.configurar(letra)
			# ENTRADA EN OLA: PRIMERO LAS DE ARRIBA A LA IZQUIERDA
			c.entrar((x + z) * 0.035)
			casillas[Vector2i(x, z)] = c
			if letra == "I":
				inicio = Vector2i(x, z)
			elif letra == "M":
				meta = Vector2i(x, z)
	bloque.colocar(inicio.x, inicio.y, "S")
	var ultima: float = (filas[0].length() + filas.size()) * 0.035
	bloque.aparecer(ultima + 0.2)
	entrando = ultima + 0.55

	# CÁMARA MIRANDO AL CENTRO DEL TABLERO
	var ancho: float = filas[0].length()
	var alto: float = filas.size()
	var centro := Vector3(ancho / 2.0, 0, alto / 2.0)
	var lejos := maxf(ancho, alto)
	camara.enfocar(centro, lejos)

	volteos = 0
	_mostrar_info()
	tiempo = 0.0
	quieto = 0.0
	estado = "jugando"
	var nombres := {"facil": "Fácil", "dificil": "Difícil", "reto": "Reto", "extension": "Extensión"}
	lbl_titulo.text = "%s %d: %s" % [nombres[Niveles.pack], Niveles.actual + 1, datos["nombre"]]
	# CONTADOR DE NIVEL ACTUAL / TOTAL
	lbl_progreso.text = "Nivel %d / %d" % [Niveles.actual + 1, Niveles.cantidad()]
	lbl_mensaje.text = ""
	lbl_ayuda.text = ""
	lbl_aviso.text = ""
	victoria.ocultar()
	if datos.get("sin_caida", false):
		lbl_mensaje.text = "Lleva el bloque PARADO hasta la casilla naranja"
	# MODO RETO: TIEMPO LÍMITE DEL NIVEL
	reloj.limite = float(datos.get("tiempo", 0))
	if reloj.limite > 0.0:
		lbl_mensaje.text = "¡Contra el reloj!  Tienes %d:%02d" % [int(reloj.limite) / 60, int(reloj.limite) % 60]
	await get_tree().process_frame
	await get_tree().process_frame
	tablero.process_mode = Node.PROCESS_MODE_INHERIT
	bloque.process_mode = Node.PROCESS_MODE_INHERIT
	entrando = ultima + 0.55
	fundido.aclarar()

# EL TEXTO SOLO SE CAMBIA CUANDO CAMBIA (CAMBIARLO CADA FRAME GASTA)
func _mostrar_info() -> void:
	lbl_info.text = "Volteos: %d   (par: %d)" % [volteos, datos["par"]]

# ---------- CADA FRAME ----------

func _process(delta: float) -> void:
	if entrando > 0.0:
		entrando -= delta
	elif estado == "jugando":
		tiempo += delta   # AL CAERSE O GANAR EL RELOJ SE DETIENE
	quieto += delta
	if datos.get("sin_caida", false) and volteos == 0 and quieto > 4.0 and lbl_ayuda.text == "":
		lbl_ayuda.text = "Usa  W A S D  para voltear  ·  flechas para girar la cámara"
	reloj.mostrar(tiempo)
	if reloj.se_acabo(tiempo) and estado == "jugando":
		estado = "tiempo"
		lbl_aviso.text = "¡Se acabó el tiempo!\nPulsa R para reintentar"

# ---------- TECLAS ----------

func _unhandled_input(event: InputEvent) -> void:
	var tecla := event as InputEventKey
	if tecla == null or not tecla.pressed or tecla.echo:
		return
	quieto = 0.0
	if bloque.moviendo:
		return
	match tecla.keycode:
		KEY_D:
			mover(_segun_camara(Vector2i(1, 0)))
		KEY_A:
			mover(_segun_camara(Vector2i(-1, 0)))
		KEY_W:
			mover(_segun_camara(Vector2i(0, -1)))
		KEY_S:
			mover(_segun_camara(Vector2i(0, 1)))
		KEY_R:
			cargar_nivel()
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			if estado == "gano":
				siguiente_nivel()
		KEY_ESCAPE:
			if estado != "saliendo":
				pausa.abrir()

# W SIEMPRE ES "HACIA ADELANTE EN LA PANTALLA", AUNQUE LA CÁMARA ESTÉ GIRADA
func _segun_camara(dir: Vector2i) -> Vector2i:
	for i in camara.cuartos():
		dir = Vector2i(dir.y, -dir.x)
	return dir

# ---------- REGLAS ----------

func mover(dir: Vector2i) -> void:
	if estado != "jugando":
		return
	var sig := Bloque.siguiente(bloque.bx, bloque.bz, bloque.o, dir)
	var nuevas := Bloque.celdas_de(sig[0], sig[1], sig[2])
	# LAS PAREDES NO DEJAN PASAR: SOLO UN TOPE
	for c in nuevas:
		if casillas.has(c) and casillas[c].tipo == "P":
			camara.sacudir(0.02)
			sonidos.tocar("golpe", 0.6)
			return
	var cae := false
	for c in nuevas:
		if not casillas.has(c) or casillas[c].roto:
			cae = true
	if cae and datos.get("sin_caida", false):
		return   # EN EL TUTORIAL NO SE PUEDE CAER

	var viejas := bloque.celdas()
	volteos += 1
	_mostrar_info()
	lbl_ayuda.text = ""
	sonidos.tocar("volteo", randf_range(0.9, 1.15))
	await bloque.voltear(dir, sig)

	# SE ROMPEN AL SALIR SI YA NO AGUANTAN MÁS
	var se_rompio := false
	for c in viejas:
		var k: Casilla = casillas[c]
		var antes := k.roto
		k.al_salir()
		if k.roto and not antes:
			se_rompio = true
			Efectos.pedazos(tablero, k.global_position)
	if se_rompio:
		sonidos.tocar("rotura", randf_range(0.9, 1.05))
		camara.sacudir(0.07)

	if cae:
		estado = "caido"
		_hacer_caer(nuevas, dir)
		return   # EL AVISO SALE CUANDO TERMINA DE HUNDIRSE (_al_hundirse)

	# GRIETA SI EL HIELO SE AGRIETA, SI NO UN GOLPE SECO
	var se_agrieto := false
	for c in nuevas:
		var k: Casilla = casillas[c]
		k.aterrizar()
		if (k.tipo == "H" or k.tipo == "G") and k.restantes() <= 1:
			se_agrieto = true
	# GOLPE: EL BLOQUE SE APLASTA Y LA CÁMARA TIEMBLA POQUITO
	bloque.aplastar()
	camara.sacudir(0.03)
	if se_agrieto:
		sonidos.tocar("grieta", randf_range(0.92, 1.08))
	else:
		sonidos.tocar("golpe", randf_range(0.9, 1.1))

	if sig[2] == "S" and Vector2i(sig[0], sig[1]) == meta:
		_ganar()
	else:
		_avisar_grietas()

func _firme(c: Vector2i) -> bool:
	return casillas.has(c) and not casillas[c].roto

# SI MEDIO BLOQUE SIGUE SOBRE EL HIELO, SE VUELCA SOBRE ESE BORDE. SI NO, CAE DERECHO
func _hacer_caer(nuevas: Array[Vector2i], dir: Vector2i) -> void:
	var hacia := Vector3(dir.x, 0, dir.y)
	if nuevas.size() == 2 and _firme(nuevas[0]) != _firme(nuevas[1]):
		var apoyo: Vector2i = nuevas[0] if _firme(nuevas[0]) else nuevas[1]
		var hueco: Vector2i = nuevas[1] if _firme(nuevas[0]) else nuevas[0]
		var lado := Vector3(hueco.x - apoyo.x, 0, hueco.y - apoyo.y)
		# EL BORDE ENTRE LA CASILLA FIRME Y EL HUECO, A LA ALTURA DEL HIELO
		var pivote := Vector3(apoyo.x + 0.5, 0.0, apoyo.y + 0.5) + lado * 0.5
		# SI VENÍA RODANDO HACIA EL HUECO, SIGUE CON ESE IMPULSO
		var empuje := 0.5 if lado == hacia else 0.15
		bloque.volcar(pivote, lado, empuje)
		# MEDIO BLOQUE GOLPEA EL BORDE ANTES DE IRSE AL AGUA
		sonidos.tocar("golpe", 0.8)
		camara.sacudir(0.02)
	else:
		bloque.caer_recto(hacia)

# LAS GRIETAS A UN VOLTEO DE DISTANCIA TIEMBLAN
func _avisar_grietas() -> void:
	var avisadas := {}
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var s := Bloque.siguiente(bloque.bx, bloque.bz, bloque.o, d)
		for c in Bloque.celdas_de(s[0], s[1], s[2]):
			if not casillas.has(c) or avisadas.has(c):
				continue
			var k: Casilla = casillas[c]
			if not k.roto and (k.tipo == "H" or k.tipo == "G") and k.restantes() == 1:
				avisadas[c] = true
				k.temblar()

func _ganar() -> void:
	estado = "gano"
	# EL BLOQUE ENTRA AL HOYO Y LA META SE PONE VERDE. LAS ESTRELLAS SALEN EN LA PANTALLA DE VICTORIA
	bloque.hundir(2.6, 0.6)
	var hoyo: Casilla = casillas[meta]
	hoyo.celebrar()
	var par: int = datos["par"]
	var estrellas := 1
	if volteos <= par:
		estrellas = 3
	elif volteos <= par * 1.5:
		estrellas = 2
	# PANTALLA DE VICTORIA CON LAS ESTRELLAS
	victoria.mostrar(estrellas)

func siguiente_nivel() -> void:
	Niveles.actual += 1
	if Niveles.actual >= Niveles.cantidad():
		Niveles.actual = 0
		_ir_al_menu()
	else:
		cargar_nivel()

func _ir_al_menu() -> void:
	estado = "saliendo"
	await fundido.oscurecer()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://escenas/menu.tscn")
