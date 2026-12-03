extends RefCounted

# PAQUETE TROLL: NIVELES MUY DIFÍCILES CON TRAMPAS, AL ESTILO DE BLOXORZ.
# LETRAS (ADEMÁS DE LAS DE SIEMPRE):
# F = FRÁGIL (NARANJA): AGUANTA EL BLOQUE ACOSTADO, PERO SI SE PARA ENCIMA SE CAE
# B = PUENTE CERRADO AL EMPEZAR,  A = PUENTE ABIERTO AL EMPEZAR
# O = INTERRUPTOR SUAVE,  X = INTERRUPTOR PESADO (SOLO PARADO),  T = PARTE EL BLOQUE EN DOS
# CADA INTERRUPTOR DICE QUÉ PUENTES ABRE, CIERRA O CAMBIA. LOS QUE SOLO CIERRAN SON LAS TRAMPAS:
# SI LOS PISAS EN EL MOMENTO EQUIVOCADO TOCA REINICIAR.
# LAS CASILLAS SUELTAS EN LAS ESQUINAS SON ADORNO: NO SE PUEDEN ALCANZAR.
# EL PAR DE CADA NIVEL ES EL CAMINO MÁS CORTO, SACADO CON UN BUSCADOR QUE PRUEBA TODOS LOS MOVIMIENTOS

