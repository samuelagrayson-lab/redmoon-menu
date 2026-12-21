shader_type canvas_item;

uniform vec4 line_color : source_color = vec4(0.84, 0.82, 0.78, 0.28);
uniform float is_vertical : hint_range(0.0, 1.0) = 0.0;
uniform float fade_start : hint_range(0.0, 0.49) = 0.06;
uniform float fade_end : hint_range(0.0, 0.49) = 0.06;

void fragment() {
	float axis = mix(UV.x, UV.y, step(0.5, is_vertical));
	float start_fade = fade_start > 0.001 ? smoothstep(0.0, fade_start, axis) : 1.0;
	float end_fade = fade_end > 0.001 ? smoothstep(0.0, fade_end, 1.0 - axis) : 1.0;
	COLOR = vec4(line_color.rgb, line_color.a * start_fade * end_fade);
}
