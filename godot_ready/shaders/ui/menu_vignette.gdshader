shader_type canvas_item;

uniform vec4 tint_color : source_color = vec4(0.018, 0.024, 0.036, 1.0);
uniform float top_height : hint_range(0.0, 0.5) = 0.16;
uniform float top_strength : hint_range(0.0, 1.0) = 0.86;
uniform float bottom_height : hint_range(0.0, 0.5) = 0.11;
uniform float bottom_strength : hint_range(0.0, 1.0) = 0.84;
uniform float left_width : hint_range(0.0, 0.5) = 0.30;
uniform float left_strength : hint_range(0.0, 1.0) = 0.78;
uniform float right_width : hint_range(0.0, 0.5) = 0.22;
uniform float right_strength : hint_range(0.0, 1.0) = 0.76;

void fragment() {
	float top_mask = (1.0 - smoothstep(0.0, max(top_height, 0.001), UV.y)) * top_strength;
	float bottom_mask = (1.0 - smoothstep(0.0, max(bottom_height, 0.001), 1.0 - UV.y)) * bottom_strength;
	float left_mask = (1.0 - smoothstep(0.0, max(left_width, 0.001), UV.x)) * left_strength;
	float right_mask = (1.0 - smoothstep(0.0, max(right_width, 0.001), 1.0 - UV.x)) * right_strength;

	float alpha = 1.0 - (1.0 - top_mask) * (1.0 - bottom_mask) * (1.0 - left_mask) * (1.0 - right_mask);
	COLOR = vec4(tint_color.rgb, clamp(alpha, 0.0, 1.0) * tint_color.a);
}
