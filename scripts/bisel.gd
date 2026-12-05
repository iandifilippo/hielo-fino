class_name Bisel
extends RefCounted

# CAJAS CON LAS ARISTAS REDONDEADAS. UNA CAJA NORMAL TIENE BORDES VIVOS Y NO ATRAPA LA LUZ;
# CON EL BISEL CADA ARISTA TIENE SU BRILLO Y LAS CASILLAS Y EL BLOQUE SE VEN COMO OBJETOS DE VERDAD.
#
# CÓMO SE ARMA: SE RECORRE LA SUPERFICIE DE UNA CAJA CON UNA CUADRÍCULA Y CADA PUNTO SE EMPUJA
# HACIA UNA CAJA MÁS PEQUEÑA "INFLADA" CON UN RADIO. LAS FILAS DE LA CUADRÍCULA SE PONEN JUSTO
# DONDE EMPIEZA LA CURVA (CON tan) PARA QUE LOS SEGMENTOS DEL BISEL QUEDEN PAREJOS.

static var _hechas := {}   # LAS MALLAS YA HECHAS: LA MISMA MEDIDA SE REUSA

static func caja(tam: Vector3, radio: float, pasos := 3) -> ArrayMesh:
	var clave := "%s|%s|%d" % [tam, radio, pasos]
	if _hechas.has(clave):
		return _hechas[clave]
	var malla := _armar(tam * 0.5, minf(radio, minf(tam.x, minf(tam.y, tam.z)) * 0.5 - 0.001), pasos)
	_hechas[clave] = malla
	return malla

# POSICIONES DE LA CUADRÍCULA SOBRE UN EJE DE MEDIO LARGO h: LOS DOS BISELES Y NADA EN MEDIO (ES PLANO)
static func _cortes(h: float, r: float, pasos: int) -> PackedFloat32Array:
	var lista := PackedFloat32Array()
	for i in range(pasos, -1, -1):
		lista.append(-(h - r) - r * tan(deg_to_rad(45.0 * i / pasos)))
	for i in range(0, pasos + 1):
		lista.append((h - r) + r * tan(deg_to_rad(45.0 * i / pasos)))
	return lista

static func _armar(h: Vector3, r: float, pasos: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var adentro := h - Vector3(r, r, r)
	# CADA CARA: EL EJE QUE MIRA AFUERA Y LOS DOS EJES QUE LA RECORREN
	for eje in 3:
		for signo in [-1.0, 1.0]:
			var u := (eje + 1) % 3
			var v := (eje + 2) % 3
			var cu := _cortes(h[u], r, pasos)
			var cv := _cortes(h[v], r, pasos)
			var filas := []
			for a in cu.size():
				var fila := []
				for b in cv.size():
					var p := Vector3()
					p[eje] = h[eje] * signo
					p[u] = cu[a]
					p[v] = cv[b]
					var centro := p.clamp(-adentro, adentro)
					var normal := (p - centro).normalized()
					fila.append([centro + normal * r, normal])
				filas.append(fila)
			for a in cu.size() - 1:
				for b in cv.size() - 1:
					var q := [filas[a][b], filas[a + 1][b], filas[a + 1][b + 1], filas[a][b + 1]]
					_cuadro(st, q, eje, signo)
	st.index()
	return st.commit()

# DOS TRIÁNGULOS. GODOT DIBUJA LA CARA DE ADELANTE EN SENTIDO HORARIO: SI QUEDÓ AL REVÉS SE VOLTEA
static func _cuadro(st: SurfaceTool, q: Array, eje: int, signo: float) -> void:
	var afuera := Vector3()
	afuera[eje] = signo
	var a: Vector3 = q[0][0]
	var b: Vector3 = q[1][0]
	var c: Vector3 = q[2][0]
	var orden := [0, 1, 2, 0, 2, 3]
	if (b - a).cross(c - a).dot(afuera) > 0.0:
		orden = [0, 2, 1, 0, 3, 2]
	for i in orden:
		var punto: Vector3 = q[i][0]
		st.set_normal(q[i][1])
		# UV PLANO SEGÚN LA CARA (LOS SHADERS USAN LA POSICIÓN, ESTO ES POR SI ACASO)
		st.set_uv(Vector2(punto[(eje + 1) % 3], punto[(eje + 2) % 3]))
		st.add_vertex(punto)
