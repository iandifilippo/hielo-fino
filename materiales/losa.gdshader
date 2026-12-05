shader_type spatial;
render_mode specular_schlick_ggx, fog_disabled;

// PLACA DE HIELO DEL TABLERO. ARRIBA NIEVE COMPACTA (O HIELO CLARO SI cristal = 1),
// A LOS LADOS HIELO QUE SE OSCURECE HACIA ABAJO COMO SI TUVIERA FONDO.
// SIN TEXTURAS: TODO SALE DE RUIDO, ASÍ FUNCIONA EN EL RENDERIZADOR COMPATIBILITY (WEB)

uniform vec4 color_cara : source_color = vec4(0.74, 0.8, 0.88, 1.0);    // CARA DE ARRIBA
uniform vec4 color_lado : source_color = vec4(0.62, 0.84, 0.97, 1.0);   // CANTO, PARTE DE ARRIBA
uniform vec4 color_fondo : source_color = vec4(0.07, 0.24, 0.42, 1.0);  // CANTO, PARTE DE ABAJO
uniform float cristal : hint_range(0.0, 1.0) = 0.0;   // 0 NIEVE, 1 HIELO TRANSPARENTE
uniform float escarcha : hint_range(0.0, 2.0) = 1.0;  // CUÁNTOS DESTELLOS TIENE LA NIEVE
uniform float alto = 0.3;                             // ALTO DE LA PLACA (PARA EL DEGRADADO)
uniform float luz_propia : hint_range(0.0, 1.0) = 0.03;
uniform float grieta : hint_range(0.0, 1.0) = 0.0;     // 1 = LE QUEDA UN SOLO GOLPE: SE VE QUEBRADA

varying vec3 pos_local;
varying vec3 normal_local;
varying vec3 pos_mundo;

float azar(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(azar(i), azar(i + vec2(1, 0)), f.x), mix(azar(i + vec2(0, 1)), azar(i + vec2(1, 1)), f.x), f.y);
}

float capas(vec2 p) {
	return ruido(p) * 0.55 + ruido(p * 2.1 + 7.3) * 0.3 + ruido(p * 4.7 + 1.9) * 0.15;
}

// CELDAS DE VORONOI: DEVUELVE LA DISTANCIA AL BORDE ENTRE DOS CELDAS (LAS GRIETAS VAN AHÍ)
float borde_celdas(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 mejor = vec2(0.0);
	vec2 cel = vec2(0.0);
	float d1 = 8.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 o = vec2(azar(i + g), azar(i + g + 17.0));
			vec2 r = g + o - f;
			float d = dot(r, r);
			if (d < d1) { d1 = d; mejor = r; cel = g; }
		}
	}
	float borde = 8.0;
	for (int y = -2; y <= 2; y++) {
		for (int x = -2; x <= 2; x++) {
			vec2 g = cel + vec2(float(x), float(y));
			vec2 o = vec2(azar(i + g), azar(i + g + 17.0));
			vec2 r = g + o - f;
			if (dot(mejor - r, mejor - r) > 0.0001) {
				borde = min(borde, dot(0.5 * (mejor + r), normalize(r - mejor)));
			}
		}
	}
	return borde;
}

void vertex() {
	pos_local = VERTEX;
	normal_local = NORMAL;
	pos_mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float arriba = smoothstep(0.55, 0.95, normal_local.y);
	vec2 p = pos_mundo.xz;

	// ---- CARA DE ARRIBA ----
	float n = capas(p * 3.0);
	vec3 nieve = color_cara.rgb * (0.88 + n * 0.16);
	// LA ORILLA DE ARRIBA UN POCO MÁS OSCURA: SE LEE MEJOR DÓNDE TERMINA CADA PLACA
	vec2 orilla = 0.48 - abs(pos_local.xz);
	nieve *= 0.9 + 0.1 * smoothstep(0.0, 0.08, min(orilla.x, orilla.y));
	// HIELO CLARO: SE VE "HACIA ADENTRO" CON MANCHAS MÁS OSCURAS Y VETAS BLANCAS
	float hondo = capas(p * 1.6 + 3.0);
	float veta = smoothstep(0.47, 0.5, ruido(p * 5.0 + vec2(hondo * 2.0))) * (1.0 - smoothstep(0.5, 0.53, ruido(p * 5.0 + vec2(hondo * 2.0))));
	vec3 hielo = mix(color_fondo.rgb * 1.6, color_lado.rgb, hondo * 0.8) + veta * 0.25;
	vec3 cara = mix(nieve, hielo, cristal);

	// ---- CANTO ----
	float y01 = clamp(pos_local.y / alto + 0.5, 0.0, 1.0);
	vec3 lado = mix(color_fondo.rgb, color_lado.rgb, pow(y01, 0.8));
	lado *= 0.92 + ruido(vec2(p.x + p.y, pos_local.y * 14.0)) * 0.12;   // VETAS VERTICALES SUAVES
	lado = mix(lado, color_cara.rgb, smoothstep(0.86, 1.0, y01) * 0.6); // LABIO DE NIEVE ARRIBA

	ALBEDO = mix(lado, cara, arriba);

	// GRIETAS: LÍNEAS QUEBRADAS ENTRE CELDAS, CON UN FILO BLANCO Y EL CENTRO OSCURO, SOLO ARRIBA
	float trazo = 0.0;
	if (grieta > 0.0) {
		vec2 q = p * 1.5 + vec2(ruido(p * 7.0), ruido(p * 7.0 + 5.0)) * 0.25;
		float b = borde_celdas(q);
		// NO TODOS LOS BORDES SE PARTEN: SOLO ALGUNOS TRAMOS, ASÍ PARECE UNA FRACTURA Y NO UN MOSAICO
		float tramo = smoothstep(0.45, 0.6, ruido(p * 2.3 + 9.0));
		float centro = (1.0 - smoothstep(0.0, 0.01, b)) * tramo;
		float filo = (1.0 - smoothstep(0.01, 0.03, b)) * tramo;
		trazo = filo * arriba * grieta;
		ALBEDO = mix(ALBEDO, vec3(0.92, 0.97, 1.0), (filo - centro) * arriba * grieta);
		ALBEDO = mix(ALBEDO, color_fondo.rgb * 0.5, centro * arriba * grieta);
	}

	// DESTELLOS: CHISPITAS QUE PRENDEN SEGÚN DESDE DÓNDE MIRA LA CÁMARA (SOLO ARRIBA)
	vec2 celda = floor(p * 40.0);
	float chispa = step(0.985, azar(celda)) * step(0.82, fract(azar(celda + 3.1) * 7.0 + dot(VIEW, vec3(2.3, 1.7, 3.1))));
	float destello = chispa * arriba * escarcha * (1.0 - cristal * 0.6);

	ROUGHNESS = mix(mix(0.72, 0.12, cristal), 0.38, 1.0 - arriba);
	SPECULAR = mix(0.25, 0.65, cristal);
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	EMISSION = ALBEDO * luz_propia + vec3(destello * 1.6) + vec3(0.5, 0.75, 1.0) * trazo * 0.25 + color_lado.rgb * fresnel * 0.15 * (1.0 - arriba);
}
