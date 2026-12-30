@tool
class_name PSXConverterLiteCore
extends RefCounted

## Core utilities for KODOGEEK PSX Scene & Material Converter Lite (MIT).
## Handles single-material conversion, read-only mipmap/filter auditing,
## and 1-click 320x240 SubViewport rig creation for Godot 4.4+.

const SHADER_PATH := "res://addons/kodogeek_psx_converter_lite/shaders/psx_lit_lite.gdshader"


static func load_psx_shader() -> Shader:
	if ResourceLoader.exists(SHADER_PATH):
		return load(SHADER_PATH) as Shader
	return null


static func convert_standard_material(
	src_mat: StandardMaterial3D,
	snap_res: Vector2 = Vector2(320.0, 240.0),
	affine_amount: float = 0.35,
	enable_snap: bool = true
) -> ShaderMaterial:
	if src_mat == null:
		return null
	var shader := load_psx_shader()
	if shader == null:
		push_error("PSXConverterLiteCore: Could not load psx_lit_lite.gdshader")
		return null

	var out_mat := ShaderMaterial.new()
	out_mat.shader = shader
	out_mat.resource_name = src_mat.resource_name if not src_mat.resource_name.is_empty() else "PSX_Lite_Material"

	out_mat.set_shader_parameter("albedo_color", src_mat.albedo_color)
	out_mat.set_shader_parameter("uv_scale", Vector2(src_mat.uv1_scale.x, src_mat.uv1_scale.y))
	out_mat.set_shader_parameter("uv_offset", Vector2(src_mat.uv1_offset.x, src_mat.uv1_offset.y))
	out_mat.set_shader_parameter("enable_vertex_snap", enable_snap)
	out_mat.set_shader_parameter("vertex_snap_resolution", snap_res)
	out_mat.set_shader_parameter("affine_amount", clampf(affine_amount, 0.0, 1.0))

	if src_mat.albedo_texture != null:
		out_mat.set_shader_parameter("albedo_texture", src_mat.albedo_texture)
		out_mat.set_shader_parameter("has_albedo_texture", true)
	else:
		out_mat.set_shader_parameter("has_albedo_texture", false)

	if src_mat.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
		out_mat.set_shader_parameter("alpha_scissor_threshold", src_mat.alpha_scissor_threshold)
	else:
		out_mat.set_shader_parameter("alpha_scissor_threshold", 0.0)

	return out_mat


static func convert_single_mesh_instance(
	mesh_inst: MeshInstance3D,
	snap_res: Vector2 = Vector2(320.0, 240.0),
	affine_amount: float = 0.35,
	enable_snap: bool = true
) -> Dictionary:
	var result := {
		"converted_surfaces": 0,
		"skipped_surfaces": 0,
		"node_name": mesh_inst.name if mesh_inst else "",
	}
	if mesh_inst == null or mesh_inst.mesh == null:
		return result

	if mesh_inst.material_override is StandardMaterial3D:
		var conv := convert_standard_material(
			mesh_inst.material_override as StandardMaterial3D,
			snap_res,
			affine_amount,
			enable_snap
		)
		if conv != null:
			mesh_inst.material_override = conv
			result["converted_surfaces"] += 1
		return result

	var surface_count := mesh_inst.mesh.get_surface_count()
	for i in range(surface_count):
		var mat := mesh_inst.get_active_material(i)
		if mat is StandardMaterial3D:
			var conv := convert_standard_material(
				mat as StandardMaterial3D,
				snap_res,
				affine_amount,
				enable_snap
			)
			if conv != null:
				mesh_inst.set_surface_override_material(i, conv)
				result["converted_surfaces"] += 1
			else:
				result["skipped_surfaces"] += 1
		else:
			result["skipped_surfaces"] += 1

	return result


