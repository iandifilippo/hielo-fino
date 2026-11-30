extends RefCounted

# PAQUETE EXTENSIÓN. LETRAS NUEVAS:
# P = PARED (NO SE PUEDE PASAR)
# O = INTERRUPTOR SUAVE: SE ACTIVA CON CUALQUIER PARTE DEL BLOQUE
# X = INTERRUPTOR PESADO: SOLO SI EL BLOQUE CAE PARADO ENCIMA
# B = PUENTE: EMPIEZA CERRADO Y SE ABRE (O SE CIERRA) CON SU INTERRUPTOR
# "interruptores" DICE QUÉ PUENTES MUEVE CADA INTERRUPTOR (x, z)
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
