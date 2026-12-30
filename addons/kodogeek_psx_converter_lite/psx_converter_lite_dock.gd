@tool
extends VBoxContainer

## Editor dock UI for KODOGEEK PSX Scene & Material Converter Lite (MIT).

const Core = preload("res://addons/kodogeek_psx_converter_lite/psx_converter_lite_core.gd")

var _affine_spin: SpinBox
var _snap_check: CheckBox
var _snap_x_spin: SpinBox
var _snap_y_spin: SpinBox
var _log_box: RichTextLabel


func _ready() -> void:
	name = "PSX Converter Lite"
	custom_minimum_size = Vector2(260, 320)
	add_theme_constant_override("separation", 8)
	_build_ui()


func _build_ui() -> void:
	var header := Label.new()
	header.text = "PSX Scene & Material Converter Lite"
	header.add_theme_font_size_override("font_size", 14)
	add_child(header)

	var sub := Label.new()
	sub.text = "MIT Edition - Godot 4.4+ (GL Compatibility & Forward+)"
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(sub)

	add_child(HSeparator.new())

	# 1. Single-Mesh / Single-Material Convert
	var sec1 := Label.new()
	sec1.text = "1. Single-Mesh / Single-Material Convert"
	add_child(sec1)

	_snap_check = CheckBox.new()
	_snap_check.text = "Enable PSX Vertex Snap"
	_snap_check.button_pressed = true
	add_child(_snap_check)

	var res_row := HBoxContainer.new()
	var res_lbl := Label.new()
	res_lbl.text = "Snap Grid:"
	res_row.add_child(res_lbl)

	_snap_x_spin = SpinBox.new()
	_snap_x_spin.min_value = 64
	_snap_x_spin.max_value = 1280
	_snap_x_spin.step = 16
	_snap_x_spin.value = 320
	res_row.add_child(_snap_x_spin)

	_snap_y_spin = SpinBox.new()
	_snap_y_spin.min_value = 48
	_snap_y_spin.max_value = 720
	_snap_y_spin.step = 16
	_snap_y_spin.value = 240
	res_row.add_child(_snap_y_spin)
	add_child(res_row)

	var aff_row := HBoxContainer.new()
	var aff_lbl := Label.new()
	aff_lbl.text = "Affine / Anti-Warp:"
	aff_row.add_child(aff_lbl)

	_affine_spin = SpinBox.new()
	_affine_spin.min_value = 0.0
	_affine_spin.max_value = 1.0
	_affine_spin.step = 0.05
	_affine_spin.value = 0.35
	aff_row.add_child(_affine_spin)
	add_child(aff_row)

	var btn_convert := Button.new()
	btn_convert.text = "Convert Selected MeshInstance3D"
	btn_convert.pressed.connect(_on_convert_selected_pressed)
	add_child(btn_convert)

	add_child(HSeparator.new())

	# 2. Read-only Mipmap & Texture Audit
	var sec2 := Label.new()
	sec2.text = "2. Mipmap & Texture Audit (Read-Only)"
	add_child(sec2)

	var btn_audit := Button.new()
	btn_audit.text = "Audit Open Scene Textures"
	btn_audit.pressed.connect(_on_audit_scene_pressed)
	add_child(btn_audit)

	add_child(HSeparator.new())

	# 3. 1-Click SubViewport 320x240 Rig
	var sec3 := Label.new()
	sec3.text = "3. 1-Click SubViewport 320x240 Rig"
	add_child(sec3)

	var btn_rig := Button.new()
	btn_rig.text = "Create 320x240 NEAREST Rig"
	btn_rig.pressed.connect(_on_create_rig_pressed)
	add_child(btn_rig)

	add_child(HSeparator.new())

	_log_box = RichTextLabel.new()
	_log_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log_box.custom_minimum_size = Vector2(0, 120)
	_log_box.scroll_following = true
	_log_box.text = "Ready. Select a MeshInstance3D or run Texture Audit."
	add_child(_log_box)


func _append_log(msg: String) -> void:
	if _log_box == null:
		return
	_log_box.append_text("\n" + msg)


func _on_convert_selected_pressed() -> void:
	if not Engine.is_editor_hint():
		return
	var sel := EditorInterface.get_selection()
	var nodes := sel.get_selected_nodes()
	if nodes.is_empty():
		_append_log("[WARN] Select a MeshInstance3D first.")
		return

	var target: MeshInstance3D = null
	for n in nodes:
		if n is MeshInstance3D:
			target = n as MeshInstance3D
			break

	if target == null:
		_append_log("[WARN] Selected node is not a MeshInstance3D.")
		return

	var snap_res := Vector2(_snap_x_spin.value, _snap_y_spin.value)
	var res := Core.convert_single_mesh_instance(
		target,
		snap_res,
		_affine_spin.value,
		_snap_check.button_pressed
	)
	_append_log("[OK] %s: converted %d surface(s), skipped %d." % [
		res["node_name"],
		res["converted_surfaces"],
		res["skipped_surfaces"],
	])


func _on_audit_scene_pressed() -> void:
	if not Engine.is_editor_hint():
		return
	var root := EditorInterface.get_edited_scene_root()
	if root == null:
		_append_log("[WARN] Open a 3D scene first.")
		return
	var findings := Core.audit_scene_textures(root)
	if findings.is_empty():
		_append_log("[OK] 0 blurry or mipmapped textures detected.")
		return
	_append_log("[AUDIT] Found %d issue(s):" % findings.size())
	for item in findings:
		_append_log(" - %s (%s): %s" % [item["node_path"], item["resource_path"], item["issue"]])


func _on_create_rig_pressed() -> void:
	if not Engine.is_editor_hint():
		return
	var root := EditorInterface.get_edited_scene_root()
	if root == null:
		_append_log("[WARN] Open a scene first.")
		return
	var res := Core.create_subviewport_rig(root, Vector2i(320, 240))
	if res.get("ok", false):
		if res.get("reused", false):
			_append_log("[INFO] PSXSubViewportRig already exists in this scene.")
		else:
			_append_log("[OK] Created 320x240 NEAREST SubViewport rig.")
	else:
		_append_log("[ERR] %s" % res.get("reason", "Unknown error"))
