shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

// KODOGEEK PSX Scene & Material Converter Lite (MIT)
// Compatible with Godot 4.4+ (GL Compatibility & Forward+)

uniform vec4 albedo_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform sampler2D albedo_texture : source_color, filter_nearest, repeat_enable;
uniform bool has_albedo_texture = false;
uniform vec2 uv_scale = vec2(1.0, 1.0);
uniform vec2 uv_offset = vec2(0.0, 0.0);

uniform bool enable_vertex_snap = true;
uniform vec2 vertex_snap_resolution = vec2(320.0, 240.0);
uniform float affine_amount : hint_range(0.0, 1.0, 0.05) = 0.35;
uniform float alpha_scissor_threshold : hint_range(0.0, 1.0, 0.01) = 0.0;

varying vec2 v_uv_persp;
varying vec2 v_uv_affine;
varying float v_clip_w;

void vertex() {
	vec2 transformed_uv = UV * uv_scale + uv_offset;
	vec4 clip_pos = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);

	if (enable_vertex_snap && clip_pos.w > 0.0001) {
		vec2 snap_grid = max(vertex_snap_resolution, vec2(32.0, 24.0)) * 0.5;
		vec2 ndc = clip_pos.xy / clip_pos.w;
		ndc = floor(ndc * snap_grid + 0.5) / snap_grid;
		clip_pos.xy = ndc * clip_pos.w;
	}

	POSITION = clip_pos;
	v_clip_w = max(clip_pos.w, 0.0001);
	v_uv_persp = transformed_uv;
	v_uv_affine = transformed_uv * v_clip_w;
}

void fragment() {
	vec2 affine_uv = v_uv_affine / v_clip_w;
	vec2 final_uv = mix(v_uv_persp, affine_uv, clamp(affine_amount, 0.0, 1.0));

	vec4 tex_sample = vec4(1.0);
	if (has_albedo_texture) {
		tex_sample = textureLod(albedo_texture, final_uv, 0.0);
	}

	vec4 out_col = tex_sample * albedo_color;
	if (alpha_scissor_threshold > 0.0 && out_col.a < alpha_scissor_threshold) {
		discard;
	}

	ALBEDO = out_col.rgb;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
}
