shader_type canvas_item;
// Água viva: ondulação, reflexo do luar e anéis de chuva. Usa a textura da água (ou uma cor base).
uniform vec3 deep : source_color = vec3(0.13, 0.18, 0.27);
uniform float tile = 256.0;
uniform bool has_tex = false;
varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 w = world;
	vec2 wave = vec2(sin(w.y * 0.035 + TIME * 1.3), cos(w.x * 0.03 + TIME * 1.1)) * 6.0;
	vec3 c = deep;
	if (has_tex) {
		c = texture(TEXTURE, (w + wave) / tile).rgb;
	}
	// faixas de luar se mexendo
	float shine = smoothstep(0.82, 1.0, sin(w.x * 0.02 + w.y * 0.05 + TIME * 0.9) * sin(w.y * 0.03 - TIME * 0.6));
	c += vec3(0.6, 0.65, 0.85) * shine * 0.5;
	// anéis de chuva
	vec2 cell = floor(w / 60.0);
	float rnd = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
	vec2 center = (cell + vec2(fract(rnd * 7.3), fract(rnd * 3.1))) * 60.0;
	float k = fract(TIME * 0.7 + rnd);
	float d = distance(w, center);
	float ring = smoothstep(2.0, 0.0, abs(d - k * 22.0)) * (1.0 - k);
	c += vec3(0.6, 0.65, 0.8) * ring * 0.35;
	COLOR = vec4(c, 1.0);
}
