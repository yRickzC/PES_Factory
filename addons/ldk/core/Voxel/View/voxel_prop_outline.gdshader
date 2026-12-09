shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, shadows_disabled;

uniform sampler2D mask_texture : filter_nearest, repeat_disable;
uniform vec4 pixel_bounds;
uniform float opacity = 1.0;

void vertex() {
	// Offset only in view depth so the silhouette stays aligned with the sprite.
	vec4 view_position = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	view_position.z += 0.003;
	POSITION = PROJECTION_MATRIX * view_position;
}

float mask_at(ivec2 pixel) {
	vec2 center = vec2(pixel) + vec2(0.5);
	if (any(lessThan(center, pixel_bounds.xy)) || any(greaterThanEqual(center, pixel_bounds.zw))) {
		return 0.0;
	}
	return texelFetch(mask_texture, pixel, 0).a;
}

void fragment() {
	ivec2 size = textureSize(mask_texture, 0);
	ivec2 pixel = clamp(ivec2(floor(UV * vec2(size))), ivec2(0), size - ivec2(1));
	if (mask_at(pixel) < 0.5) {
		discard;
	}
	float neighbor = min(
		min(mask_at(pixel + ivec2(1, 0)), mask_at(pixel - ivec2(1, 0))),
		min(mask_at(pixel + ivec2(0, 1)), mask_at(pixel - ivec2(0, 1)))
	);
	if (neighbor >= 0.5) {
		discard;
	}
	ALBEDO = vec3(1.0);
	ALPHA = opacity * COLOR.a;
}
