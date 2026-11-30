extends RefCounted

# PAQUETE EXTENSIÓN. LETRAS NUEVAS:
# P = PARED (NO SE PUEDE PASAR)
# O = INTERRUPTOR SUAVE: SE ACTIVA CON CUALQUIER PARTE DEL BLOQUE
# X = INTERRUPTOR PESADO: SOLO SI EL BLOQUE CAE PARADO ENCIMA
# B = PUENTE: EMPIEZA CERRADO Y SE ABRE (O SE CIERRA) CON SU INTERRUPTOR
# T = PARTIDOR: PARADO ENCIMA, EL BLOQUE SE PARTE EN DOS CUBOS (ESPACIO CAMBIA DE CUBO).
#     CUANDO LOS CUBOS QUEDAN LADO A LADO SE VUELVEN A JUNTAR. LOS CUBOS SOLO ACTIVAN LA O
# "interruptores" DICE QUÉ PUENTES MUEVE CADA INTERRUPTOR (x, z)
# "partir" DICE EN QUÉ DOS CASILLAS CAEN LOS CUBOS
# EL PAR DE CADA NIVEL SE SACÓ CON UN BUSCADOR DE CAMINO MÁS CORTO

const LISTA := [
	{
		"nombre": "El primer interruptor",
		"par": 14,
		"filas": [
			"NNN...........",
			"NINNNNO.......",
			"NNNNNNNBBBNNN.",
			"..........NNMN",
			"..........NNNN",
		],
		"interruptores": {
			Vector2i(6, 1): [Vector2i(7, 2), Vector2i(8, 2), Vector2i(9, 2)],
		},
	},
	{
		"nombre": "Con todo el peso",
		"par": 15,
		"filas": [
			"NNNN..........",
			"NINNN.........",
			"NNNNN...NNNN..",
			"..NXNBBBNNNN..",
			"..NNN...NNMN..",
			"........NNNN..",
		],
		"interruptores": {
			Vector2i(3, 3): [Vector2i(5, 3), Vector2i(6, 3), Vector2i(7, 3)],
		},
	},
	{
		"nombre": "Uno y luego otro",
		"par": 17,
		"filas": [
			"NNN.............",
			"NINNO...........",
			"NNNNNBBNNNN.....",
			".......NNNN..NNN",
			".......NXNNBBNMN",
			".......NNNN..NNN",
		],
		"interruptores": {
			Vector2i(4, 1): [Vector2i(5, 2), Vector2i(6, 2)],
			Vector2i(8, 4): [Vector2i(11, 4), Vector2i(12, 4)],
		},
	},
	{
		"nombre": "Dos mitades",
		"par": 15,
		"filas": [
			"NNN...........",
			"NINNT.....NNN.",
			"NNNN......NNN.",
			"...........N..",
			"...NN......N..",
			"...NNNNNNNNNNN",
			"..........NNMN",
			"..........NNNN",
		],
		"partir": {
			Vector2i(4, 1): [Vector2i(11, 1), Vector2i(4, 4)],
		},
	},
	{
		"nombre": "Todo junto",
		"par": 30,
		"filas": [
			"NNNN.............",
			"NINNT....NNO.....",
			"NNNN.....NNN.....",
			"..........N......",
			"..NNN.....N......",
			"..NNNBBNNNNN..NNN",
			".......NNXNNBBNNN",
			".......NNNNN..NMN",
			"..............NNN",
		],
		"partir": {
			Vector2i(4, 1): [Vector2i(10, 1), Vector2i(3, 4)],
		},
		"interruptores": {
			Vector2i(11, 1): [Vector2i(5, 5), Vector2i(6, 5)],
			Vector2i(9, 6): [Vector2i(12, 6), Vector2i(13, 6)],
		},
	},
	{
		"nombre": "Laberinto de hielo",
		"par": 16,
		"filas": [
			"NNN.........",
			"NINNPPPPNNN.",
			"NNNNNNNPNMN.",
			"..PPPHHPNNN.",
			".NNNNNHHNNP.",
			".NNPPPPNNNN.",
			"..NNNNNNNN..",
		],
	},
]
