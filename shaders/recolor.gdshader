shader_type canvas_item;
// Troca as "cores-chave" da arte pela cor escolhida na criação do personagem:
//   cabelo pintado em verde puro  -> hair_color
//   casaco pintado em azul puro   -> coat_color
//   pele (tons alaranjados)       -> multiplicada por skin_tint
// Também faz o flash de dano e a dissolução da morte.
uniform bool use_keys = false;
uniform vec3 hair_color : source_color = vec3(0.35, 0.23, 0.13);
uniform vec3 coat_color : source_color = vec3(0.23, 0.16, 0.13);
uniform vec3 skin_tint : source_color = vec3(1.0);
uniform float flash = 0.0;
uniform vec3 flash_color : source_color = vec3(1.0, 0.25, 0.25);
uniform float dissolve = 0.0;
uniform vec3 tint : source_color = vec3(1.0);

vec3 rgb2hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	float e = 1.0e-10;
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}

float hue_band(float h, float center, float width) {
	float d = abs(h - center);
	d = min(d, 360.0 - d);
	return 1.0 - smoothstep(width * 0.6, width, d);
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec3 c = tex.rgb;
	if (use_keys) {
		vec3 hsv = rgb2hsv(c);
		float h = hsv.x * 360.0;
		float sat = smoothstep(0.28, 0.5, hsv.y);
		float v = hsv.z;
		float hair_w = hue_band(h, 135.0, 40.0) * sat;
		float coat_w = hue_band(h, 228.0, 34.0) * sat;
		// sombreamento: usa o brilho do pixel original
		vec3 hair = hair_color * (0.25 + v * 1.15);
		vec3 coat = coat_color * (0.25 + v * 1.15);
		c = mix(c, hair, hair_w);
		c = mix(c, coat, coat_w);
		float skin_w = hue_band(h, 25.0, 22.0) * smoothstep(0.12, 0.22, hsv.y) * (1.0 - smoothstep(0.7, 0.85, hsv.y)) * smoothstep(0.3, 0.45, v);
		c = mix(c, c * skin_tint, skin_w);
	}
	c *= tint;
	c = mix(c, flash_color, clamp(flash, 0.0, 1.0));
	float a = tex.a;
	if (dissolve > 0.0) {
		float n = fract(sin(dot(floor(UV * 48.0), vec2(12.9898, 78.233))) * 43758.5453);
		if (n < dissolve) {
			a = 0.0;
		} else if (n < dissolve + 0.06) {
			c = vec3(0.9, 0.1, 0.12);
		}
	}
	COLOR = vec4(c, a) * COLOR;
}