static func audit_scene_textures(scene_root: Node) -> Array[Dictionary]:
	## Read-only scan of the open scene. Reports StandardMaterial3D surfaces with
	## linear filtering or textures whose .import file has mipmaps enabled.
	var findings: Array[Dictionary] = []
	if scene_root == null:
		return findings

	var queue: Array[Node] = [scene_root]
	var checked_textures: Dictionary = {}

	while not queue.is_empty():
		var node: Node = queue.pop_front()
		if node is MeshInstance3D:
			var mi := node as MeshInstance3D
			var mats := _collect_mesh_materials(mi)
			for entry in mats:
				var mat: Material = entry["material"]
				var surf_idx: int = entry["surface"]
				if mat is StandardMaterial3D:
					var sm := mat as StandardMaterial3D
					var is_linear := (
						sm.texture_filter == BaseMaterial3D.TEXTURE_FILTER_LINEAR
						or sm.texture_filter == BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
						or sm.texture_filter == BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
					)
					var uses_mipmaps := (
						sm.texture_filter == BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
						or sm.texture_filter == BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
						or sm.texture_filter == BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC
						or sm.texture_filter == BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
					)
					if is_linear or uses_mipmaps:
						findings.append({
							"kind": "material_filter",
							"node_path": str(scene_root.get_path_to(mi)),
							"surface": surf_idx,
							"resource_path": sm.resource_path,
							"issue": "StandardMaterial3D uses linear or mipmapped filter",
						})
					if sm.albedo_texture != null:
						_audit_texture_resource(sm.albedo_texture, str(scene_root.get_path_to(mi)), checked_textures, findings)
				elif mat is ShaderMaterial:
					var sh := mat as ShaderMaterial
					var tex = sh.get_shader_parameter("albedo_texture")
					if tex is Texture2D:
						_audit_texture_resource(tex as Texture2D, str(scene_root.get_path_to(mi)), checked_textures, findings)

		for child in node.get_children():
			queue.append(child)

	return findings


static func _collect_mesh_materials(mi: MeshInstance3D) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if mi.material_override != null:
		out.append({"surface": -1, "material": mi.material_override})
		return out
	if mi.mesh == null:
		return out
	for i in range(mi.mesh.get_surface_count()):
		var mat := mi.get_active_material(i)
		if mat != null:
			out.append({"surface": i, "material": mat})
	return out


static func _audit_texture_resource(
	tex: Texture2D,
	node_path: String,
	checked_textures: Dictionary,
	findings: Array[Dictionary]
) -> void:
	var res_path := tex.resource_path
	if res_path.is_empty():
		var img := tex.get_image()
		if img != null and img.has_mipmaps():
			findings.append({
				"kind": "embedded_mipmap",
				"node_path": node_path,
				"surface": -1,
				"resource_path": "<embedded>",
				"issue": "Embedded Texture2D image has mipmaps generated",
			})
		return

	if checked_textures.has(res_path):
		return
	checked_textures[res_path] = true

	var import_path := res_path + ".import"
	if FileAccess.file_exists(import_path):
		var cfg := ConfigFile.new()
		if cfg.load(import_path) == OK:
			var gen_mipmaps: bool = bool(cfg.get_value("params", "mipmaps/generate", false))
			if gen_mipmaps:
				findings.append({
					"kind": "import_mipmap",
					"node_path": node_path,
					"surface": -1,
					"resource_path": res_path,
					"issue": ".import has mipmaps/generate=true",
				})
	else:
		var img := tex.get_image()
		if img != null and img.has_mipmaps():
			findings.append({
				"kind": "texture_mipmap",
				"node_path": node_path,
				"surface": -1,
				"resource_path": res_path,
				"issue": "Texture2D has mipmaps enabled",
			})


static func create_subviewport_rig(
	scene_root: Node,
	resolution: Vector2i = Vector2i(320, 240)
) -> Dictionary:
	## Creates a ready-to-use 320x240 NEAREST SubViewportContainer + SubViewport + Camera3D rig.
	if scene_root == null:
		return {"ok": false, "reason": "No open scene root."}

	var existing := scene_root.get_node_or_null("PSXSubViewportRig")
	if existing != null:
		return {"ok": true, "reused": true, "rig_node": existing}

	var container := SubViewportContainer.new()
	container.name = "PSXSubViewportRig"
	container.set_anchors_preset(Control.PRESET_FULL_RECT)
	container.stretch = true
	container.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var viewport := SubViewport.new()
	viewport.name = "PSXViewport"
	viewport.size = resolution
	viewport.handle_input_locally = false
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.msaa_3d = Viewport.MSAA_DISABLED
	viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	viewport.use_taa = false

	var cam := Camera3D.new()
	cam.name = "PSXCamera3D"
	cam.fov = 65.0
	cam.near = 0.05
	cam.far = 120.0
	cam.current = true
	cam.position = Vector3(0.0, 1.55, 3.6)

	scene_root.add_child(container)
	container.add_child(viewport)
	viewport.add_child(cam)

	var owner_node := scene_root.owner if scene_root.owner != null else scene_root
	container.owner = owner_node
	viewport.owner = owner_node
	cam.owner = owner_node

	return {
		"ok": true,
		"reused": false,
		"rig_node": container,
		"viewport": viewport,
		"camera": cam,
	}
