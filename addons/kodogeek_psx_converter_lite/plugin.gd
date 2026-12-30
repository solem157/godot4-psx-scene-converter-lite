@tool
extends EditorPlugin

const DockScript = preload("res://addons/kodogeek_psx_converter_lite/psx_converter_lite_dock.gd")

var _dock: Control


func _enter_tree() -> void:
	_dock = DockScript.new()
	add_control_to_dock(DOCK_SLOT_RIGHT_UL, _dock)


func _exit_tree() -> void:
	if _dock != null:
		remove_control_from_docks(_dock)
		_dock.queue_free()
		_dock = null
