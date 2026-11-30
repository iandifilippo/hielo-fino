shader_type sky;

// CIELO CON CICLO DE DÍA. LOS COLORES LOS PONE ambiente.gd SEGÚN LA HORA (VER ciclo_dia.gd)
// TRAE: DEGRADADO, NUBES ESTIRADAS COMO PINCELADAS, RESPLANDOR DEL SOL, LUNA Y POCAS ESTRELLAS
uniform vec3 color_arriba : source_color = vec3(0.26, 0.22, 0.58);
uniform vec3 color_horizonte : source_color = vec3(0.9, 0.46, 0.6);
uniform vec3 color_sol : source_color = vec3(1.0, 0.55, 0.4);
uniform vec3 color_nubes : source_color = vec3(1.0, 0.55, 0.68);
uniform vec3 direccion_sol = vec3(-1.0, 0.1, -0.55);
uniform float fuerza_sol = 1.0;
uniform float fuerza_nubes = 0.6;
uniform float estrellas = 0.0;           // 0 = DE DÍA, 1 = NOCHE COMPLETA
uniform float fuerza_luna = 0.0;
uniform float cantidad_estrellas = 0.9975;   // MÁS CERCA DE 1 = MENOS ESTRELLAS
uniform float brillo_estrellas = 0.7;

float azar(vec3 p) {
	return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}

float azar2(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// RUIDO SUAVE QUE SE REPITE EN X CADA «periodo» CELDAS: ASÍ NO SE VE COSTURA AL DAR LA VUELTA AL CIELO
float ruido_c(vec2 p, float periodo) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float x0 = mod(i.x, periodo);
	float x1 = mod(i.x + 1.0, periodo);
	float a = azar2(vec2(x0, i.y));
	float b = azar2(vec2(x1, i.y));
	float c = azar2(vec2(x0, i.y + 1.0));
	float d = azar2(vec2(x1, i.y + 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void sky() {
	vec3 d = EYEDIR;
	float alto = clamp(d.y, 0.0, 1.0);
	vec3 color = mix(color_horizonte, color_arriba, pow(alto, 0.5));

	vec3 sol = normalize(direccion_sol);
	float cerca_sol = max(dot(d, sol), 0.0);

	// NUBES ESTIRADAS EN HORIZONTAL, COMO PINCELADAS, QUE AVANZAN MUY DESPACIO
	float banda = smoothstep(0.0, 0.12, d.y) * (1.0 - smoothstep(0.3, 0.75, d.y));
	vec2 p = vec2(atan(d.x, d.z) * 0.7957747 + TIME * 0.03, d.y * 16.0);
	float n = ruido_c(p, 5.0) * 0.6 + ruido_c(vec2(p.x * 2.0 - TIME * 0.02, p.y * 2.3 + 7.0), 10.0) * 0.4;
	float mancha = smoothstep(0.45, 0.8, n) * banda;
	vec3 tono = color_nubes * (0.8 + cerca_sol * 0.8);
	color = mix(color, tono, mancha * fuerza_nubes);

	// RESPLANDOR DEL SOL Y SU DISCO
	color += color_sol * (pow(cerca_sol, 5.0) * 0.3 + pow(cerca_sol, 60.0) * 0.5) * fuerza_sol;
	color += color_sol * smoothstep(0.9993, 0.9998, cerca_sol) * fuerza_sol;

	// LUNA EN EL LADO CONTRARIO AL SOL
	float cerca_luna = dot(d, -sol);
	color += vec3(0.8, 0.88, 1.0) * (smoothstep(0.9993, 0.9997, cerca_luna) * 0.8 + pow(max(cerca_luna, 0.0), 80.0) * 0.15) * fuerza_luna;

	// ESTRELLAS QUE TITILAN DESPACIO, SOLO CUANDO OSCURECE
	vec3 celda = floor(d * 180.0);
	float r = azar(celda);
	if (r > cantidad_estrellas && d.y > 0.05) {
		float titila = 0.7 + 0.3 * sin(TIME * 0.9 + r * 60.0);
		color += vec3(brillo_estrellas * titila) * estrellas;
	}
	COLOR = color;
}
