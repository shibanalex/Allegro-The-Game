shader_type canvas_item;
render_mode unshaded, blend_add;

uniform vec4 tint : source_color = vec4(0.65, 0.81, 1.0, 0.08);
uniform float daylight = 1.0;

void fragment() {
	// Diffuse winter light. The crossbar loses definition away from the sill.
	float depth = UV.y;
	float center = 0.245 + 0.48 * depth;
	float radius = 0.245 + 0.20 * depth;
	float x = abs(UV.x - center) / radius;
	float beam = 1.0 - smoothstep(0.07, 1.0, x);
	float mullion = 1.0 - smoothstep(0.0, 0.20 + depth * 0.42, x);
	beam *= 1.0 - 0.36 * mullion * (1.0 - smoothstep(0.05, 0.54, depth));
	float falloff = smoothstep(0.0, 0.11, depth) * (1.0 - smoothstep(0.10, 0.86, depth));
	COLOR = vec4(tint.rgb, tint.a * beam * falloff * daylight);
}
