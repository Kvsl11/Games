shader_type canvas_item;
// Balanço com o vento: a parte de cima do sprite oscila, a base fica parada.
uniform float strength = 5.0;
uniform float speed = 1.4;
uniform vec3 tint : source_color = vec3(1.0);

void vertex() {
	float top = 1.0 - UV.y;
	vec2 world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	VERTEX.x += sin(TIME * speed + world.x * 0.013 + world.y * 0.007) * strength * top * top;
}

void fragment() {
	vec4 t = texture(TEXTURE, UV);
	COLOR = vec4(t.rgb * tint, t.a) * COLOR;
}
