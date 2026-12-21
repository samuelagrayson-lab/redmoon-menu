shader_type canvas_item;

uniform vec4 core_color : source_color = vec4(1.0, 0.91, 0.66, 1.0);
uniform vec4 glow_color : source_color = vec4(1.0, 0.61, 0.15, 0.92);
uniform float line_y : hint_range(0.0, 1.0) = 0.56;
uniform float core_thickness : hint_range(0.01, 0.25) = 0.065;
uniform float glow_spread : hint_range(0.05, 0.6) = 0.28;
uniform float pulse_speed : hint_range(0.0, 4.0) = 1.4;
uniform float pulse_amount : hint_range(0.0, 0.3) = 0.05;

void fragment() {
	float h_fade = smoothstep(0.0, 0.05, UV.x) * smoothstep(1.0, 0.95, UV.x);
	float dist = abs(UV.y - line_y);
	float pulse = 1.0 + sin(TIME * pulse_speed) * pulse_amount;

	float core_mask = (1.0 - smoothstep(core_thickness * 0.3, core_thickness, dist)) * h_fade;
	float halo_mask = pow(clamp(1.0 - dist / max(glow_spread, 0.001), 0.0, 1.0), 2.5) * h_fade;

	vec3 rgb = mix(glow_color.rgb, core_color.rgb, clamp(core_mask * 1.2, 0.0, 1.0));
	float alpha = clamp((halo_mask * glow_color.a * 0.78 + core_mask * core_color.a) * pulse, 0.0, 1.0);

	COLOR = vec4(rgb, alpha);
}
