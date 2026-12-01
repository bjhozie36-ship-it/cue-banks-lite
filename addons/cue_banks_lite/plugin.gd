@tool
extends EditorPlugin

const DockScript := preload("res://addons/cue_banks_lite/dock.gd")

var dock: Control


func _enter_tree() -> void:
	dock = DockScript.new()
	dock.name = "Cue Banks"
	add_control_to_dock(DOCK_SLOT_RIGHT_BL, dock)


func _exit_tree() -> void:
	if dock:
		remove_control_from_docks(dock)
		dock.queue_free()
		dock = null
