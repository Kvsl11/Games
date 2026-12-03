shader_type canvas_item;
// Chão sem emendas: mistura duas amostras da textura (girada e em outra escala) com ruído
// para esconder a repetição, e funde as bordas da área com contorno irregular.
uniform vec2 size = vec2(1000.0, 1000.0);
uniform float feather = 140.0;
uniform float tile = 512.0;
uniform bool edges = true;
varying vec2 local;

void vertex() {
	local = VERTEX;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 uv = local / tile;
	vec4 a = texture(TEXTURE, uv);
	mat2 rot = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8));
	vec4 b = texture(TEXTURE, rot * uv * 0.77 + vec2(0.37, 0.11));
	float n = noise(local / 260.0) * 0.7 + noise(local / 70.0) * 0.3;
	vec4 c = mix(a, b, smoothstep(0.35, 0.65, n));
	c.rgb *= 0.82 + 0.34 * noise(local / 700.0 + 13.0);
	float alpha = 1.0;
	if (edges) {
		float d = min(min(local.x, local.y), min(size.x - local.x, size.y - local.y));
		float wob = (noise(local / 90.0) - 0.5) * feather * 1.1 + (noise(local / 25.0) - 0.5) * feather * 0.25;
		alpha = smoothstep(0.0, feather, d + wob - feather * 0.15);
	}
	COLOR = vec4(c.rgb, c.a * alpha);
}
