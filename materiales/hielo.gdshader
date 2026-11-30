shader_type spatial;
render_mode specular_schlick_ggx, fog_disabled, ambient_light_disabled;   // EL TABLERO NO SE TIÑE CON LA HORA

// HIELO SUAVE Y MINIMALISTA. SIN TEXTURAS, SIRVE EN EL RENDERIZADOR COMPATIBILITY (WEB)
// TODO SE AJUSTA DESDE EL INSPECTOR
uniform vec4 color_claro : source_color = vec4(0.68, 0.80, 0.90, 1.0);
uniform vec4 color_oscuro : source_color = vec4(0.46, 0.64, 0.82, 1.0);
uniform float escala = 2.0;              // TAMAÑO DE LAS MANCHAS SUAVES
uniform float variacion_manchas = 0.5;   // CUÁNTO CAMBIA EL TONO ENTRE ZONAS
uniform float brillo_borde = 0.2;        // LUZ SUAVE EN LOS BORDES SEGÚN LA CÁMARA
uniform float velocidad_brillo = 0.18;   // QUÉ TAN LENTO PASA EL REFLEJO
uniform float fuerza_brillo = 0.1;
uniform float variacion = 1.0;           // 1 = CADA CASILLA TIENE SU PROPIO DIBUJO, 0 = FIJO (EL BLOQUE)
uniform float luz_propia = 0.3;          // EL HIELO BRILLA UN POCO POR SÍ SOLO: SE VE CLARO CON CUALQUIER LUZ

varying vec3 pos_local;
varying vec3 normal_local;
varying vec2 semilla;

float azar(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = azar(i);
	float b = azar(i + vec2(1.0, 0.0));
	float c = azar(i + vec2(0.0, 1.0));
	float d = azar(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void vertex() {
	pos_local = VERTEX;
	normal_local = NORMAL;
	// LA POSICIÓN REDONDEADA EVITA QUE EL DIBUJO TIEMBLE CUANDO LA CASILLA TIEMBLA
	semilla = floor(MODEL_MATRIX[3].xz + 0.5) * variacion;
}

void fragment() {
	vec2 uv = (pos_local.xz + pos_local.yy * 1.3) * escala + semilla * 3.7;
	float n = ruido(uv) * 0.65 + ruido(uv * 2.3 + 11.0) * 0.35;

	vec3 base = mix(color_oscuro.rgb, color_claro.rgb, clamp(0.45 + (n - 0.5) * variacion_manchas * 2.0, 0.0, 1.0));
	// LA CARA DE ARRIBA UN POCO MÁS CLARA
	base = mix(base, color_claro.rgb, clamp(normal_local.y, 0.0, 1.0) * 0.25);

	// UN REFLEJO MUY SUAVE QUE CRUZA LENTAMENTE
	float t = fract((pos_local.x + pos_local.z) * 0.5 + TIME * velocidad_brillo + azar(semilla) * 5.0);
	float reflejo = smoothstep(0.0, 0.1, t) * (1.0 - smoothstep(0.1, 0.25, t));

	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);

	ALBEDO = base;
	ROUGHNESS = 0.4;
	METALLIC = 0.0;
	SPECULAR = 0.35;
	EMISSION = color_claro.rgb * (fresnel * brillo_borde * 0.5 + reflejo * fuerza_brillo) + base * luz_propia;
}