const LISTA := [
	{
		# TODO EL CAMINO TIENE NARANJAS: HAY QUE PENSAR DÓNDE SE PUEDE PARAR
		"nombre": "Naranja",
		"par": 36,
		"filas": [
			"N.............N",
			"....NFNNNFN....",
			"...NFNFFFNFN...",
			"..FNF..F..FNF..",
			"..FFN.FMF.NFF..",
			"..FFN.....NFF..",
			"...NNNFFFNNN...",
			"....FFNINFF....",
			"N.............N",
		],
	},
	{
		# EL PUENTE ABIERTO VA DERECHO A LA META... HASTA QUE PISAS LA O DE LA ENTRADA.
		# LA O DE ABAJO A LA DERECHA NO HACE NADA
		"nombre": "El falso atajo",
		"par": 27,
		"filas": [
			"...............",
			".NNNN.....NNNF.",
			".NINOAAAAANNMN.",
			".NFNN.....NNNN.",
			"..NN.......FN..",
			"..NO.......XN..",
			"..FF.......FN..",
			".NFFNBBBBBNNNN.",
			".NFON.....FONN.",
			".NNNN.....NNNN.",
		],
		"interruptores": {
			Vector2i(4, 2): {"cierra": [Vector2i(5, 2), Vector2i(6, 2), Vector2i(7, 2), Vector2i(8, 2), Vector2i(9, 2)]},
			Vector2i(3, 5): {"cambia": [Vector2i(5, 2), Vector2i(6, 2), Vector2i(7, 2), Vector2i(8, 2), Vector2i(9, 2), Vector2i(5, 7), Vector2i(6, 7), Vector2i(7, 7), Vector2i(8, 7), Vector2i(9, 7)]},
			Vector2i(11, 5): {"cambia": [Vector2i(5, 2), Vector2i(6, 2), Vector2i(7, 2), Vector2i(8, 2), Vector2i(9, 2)]},
			Vector2i(3, 8): {"cierra": [Vector2i(5, 2), Vector2i(6, 2), Vector2i(7, 2), Vector2i(8, 2), Vector2i(9, 2)]},
		},
	},
	{
		# EL BLOQUE SE PARTE Y CADA CUBO CAE EN UNA ISLA. CADA UNO LE ABRE EL CAMINO AL OTRO.
		# LA O DE LA ISLA DE ABAJO CIERRA TODO: NO LA PISES
		"nombre": "Islas",
		"par": 31,
		"filas": [
			"NNF....FNN.....",
			"FIN....NONBBNNN",
			"FFN....NNN..NNN",
			"NNN.........NNN",
			"NTF.........NNN",
			".........N..NON",
			"....NNN.....NXN",
			"....NONBBBBNNNN",
			"....NNN......A.",
			".............M.",
		],
		"interruptores": {
			Vector2i(8, 1): {"abre": [Vector2i(7, 7), Vector2i(8, 7), Vector2i(9, 7), Vector2i(10, 7)], "cambia": [Vector2i(13, 8)]},
			Vector2i(13, 5): {"cambia": [Vector2i(10, 1), Vector2i(11, 1)]},
			Vector2i(5, 7): {"cierra": [Vector2i(7, 7), Vector2i(8, 7), Vector2i(9, 7), Vector2i(10, 7), Vector2i(10, 1), Vector2i(11, 1)]},
			Vector2i(13, 6): {"cierra": [Vector2i(13, 8)], "cambia": [Vector2i(10, 1), Vector2i(11, 1), Vector2i(7, 7), Vector2i(8, 7), Vector2i(9, 7), Vector2i(10, 7)]},
		},
		"partir": {
			Vector2i(1, 4): [Vector2i(8, 0), Vector2i(5, 6)],
		},
	},
	{
		# CASI TODOS LOS INTERRUPTORES SOLO CIERRAN. EL ORDEN EN QUE LOS PISAS LO ES TODO
		"nombre": "Sin vuelta atrás",
		"par": 38,
		"filas": [
			"...............",
			".NNN....NNNN...",
			".NIF....NXNN...",
			".NNNBBBBNNFN...",
			".FON....NNON...",
			".FNN....NNNF...",
			"..N.....NN.....",
			"..A.....BB.....",
			"..N....NNFNN...",
			"..NNNNNNNOMNN..",
		],
		"interruptores": {
			Vector2i(2, 4): {"abre": [Vector2i(4, 3), Vector2i(5, 3), Vector2i(6, 3), Vector2i(7, 3)]},
			Vector2i(9, 2): {"cierra": [Vector2i(8, 7), Vector2i(9, 7), Vector2i(4, 3), Vector2i(5, 3), Vector2i(6, 3), Vector2i(7, 3)]},
			Vector2i(10, 4): {"cierra": [Vector2i(8, 7), Vector2i(9, 7)]},
			Vector2i(9, 9): {"abre": [Vector2i(8, 7), Vector2i(9, 7)], "cierra": [Vector2i(2, 7)]},
		},
	},
	{
		# TODO JUNTO: NARANJAS, PUENTES DE UNA VÍA Y UN PARTIDOR QUE NO HACE FALTA
		"nombre": "El laberinto",
		"par": 36,
		"filas": [
			"NNNF....NNNNN..",
			"NINN....NNXNN..",
			"NNNOBBBBNNNNF..",
			"FNNN....NNONN..",
			"..N.....NN..N..",
			"..A.....BB..N.N",
			"..N....FNNN.NTN",
			".NNNN..NNON.NNN",
			".NXNNBBFNNFAA..",
			".NNNN..FFNMN...",
		],
		"interruptores": {
			Vector2i(3, 2): {"cambia": [Vector2i(4, 2), Vector2i(5, 2), Vector2i(6, 2), Vector2i(7, 2)]},
			Vector2i(10, 1): {"cierra": [Vector2i(4, 2), Vector2i(5, 2), Vector2i(6, 2), Vector2i(7, 2)], "cambia": [Vector2i(11, 8), Vector2i(12, 8)]},
			Vector2i(10, 3): {"abre": [Vector2i(5, 8), Vector2i(6, 8)], "cambia": [Vector2i(2, 5)]},
			Vector2i(2, 8): {"cierra": [Vector2i(5, 8), Vector2i(6, 8)]},
			Vector2i(9, 7): {"cierra": [Vector2i(2, 5)]},
		},
		"partir": {
			Vector2i(13, 6): [Vector2i(14, 5), Vector2i(12, 4)],
		},
	},
	{
		# EL ÚLTIMO. CUATRO BRAZOS, CINCO INTERRUPTORES Y CASI NINGUNO HACE LO QUE PARECE
		"nombre": "La cruz",
		"par": 72,
		"filas": [
			"......NFN......",
			"......NXN......",
			"......FFF......",
			"......BBB......",
			".FNN..ONN..NNF.",
			".NXNAANINBBNXN.",
			".NNN..NNO..NNN.",
			"......BBB......",
			"......FNF......",
			"......NMN......",
		],
		"interruptores": {
			Vector2i(7, 1): {"abre": [Vector2i(6, 7), Vector2i(7, 7), Vector2i(8, 7)], "cierra": [Vector2i(9, 5), Vector2i(10, 5)]},
			Vector2i(2, 5): {"abre": [Vector2i(6, 3), Vector2i(7, 3), Vector2i(8, 3)]},
			Vector2i(12, 5): {"cierra": [Vector2i(9, 5), Vector2i(10, 5)], "cambia": [Vector2i(6, 3), Vector2i(7, 3), Vector2i(8, 3)]},
			Vector2i(6, 4): {"abre": [Vector2i(9, 5), Vector2i(10, 5)], "cierra": [Vector2i(6, 7), Vector2i(7, 7), Vector2i(8, 7)]},
			Vector2i(8, 6): {"cierra": [Vector2i(6, 3), Vector2i(7, 3), Vector2i(8, 3), Vector2i(4, 5), Vector2i(5, 5), Vector2i(6, 7), Vector2i(7, 7), Vector2i(8, 7)], "cambia": [Vector2i(9, 5), Vector2i(10, 5)]},
		},
	},
	{
		"nombre": "No confíes",
		"par": 28,
		"filas": [
			"NN....NN",
			"INNAANNM",
			".NF..FN.",
			"NNN..NON",
			"FNN..NNF",
			".NNFFNN.",
			".FFNNFF.",
		],
		"interruptores": {
			Vector2i(6, 3): {"cierra": [Vector2i(3, 1), Vector2i(4, 1)]},
		},
	},
	{
		"nombre": "Casi",
		"par": 30,
		"filas": [
			"NNFNNN.",
			"NNINFFN",
			"...A.NF",
			"...A.NF",
			"NOMNFFN",
			"NNFNNN.",
		],
		"interruptores": {
			Vector2i(1, 4): {"cierra": [Vector2i(3, 2), Vector2i(3, 3)]},
		},
	},
	{
		"nombre": "Te lo advertí",
		"par": 32,
		"filas": [
			".....NNN.....",
			"NFF.NNNNN.FFN",
			"FNFNNNFNNNFNF",
			"N.NN.NBN.IX.N",
			"N.NM.XBN.NN.N",
			"FNFNNNFNNNFNF",
			"NFF.NNNNN.FFN",
			".....NNN.....",
		],
		"interruptores": {
			Vector2i(5, 4): {"cierra": [Vector2i(6, 3), Vector2i(6, 4)]},
			Vector2i(10, 3): {"abre": [Vector2i(6, 3), Vector2i(6, 4)]},
		},
	},
	{
		"nombre": "Suelo traicionero",
		"par": 30,
		"filas": [
			".IFFAAFFM.",
			".FFN..NFF.",
			"NNNN..NNNN",
			"N.A.NN...N",
			"FNNFNNFNNF",
			"NNONNNNNNN",
			"ON.N..N.NN",
		],
		"interruptores": {
			Vector2i(2, 5): {"cierra": [Vector2i(2, 3)]},
			Vector2i(0, 6): {"cierra": [Vector2i(4, 0), Vector2i(5, 0)]},
		},
	},
	{
		"nombre": "Sonrisa falsa",
		"par": 36,
		"filas": [
			".NNFNNIO...",
			".NNNNFNFFNN",
			"....O.B.FFF",
			"NFNFFNFFNFN",
			"FFF.A.N....",
			"NNFFNFNNNN.",
			"...NMNNFNN.",
		],
		"interruptores": {
			Vector2i(4, 2): {"cierra": [Vector2i(4, 4)]},
			Vector2i(7, 0): {"abre": [Vector2i(6, 2)]},
		},
	},
	{
		"nombre": "La trampa",
		"par": 30,
		"filas": [
			"....NNNNN....",
			"NFNIN...NMNFN",
			"B.FNNNNNNNF..",
			"NNNF.NFN.FNNN",
			"NFF..N.N..FFN",
			".NN..A....XN.",
			"NFNN.A...NNFN",
			"NNNNFF.FFNNNN",
			".N.NNONNNN.N.",
		],
		"interruptores": {
			Vector2i(5, 8): {"cierra": [Vector2i(5, 5), Vector2i(5, 6)]},
			Vector2i(10, 5): {"abre": [Vector2i(0, 2)]},
		},
	},
	{
		"nombre": "Sin salida",
		"par": 28,
		"filas": [
			"NNNN.NNXNNNF",
			"NNNNNNN..NNI",
			"FNNN.FFAAFA.",
			"FNNN.FF..F..",
			"NNNNNNN..NNM",
			"NXNN.NNNNNNF",
		],
		"interruptores": {
			Vector2i(7, 0): {"cierra": [Vector2i(10, 2)]},
			Vector2i(1, 5): {"cierra": [Vector2i(7, 2), Vector2i(8, 2)]},
		},
	},
	{
		"nombre": "Pisa con cuidado",
		"par": 29,
		"filas": [
			"..NN...NN..",
			".FNN...NNF.",
			"NFNF...FNFN",
			"NNNNNANNNOX",
			"B.ON...NNA.",
			"NNN.....NNN",
			".NFINNNMFX.",
			".NN.NNN.NN.",
		],
		"interruptores": {
			Vector2i(9, 3): {"cierra": [Vector2i(9, 4)]},
			Vector2i(9, 6): {"abre": [Vector2i(0, 4)]},
			Vector2i(2, 4): {"cierra": [Vector2i(5, 3)]},
			Vector2i(10, 3): {"cierra": [Vector2i(0, 4)]},
		},
	},
	{
		"nombre": "Naranja amarga",
		"par": 32,
		"filas": [
			".FNAANF.",
			".FN..NF.",
			".NNNNNN.",
			"NNF..FNN",
			"I..NNA.M",
			"N.NNNX.N",
			"NNNFFNNN",
			"NNN..NNN",
			".NX..NN.",
		],
		"interruptores": {
			Vector2i(5, 5): {"cierra": [Vector2i(5, 4)]},
			Vector2i(2, 8): {"cierra": [Vector2i(3, 0), Vector2i(4, 0)]},
		},
	},
	{
		"nombre": "Engaño",
		"par": 36,
		"filas": [
			".F.NINNN",
			"NNNN..NN",
			"NNNFNNNN",
			"N.A.NNFF",
			"N.A.NNFF",
			"NNNFNNNN",
			"NONN..NN",
			".F.NMNNN",
		],
		"interruptores": {
			Vector2i(1, 6): {"cierra": [Vector2i(2, 3), Vector2i(2, 4)]},
		},
	},
	{
		"nombre": "Callejón",
		"par": 31,
		"filas": [
			"MFNBBNFI",
			"FFN..NFF",
			".FFNNFF.",
			".NFFFFN.",
			"A..A....",
			"NNOA.NXN",
			"NFNNNNFN",
			"NNN..NNX",
		],
		"interruptores": {
			Vector2i(2, 5): {"cierra": [Vector2i(3, 4), Vector2i(3, 5)]},
			Vector2i(6, 5): {"cambia": [Vector2i(3, 0), Vector2i(4, 0)]},
			Vector2i(7, 7): {"cambia": [Vector2i(0, 4)]},
		},
	},
	{
		"nombre": "Error fatal",
		"par": 41,
		"filas": [
			".NNAANO.",
			"NNM..NNN",
			"NNN..NNN",
			"FF....FF",
			"FF....FF",
			"NNN..ONN",
			"NNNBBION",
			".NN..NN.",
		],
		"interruptores": {
			Vector2i(6, 6): {"cierra": [Vector2i(3, 6), Vector2i(4, 6)]},
			Vector2i(5, 5): {"cierra": [Vector2i(3, 0), Vector2i(4, 0)]},
			Vector2i(6, 0): {"abre": [Vector2i(3, 6), Vector2i(4, 6)]},
		},
	},
	{
		"nombre": "¿Seguro?",
		"par": 42,
		"filas": [
			"NNNNFNNFNN",
			"..NFNNNNNM",
			"...N.F..A.",
			"...N.F..A.",
			"..NFNNONNI",
			"NNNNFNNFNN",
		],
		"interruptores": {
			Vector2i(6, 4): {"cierra": [Vector2i(8, 2), Vector2i(8, 3)]},
		},
	},
	{
		"nombre": "Ni lo pienses",
		"par": 38,
		"filas": [
			"..NNFN.NFNN..",
			".FINNNBNNNMF.",
			"NNFFF...FFFNN",
			"N..FN.B.NF..N",
			"FFN.ANNN..XFF",
			"NNN.NN.NN.NNN",
			".NNNFNNNFNNN.",
			".NNN.NON.NNN.",
			".N.N.F.F.X.N.",
		],
		"interruptores": {
			Vector2i(6, 7): {"cierra": [Vector2i(4, 4)]},
			Vector2i(10, 4): {"cambia": [Vector2i(6, 1)]},
			Vector2i(9, 8): {"cambia": [Vector2i(6, 3)]},
		},
	},
	{
		"nombre": "Paciencia",
		"par": 35,
		"filas": [
			"NFN.OBFNNN.",
			"NNNFN..MNNN",
			"N.NNNFNFFN.",
			"N..NX.A....",
			"N.ONNFNFFNB",
			"XNNFN..INNN",
			"NFN.N.FNNN.",
		],
		"interruptores": {
			Vector2i(4, 0): {"cierra": [Vector2i(5, 0)]},
			Vector2i(0, 5): {"cierra": [Vector2i(6, 3)]},
			Vector2i(4, 3): {"abre": [Vector2i(10, 4)]},
			Vector2i(2, 4): {"cambia": [Vector2i(5, 0)]},
		},
	},
]
