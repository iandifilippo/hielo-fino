shader_type spatial;
render_mode specular_schlick_ggx, fog_disabled;

// EL BLOQUE: UNA PIEZA DE ACERO MACIZO. CEPILLADO A LO LARGO, MÁS GASTADO Y CLARO EN LAS ARISTAS
// (DONDE ROZA), CON UNA BANDA GRABADA EN CADA PUNTA. REFLEJA EL CIELO: POR ESO SE VE PESADO.
// color_oscuro ES EL METAL Y color_claro EL DESGASTE DE LAS ARISTAS (LOS CAMBIA pieles.gd)

uniform vec4 color_claro : source_color = vec4(0.78, 0.82, 0.88, 1.0);
uniform vec4 color_oscuro : source_color = vec4(0.25, 0.27, 0.31, 1.0);
uniform vec3 medio = vec3(0.5, 1.0, 0.5);   // MEDIO TAMAÑO DE LA PIEZA (PARA SABER DÓNDE ESTÁN LAS ARISTAS)
uniform float aspereza : hint_range(0.0, 1.0) = 0.36;
uniform vec4 color_grabado : source_color = vec4(0.45, 0.85, 1.0, 1.0);
uniform float fuerza_grabado : hint_range(0.0, 4.0) = 1.2;
uniform float fuerza_reflejo : hint_range(0.0, 2.0) = 0.9;
uniform vec4 color_horizonte : source_color = vec4(0.35, 0.75, 0.9, 1.0);   // EL TONO DE LA AURORA EN EL REFLEJO

varying vec3 pos_local;
varying vec3 normal_local;

float azar(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(azar(i), azar(i + vec2(1, 0)), f.x), mix(azar(i + vec2(0, 1)), azar(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	pos_local = VERTEX;
	normal_local = NORMAL;
}

void fragment() {
	// QUÉ TAN CERCA DE UNA ARISTA: 0 EN MEDIO DE UNA CARA, 1 SOBRE EL FILO
	vec3 d = medio - abs(pos_local);
	vec3 a = abs(normal_local);
	float lejos_u = a.x > 0.5 ? min(d.y, d.z) : (a.y > 0.5 ? min(d.x, d.z) : min(d.x, d.y));
	float filo = 1.0 - smoothstep(0.0, 0.09, lejos_u);

	// CEPILLADO: RAYAS FINAS A LO LARGO DE LA PIEZA
	float rayas = ruido(vec2(pos_local.x * 90.0 + pos_local.z * 90.0, pos_local.y * 3.0)) * 0.5
		+ ruido(vec2(pos_local.x * 260.0 - pos_local.z * 200.0, pos_local.y * 6.0)) * 0.5;
	// MANCHAS GRANDES Y SUAVES: EL METAL NUNCA ES PAREJO
	float mancha = ruido(pos_local.xy * 3.0 + pos_local.zz * 2.0);

	vec3 base = color_oscuro.rgb * (0.85 + mancha * 0.3 + rayas * 0.12);
	ALBEDO = mix(base, color_claro.rgb, filo * 0.75);
	METALLIC = 0.8;
	ROUGHNESS = clamp(aspereza + (rayas - 0.5) * 0.12 + mancha * 0.1 - filo * 0.18, 0.08, 1.0);
	SPECULAR = 0.6;

	// GRABADO: UNA LÍNEA QUE RODEA LA PIEZA CERCA DE CADA PUNTA (POR EL EJE LARGO)
	float largo = max(medio.x, max(medio.y, medio.z));
	float eje = medio.y >= largo - 0.001 ? pos_local.y : (medio.x >= largo - 0.001 ? pos_local.x : pos_local.z);
	float banda = abs(abs(eje) - (largo - 0.16));
	float linea = 1.0 - smoothstep(0.008, 0.016, banda);
	vec3 L = medio.y >= largo - 0.001 ? vec3(0, 1, 0) : (medio.x >= largo - 0.001 ? vec3(1, 0, 0) : vec3(0, 0, 1));
	float lado = 1.0 - smoothstep(0.5, 0.9, abs(dot(normal_local, L)));   // SOLO EN LAS CARAS LARGAS
	EMISSION = color_grabado.rgb * linea * fuerza_grabado * lado;

	// REFLEJO DE ESTUDIO: DE NOCHE EL METAL NO TIENE QUÉ REFLEJAR Y SE VE COMO PLÁSTICO OSCURO.
	// SE INVENTA UN ENTORNO: CIELO CLARO ARRIBA, UNA FRANJA BRILLANTE EN EL HORIZONTE Y SUELO OSCURO
	vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
	float cielo = smoothstep(-0.6, 0.9, r.y);
	float franja = exp(-pow((r.y + 0.08) * 5.0, 2.0));          // HORIZONTE: UN POCO BAJO, LO VEN LOS LADOS
	float luz_arriba = pow(clamp(r.y, 0.0, 1.0), 6.0);          // LA LUNA ENCIMA
	vec3 entorno = mix(vec3(0.07, 0.09, 0.12), vec3(0.3, 0.36, 0.46), cielo) + color_horizonte.rgb * franja * 0.7 + vec3(0.6) * luz_arriba;
	float borde = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	float lisura = 1.0 - ROUGHNESS;
	EMISSION += entorno * ALBEDO * fuerza_reflejo * (0.55 + borde * 0.8) * (0.4 + lisura) * (1.0 - linea);
	ALBEDO = mix(ALBEDO, vec3(0.02), linea * 0.8);
}
