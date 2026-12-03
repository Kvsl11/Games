shader_type canvas_item;
// Fogo vivo: pixels quentes e claros (chamas) tremulam, pulsam e balançam um pouco.
uniform float phase = 0.0;
uniform float speed = 9.0;

void fragment() {
	float wob = sin(TIME * 7.0 + phase + UV.y * 30.0) * 0.004 * (1.0 - UV.y);
	vec4 t = texture(TEXTURE, UV + vec2(wob, 0.0));
	float lum = max(t.r, max(t.g, t.b));
	float warm = smoothstep(0.55, 0.85, lum) * smoothstep(0.0, 0.15, t.r - t.b);
	float flick = 0.82 + 0.12 * sin(TIME * speed + phase) + 0.08 * sin(TIME * 23.0 + phase * 1.7) + 0.05 * sin(TIME * 41.0 + phase * 0.3);
	vec3 c = t.rgb * mix(1.0, flick * 1.35, warm);
	c += vec3(1.0, 0.55, 0.2) * warm * 0.25 * (flick - 0.8);
	COLOR = vec4(c, t.a);
}
