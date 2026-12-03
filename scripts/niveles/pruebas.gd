extends RefCounted

# PAQUETE PRUEBAS IAN: MECÁNICAS NUEVAS. VARIOS NIVELES DE CADA UNA, DE MÁS FÁCIL A MÁS DIFÍCIL.
# LETRAS NUEVAS (ADEMÁS DE LAS DE SIEMPRE):
# R = HIELO RESBALOSO: EL BLOQUE SE DESLIZA SIN VOLTEARSE HASTA CHOCAR CON UNA PARED O SALIR DEL HIELO
# W = PORTAL: PARADO ENCIMA, EL BLOQUE SALE PARADO POR SU PAREJA ("portales")
# C = PINTURA: TIÑE EL BLOQUE DE SU COLOR,  K = PUERTA: SOLO PASA EL BLOQUE DE SU COLOR ("colores")
# "derretir_todo": EL HIELO AGUANTA UNA SOLA VEZ Y LA META SOLO CUENTA SI YA NO QUEDA HIELO
# D = BRASA: PARADO ENCIMA, EL BLOQUE SE DERRITE Y PIERDE UNA CASILLA DE LARGO (MÍNIMO 1, UN CUBO)
# E = ESCARCHA: PARADO ENCIMA, SE CONGELA Y GANA UNA CASILLA (MÁXIMO 3)
# EL CUBO ES LIVIANO: NO GASTA EL HIELO NI ACTIVA EL INTERRUPTOR DE CRUZ. "meta_largo": EL TAMAÑO QUE PIDE EL HOYO
# EL PAR DE CADA NIVEL SE SACÓ CON UN BUSCADOR DE CAMINO MÁS CORTO

const LISTA := [
	{
		"nombre": "Derrite todo",
		"par": 7,
		"mensaje": "msg_derretir",
		"derretir_todo": true,
		"filas": [
			"GGG.",
			"GGG.",
			"GGG.",
			"IGGM",
		],
	},
	{
		"nombre": "Sin dejar rastro",
		"par": 11,
		"derretir_todo": true,
		"filas": [
			"MGGIGG",
			"GGGGGG",
			"GGGG..",
			"GGGG..",
		],
	},
	{
		"nombre": "Hasta el último",
		"par": 16,
		"derretir_todo": true,
		"filas": [
			"GGGG..",
			"GGGG..",
			"GGGG..",
			"GGGIGG",
			"GGGGGG",
			"GGGM..",
		],
	},
	{
		"nombre": "Primer resbalón",
		"par": 7,
		"mensaje": "msg_resbaloso",
		"filas": [
			"NNN.......",
			"NNRRRRRNMN",
			"NNRRRRRNNN",
			"INRRPRRNN.",
			"NNRRRRP...",
		],
	},
	{
		"nombre": "Choca y frena",
		"par": 12,
		"filas": [
			"...NN....",
			"..PRRRNNN",
			"..RRRRNMN",
			"NNRRRRNNN",
			"NIRRPR...",
			"..RRRP...",
			"..RRRP...",
		],
	},
	{
		"nombre": "Pista de hielo",
		"par": 18,
		"filas": [
			".....NN",
			"..RPRRN",
			"NNPRRRN",
			"NIRRRRN",
			"NNRRRRN",
			"....NMN",
		],
	},
	{
		"nombre": "Del otro lado",
		"par": 9,
		"mensaje": "msg_portal",
		"filas": [
			"WNW...NNNN",
			"NNN...MNNW",
			"NNN...NNNN",
			"..........",
			"....NNNW..",
			"....INNN..",
			"....NNNN..",
		],
		"portales": [
			[Vector2i(7, 4), Vector2i(0, 0)],
			[Vector2i(2, 0), Vector2i(9, 1)],
		],
	},
	{
		"nombre": "Salto doble",
		"par": 14,
		"filas": [
			"NNN......NNNN",
			"NNM.NNNN.WNNW",
			"NWN.NINN.NNNN",
			"....NNWN.....",
		],
		"portales": [
			[Vector2i(6, 3), Vector2i(9, 1)],
			[Vector2i(12, 1), Vector2i(1, 2)],
		],
	},
	{
		"nombre": "Tres portales",
		"par": 20,
		"filas": [
			"NNNN.....",
			"NWNI.NNWN",
			"NNNN.NNNW",
			".....NNWN",
			".........",
			"....WNNW.",
			"....NNNN.",
			"....NMNN.",
		],
		"portales": [
			[Vector2i(1, 1), Vector2i(7, 1)],
			[Vector2i(8, 2), Vector2i(7, 5)],
			[Vector2i(4, 5), Vector2i(7, 3)],
		],
	},
	{
		"nombre": "Rojo pasa",
		"par": 13,
		"mensaje": "msg_color",
		"filas": [
			"....NNN..NN",
			"NN..NNNNNNC",
			"NMKNNNNNNNN",
			"NNKNINNNNNN",
			"NN.........",
		],
		"colores": {
			Vector2i(2, 2): "rojo",
			Vector2i(2, 3): "rojo",
			Vector2i(10, 1): "rojo",
		},
	},
	{
		"nombre": "Dos colores",
		"par": 20,
		"filas": [
			".........NN",
			"NNNNNNNNKMN",
			"NNNKKNNNKNN",
			"NNCNNNN....",
			"CNC..NI....",
		],
		"colores": {
			Vector2i(0, 4): "amarillo",
			Vector2i(2, 3): "amarillo",
			Vector2i(3, 2): "amarillo",
			Vector2i(4, 2): "amarillo",
			Vector2i(2, 4): "rojo",
			Vector2i(8, 1): "rojo",
			Vector2i(8, 2): "rojo",
		},
	},
	{
		"nombre": "Pinta y pasa",
		"par": 25,
		"filas": [
			"....IN.....",
			"NN..NN..NNN",
			"NNNNNNNKNNN",
			"NCNKNNNKNNN",
			"NC......CNM",
		],
		"colores": {
			Vector2i(1, 4): "amarillo",
			Vector2i(3, 3): "amarillo",
			Vector2i(8, 4): "amarillo",
			Vector2i(1, 3): "rojo",
			Vector2i(7, 2): "rojo",
			Vector2i(7, 3): "rojo",
		},
	},
	{
		"nombre": "Derretido",
		"par": 11,
		"mensaje": "msg_tamano",
		"meta_largo": 1,
		"filas": [
			"......NN",
			".NDNNNNN",
			".NNN..NN",
			".NNNNNN.",
			".NNNNNE.",
			".NN..NN.",
			".NN..NN.",
			"NNIMNNN.",
			"NNN.....",
		],
	},
	{
		"nombre": "Más largo",
		"par": 15,
		"meta_largo": 2,
		"filas": [
			"NN..NNENNID",
			"NNNN.NNNG.N",
			".NNNNN.NNNN",
			"..........N",
			".NN.....NMN",
			".NNGNNNNNNN",
			"..NGNNNNNNN",
		],
	},
	{
		"nombre": "Peso pluma",
		"par": 21,
		"meta_largo": 3,
		"filas": [
			".....NNN...",
			"..INNNMN...",
			"NGNNNNGN...",
			"NGDDNNNGNNN",
			"NDNNNNNGNGE",
			"........NNN",
			"........NEN",
		],
	},
	{
		"nombre": "Cambio de talla",
		"par": 20,
		"meta_largo": 3,
		"filas": [
			".....N.N",
			"NNN..NNN",
			"DNNNENEI",
			".NNNNNN.",
			".N......",
			"NNNNNND.",
			".NMNNNE.",
			"NND..NN.",
		],
	},
]
