shader_type sky;

// NOCHE POLAR: DEGRADADO PROFUNDO, ESTRELLAS, UNA FRANJA LECHOSA Y LA AURORA.
// LA AURORA SON CORTINAS: UNA LÍNEA ONDULADA DE LA QUE SALEN RAYOS FINOS HACIA ARRIBA,
// VERDE ABAJO Y DE OTRO COLOR ARRIBA. CADA MODO LE PONE SUS COLORES (ambiente.gd)

uniform vec3 color_arriba : source_color = vec3(0.01, 0.02, 0.05);
uniform vec3 color_horizonte : source_color = vec3(0.03, 0.12, 0.16);
uniform vec3 color_aurora : source_color = vec3(0.15, 1.0, 0.6);
uniform vec3 color_aurora_alto : source_color = vec3(0.45, 0.25, 1.0);
uniform float fuerza_aurora : hint_range(0.0, 3.0) = 1.0;
uniform float giro_aurora = 0.0;          // DESDE QUÉ LADO DEL CIELO SALE
uniform float cantidad_estrellas = 0.9965;
uniform float brillo_estrellas = 0.9;

float azar(vec3 p) {
	return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}

float azar2(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// RUIDO QUE SE REPITE EN X CADA «periodo»: SIN COSTURA AL DAR LA VUELTA AL CIELO
float ruido_c(vec2 p, float periodo) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float x0 = mod(i.x, periodo);
	float x1 = mod(i.x + 1.0, periodo);
	return mix(mix(azar2(vec2(x0, i.y)), azar2(vec2(x1, i.y)), f.x), mix(azar2(vec2(x0, i.y + 1.0)), azar2(vec2(x1, i.y + 1.0)), f.x), f.y);
}

// UNA CORTINA DE AURORA. desfase LA HACE DISTINTA DE LA OTRA
vec3 cortina(vec3 d, float az, float desfase, float base_alto) {
	float t = TIME * 0.04;
	// LA LÍNEA DE ABAJO ONDULA DESPACIO
	float base = base_alto + 0.07 * sin(az * 2.0 + desfase + t * 3.0) + 0.05 * (ruido_c(vec2(az * 3.0 + desfase + t * 2.0, 0.0), 12.0) - 0.5);
	float sobre = d.y - base;
	if (sobre < -0.02) return vec3(0.0);
	// RAYOS FINOS QUE SUBEN (SE MUEVEN DE LADO MUY DESPACIO)
	float rayos = ruido_c(vec2(az * 40.0 + desfase * 13.0 + t * 6.0, 0.0), 480.0) * 0.6 + ruido_c(vec2(az * 110.0 - t * 4.0, 1.0), 1320.0) * 0.4;
	rayos = pow(rayos, 1.6);
	float abajo = smoothstep(-0.02, 0.015, sobre);
	float sube = exp(-max(sobre, 0.0) * 5.5);
	// ZONAS DONDE LA CORTINA SE APAGA: NO ES UNA FRANJA PAREJA
	float zona = smoothstep(0.25, 0.7, ruido_c(vec2(az * 1.3 + desfase + t, 3.0), 6.0));
	vec3 col = mix(color_aurora, color_aurora_alto, smoothstep(0.0, 0.25, sobre));
	return col * abajo * sube * (0.25 + rayos) * zona;
}

void sky() {
	vec3 d = EYEDIR;
	float alto = clamp(d.y, 0.0, 1.0);
	vec3 color = mix(color_horizonte, color_arriba, pow(alto, 0.45));
	// HACIA ABAJO (BAJO EL HORIZONTE) EL CIELO SE VE EN EL AGUA: MÁS OSCURO
	color = mix(color, color_arriba * 0.6, smoothstep(0.0, -0.3, d.y));

	float az = atan(d.x, d.z) * 0.1591549 + 0.5 + giro_aurora;   // 0..1 ALREDEDOR

	// FRANJA LECHOSA MUY TENUE (LA VÍA LÁCTEA) CRUZANDO EN DIAGONAL
	float via = exp(-pow(dot(d, normalize(vec3(0.3, 0.55, -0.78))) * 4.0, 2.0));
	float polvo = ruido_c(vec2(az * 60.0, d.y * 30.0), 60.0);
	color += vec3(0.08, 0.1, 0.16) * via * (0.4 + polvo * 0.6) * step(0.0, d.y);

	// ESTRELLAS: UNAS GRANDES Y MUCHAS CHIQUITAS
	vec3 celda = floor(d * 220.0);
	float r = azar(celda);
	if (r > cantidad_estrellas && d.y > 0.02) {
		float titila = 0.65 + 0.35 * sin(TIME * 1.3 + r * 80.0);
		color += vec3(0.85, 0.92, 1.0) * brillo_estrellas * titila * (0.4 + via * 0.6);
	}

	// DOS CORTINAS DE AURORA, UNA DETRÁS DE LA OTRA
	if (d.y > 0.0) {
		vec3 aurora = cortina(d, az, 0.0, 0.16) + cortina(d, az + 0.37, 2.3, 0.27) * 0.6;
		color += aurora * fuerza_aurora * smoothstep(0.0, 0.06, d.y);
	}
	// RESPLANDOR BAJO EN EL HORIZONTE, DEL COLOR DE LA AURORA
	color += color_aurora * 0.05 * exp(-abs(d.y) * 12.0) * fuerza_aurora;

	COLOR = color;
}
