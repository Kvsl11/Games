shader_type canvas_item;
// Rua de pedra: laterais irregulares que se desfazem no chão.
float hash(float x) {
	return fract(sin(x * 12.9898) * 43758.5453);
}

float noise1(float x) {
	float i = floor(x);
	float f = fract(x);
	return mix(hash(i), hash(i + 1.0), f * f * (3.0 - 2.0 * f));
}

void fragment() {
	float w = (noise1(UV.x * 3.0) - 0.5) * 0.18 + (noise1(UV.x * 11.0 + 5.0) - 0.5) * 0.08;
	float a = smoothstep(0.02, 0.28, UV.y + w) * smoothstep(0.98, 0.72, UV.y - w);
	COLOR.a *= a;
	COLOR.rgb *= 0.85 + 0.3 * noise1(UV.x * 0.7);
}
