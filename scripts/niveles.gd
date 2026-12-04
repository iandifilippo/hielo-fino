class_name Niveles
extends RefCounted

# PAQUETE Y NIVEL QUE SE ESTÁN JUGANDO
static var pack := "facil"
static var actual := 0
static var volver_a_niveles := false   # AL SALIR DE UN NIVEL, EL MENÚ ABRE LA SELECCIÓN DE NIVEL

# LETRAS: . AGUA, N NIEVE, I INICIO, H HIELO (AGUANTA 2), G GRIETA (AGUANTA 1), M META, P PARED
const FACIL := preload("res://scripts/niveles/facil.gd")
const INTERMEDIO := preload("res://scripts/niveles/intermedio.gd")
const DIFICIL := preload("res://scripts/niveles/dificil.gd")
const RETO := preload("res://scripts/niveles/reto.gd")
const EXTENSION := preload("res://scripts/niveles/extension.gd")
const TROLL := preload("res://scripts/niveles/troll.gd")
const PRUEBAS := preload("res://scripts/niveles/pruebas.gd")

static func lista() -> Array:
	return lista_de(pack)

static func lista_de(cual: String) -> Array:
	match cual:
		"facil":
			return FACIL.LISTA
		"intermedio":
			return INTERMEDIO.LISTA
		"dificil":
			return DIFICIL.LISTA
		"reto":
			return RETO.LISTA
		"extension":
			return EXTENSION.LISTA
		"troll":
			return TROLL.LISTA
		"pruebas":
			return PRUEBAS.LISTA
		"mios":
			return MisNiveles.lista()
		"editor":
			return [MisNiveles.nivel_borrador()]   # EL NIVEL QUE SE ESTÁ PROBANDO EN EL MODO CREATIVO
	return []

static func nivel() -> Dictionary:
	return lista()[actual]

static func cantidad() -> int:
	return lista().size()
