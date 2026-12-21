shader_type canvas_item;

uniform float dais_yaw = 0.0;
uniform vec2 dais_center_top = vec2(0.5027, 0.7060);
uniform vec2 dais_radius_top = vec2(0.1860, 0.0410);
uniform vec2 ring_center = vec2(0.5027, 0.7205);
uniform vec2 ring_radius = vec2(0.1930, 0.0485);
uniform float ring_intensity : hint_range(0.0, 2.5) = 1.25;
uniform float back_rim_intensity : hint_range(0.0, 2.0) = 0.72;
uniform vec4 ring_core_color : source_color = vec4(1.0, 0.94, 0.72, 1.0);
uniform vec4 ring_glow_color : source_color = vec4(1.0, 0.58, 0.14, 1.0);

void fragment() {
	vec2 p_top = (UV - dais_center_top) / max(dais_radius_top, vec2(0.0001));
	float r_top = length(p_top);
	vec2 p_ring = (UV - ring_center) / max(ring_radius, vec2(0.0001));
	float r_ring = length(p_ring);

	// 1. Rotate stone top surface smoothly inside the top ellipse
	vec4 base_col = texture(TEXTURE, UV);
	if (r_top < 1.02) {
		float c = cos(dais_yaw);
		float s = sin(dais_yaw);
		vec2 p_rot = vec2(p_top.x * c - p_top.y * s, p_top.x * s + p_top.y * c);
		vec2 uv_rot = clamp(dais_center_top + p_rot * dais_radius_top, vec2(0.0), vec2(1.0));
		vec4 rot_col = texture(TEXTURE, uv_rot);

		// Keep subtle fixed harbor lighting gradient across the spinning slab
		float shade = mix(0.86, 1.14, clamp(p_top.y * 0.5 + 0.5, 0.0, 1.0));
		rot_col.rgb *= shade;

		// Carved concentric inner ring groove + warm bevel
		float inner_d = abs(r_top - 0.62);
		float inner_groove = smoothstep(0.022, 0.006, inner_d);
		float inner_bevel = smoothstep(0.032, 0.012, abs(r_top - 0.635));
		rot_col.rgb *= (1.0 - inner_groove * 0.42);
		rot_col.rgb += ring_core_color.rgb * inner_bevel * 0.14;

		// 8 carved radial masonry slab seams rotating with dais_yaw
		float angle = atan(p_top.y, p_top.x) - dais_yaw;
		float rad_band = smoothstep(0.20, 0.25, r_top) * (1.0 - smoothstep(0.92, 0.99, r_top));
		float seam_wave = abs(sin(angle * 4.0));
		float seam_groove = smoothstep(0.032, 0.008, seam_wave) * rad_band;
		float seam_bevel = smoothstep(0.048, 0.016, abs(sin(angle * 4.0 - 0.03))) * rad_band;
		rot_col.rgb *= (1.0 - seam_groove * 0.46);
		rot_col.rgb += ring_core_color.rgb * seam_bevel * 0.14;

		// 4 cardinal inlaid brass/gold index wedges
		float card_band = smoothstep(0.75, 0.79, r_top) * (1.0 - smoothstep(0.88, 0.92, r_top));
		float card_mark = pow(max(0.0, cos(angle * 4.0)), 28.0);
		rot_col.rgb += ring_core_color.rgb * card_band * card_mark * 0.34;

		float blend = smoothstep(0.98, 0.91, r_top);
		base_col = mix(base_col, rot_col, blend);
	}

	// 1b. Curved cylindrical side-wall stone block joints scrolling horizontally across the front rim
	if (p_ring.y > 0.02 && r_ring > 0.92 && UV.y < ring_center.y + ring_radius.y + 0.038) {
		float side_x = clamp((UV.x - ring_center.x) / max(ring_radius.x, 0.0001), -1.0, 1.0);
		float wall_angle = acos(side_x) - dais_yaw;
		float joint = smoothstep(0.08, 0.015, abs(sin(wall_angle * 6.0)));
		float edge_fade = sqrt(max(0.0, 1.0 - side_x * side_x));
		base_col.rgb *= (1.0 - joint * 0.45 * edge_fade);
	}

	// 2. Continuous 360° Front Amber Seam (fixes blacked-out front center)
	float d_ring = abs(r_ring - 1.0);
	float front_mask = smoothstep(-0.08, 0.08, p_ring.y);
	float ring_angle = atan(p_ring.y, p_ring.x);
	float shimmer = 0.88 + 0.12 * cos(ring_angle * 3.0 - dais_yaw * 1.5);

	float front_core = smoothstep(0.038, 0.007, d_ring) * front_mask;
	float front_bloom = exp(-d_ring * 12.0) * front_mask;
	vec3 add_light = vec3(0.0);
	add_light += ring_core_color.rgb * front_core * 1.05 * ring_intensity * shimmer;
	add_light += ring_glow_color.rgb * front_bloom * 0.42 * ring_intensity * shimmer;

	// 3. 360° Back Rim Halo around rear circumference
	float back_mask = smoothstep(0.08, -0.14, p_top.y);
	float d_back = abs(r_top - 1.015);
	float back_core = smoothstep(0.048, 0.009, d_back) * back_mask;
	float back_halo = exp(-d_back * 11.0) * back_mask;
	add_light += ring_core_color.rgb * back_core * 0.55 * back_rim_intensity * shimmer;
	add_light += ring_glow_color.rgb * back_halo * 0.30 * back_rim_intensity * shimmer;

	// 4. Front wet-stone reflection spill strictly below the front rim
	float ref_dx = (UV.x - ring_center.x) / (ring_radius.x * 0.95);
	float ref_dy = (UV.y - (ring_center.y + ring_radius.y * 1.05)) / 0.10;
	if (UV.y > ring_center.y + ring_radius.y * 0.96 && UV.y < ring_center.y + ring_radius.y + 0.13) {
		float falloff = exp(-(ref_dx * ref_dx * 2.1 + max(0.0, ref_dy) * max(0.0, ref_dy) * 3.2));
		add_light += ring_glow_color.rgb * falloff * 0.18 * ring_intensity * shimmer;
	}

	COLOR = vec4(clamp(base_col.rgb + add_light, 0.0, 1.0), base_col.a);
}
