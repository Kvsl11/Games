shader_type canvas_item;
// Escuridão da noite sobre a tela, com buracos de luz nos lampiões, velas e projéteis.
uniform vec4 night_color : source_color = vec4(0.04, 0.02, 0.08, 0.74);
uniform vec3 warm : source_color = vec3(1.0, 0.62, 0.3);
uniform int light_count = 0;
uniform vec4 lights[32];      // xy = posição na tela (px), z = raio, w = intensidade
uniform vec2 screen_size = vec2(1280.0, 720.0);

void fragment() {
	vec2 p = SCREEN_UV * screen_size;
	float lit = 0.0;
	for (int i = 0; i < 32; i++) {
		if (i >= light_count) {
			break;
		}
		vec4 L = lights[i];
		float d = distance(p, L.xy);
		float f = 1.0 - smoothstep(0.0, L.z, d);
		lit += L.w * f * f;
	}
	lit = clamp(lit, 0.0, 1.0);
	float a = night_color.a * (1.0 - lit);
	// perto das luzes, um brilho alaranjado suave
	vec3 col = mix(night_color.rgb, warm, lit);
	a = max(a, lit * 0.12);
	COLOR = vec4(col, a);
}
