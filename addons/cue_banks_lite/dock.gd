@tool
extends VBoxContainer

const Core := preload("res://addons/cue_banks_lite/cue_banks_core.gd")

var source_edit: LineEdit
var output_edit: LineEdit
var list_box: VBoxContainer
var status_label: Label
var families: Array[Dictionary] = []
var rows := {}
var dialog: EditorFileDialog
var dialog_target: LineEdit


func _ready() -> void:
	custom_minimum_size = Vector2(260, 300)
	source_edit = _path_row("Source folder", "res://")
	output_edit = _path_row("Output folder", "res://")
	var scan := Button.new()
	scan.text = "Scan"
	scan.pressed.connect(_scan)
	add_child(scan)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	list_box = VBoxContainer.new()
	list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list_box)
	var export_btn := Button.new()
	export_btn.text = "Write randomizers"
	export_btn.pressed.connect(_export)
	add_child(export_btn)
	status_label = Label.new()
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(status_label)
	dialog = EditorFileDialog.new()
	dialog.file_mode = EditorFileDialog.FILE_MODE_OPEN_DIR
	dialog.access = EditorFileDialog.ACCESS_RESOURCES
	dialog.dir_selected.connect(_on_dir_selected)
	add_child(dialog)


func _path_row(label_text: String, default_path: String) -> LineEdit:
	var label := Label.new()
	label.text = label_text
	add_child(label)
	var row := HBoxContainer.new()
	var edit := LineEdit.new()
	edit.text = default_path
	edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(edit)
	var browse := Button.new()
	browse.text = "..."
	browse.pressed.connect(_browse.bind(edit))
	row.add_child(browse)
	add_child(row)
	return edit


func _browse(edit: LineEdit) -> void:
	dialog_target = edit
	dialog.current_dir = edit.text
	dialog.popup_centered_ratio(0.5)


func _on_dir_selected(dir: String) -> void:
	if dialog_target:
		dialog_target.text = dir


func _scan() -> void:
	for c in list_box.get_children():
		c.queue_free()
	rows.clear()
	var folder := source_edit.text.strip_edges()
	if not folder.begins_with("res://"):
		status_label.text = "Source folder must be inside res://"
		return
	families = Core.scan_folder(folder)
	if families.is_empty():
		status_label.text = "No .wav, .ogg or .mp3 files found."
		return
	var live := 0
	var over := false
	for fam in families:
		var active := false
		if not fam["skipped"]:
			if live < Core.MAX_FAMILIES:
				active = true
				live += 1
			else:
				over = true
		_add_family_row(fam, active)
	status_label.text = "%d families found." % families.size()
	if over:
		var note := Label.new()
		note.text = Core.UPGRADE_TEXT
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		list_box.add_child(note)


func _add_family_row(fam: Dictionary, active: bool) -> void:
	var box := VBoxContainer.new()
	var title := Label.new()
	var takes: int = fam["takes"]
	var info := "%s: %d take%s" % [fam["name"], takes, "" if takes == 1 else "s"]
	if fam["skipped"]:
		info += " (single file, skipped)"
	elif not fam["gaps"].is_empty():
		var parts: Array[String] = []
		for n in fam["gaps"]:
			parts.append(str(n))
		info += " | missing numbers: " + ", ".join(parts)
	title.text = info
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(title)
	if not active:
		box.modulate = Color(1, 1, 1, 0.45)
		list_box.add_child(box)
		list_box.add_child(HSeparator.new())
		return
	var mode := OptionButton.new()
	mode.add_item("Random, no repeats", Core.MODE_RANDOM_NO_REPEATS)
	mode.add_item("Random", Core.MODE_RANDOM)
	mode.add_item("Sequential", Core.MODE_SEQUENTIAL)
	box.add_child(mode)
	var pitch := _spin("Random pitch", 1.0, 1.0, 4.0, 0.01, box)
	var vol := _spin("Random volume offset (dB)", 0.0, 0.0, 24.0, 0.1, box)
	rows[fam["name"]] = {"mode": mode, "pitch": pitch, "volume": vol}
	list_box.add_child(box)
	list_box.add_child(HSeparator.new())


func _spin(label_text: String, value: float, min_v: float, max_v: float, step: float, parent: Control) -> SpinBox:
	var row := HBoxContainer.new()
	var l := Label.new()
	l.text = label_text
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var s := SpinBox.new()
	s.min_value = min_v
	s.max_value = max_v
	s.step = step
	s.value = value
	row.add_child(s)
	parent.add_child(row)
	return s


func _export() -> void:
	if families.is_empty():
		status_label.text = "Scan a folder first."
		return
	var out := output_edit.text.strip_edges()
	if not out.begins_with("res://"):
		status_label.text = "Output folder must be inside res://"
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var settings := {}
	var allowed: Array = []
	for fam in families:
		var key: String = fam["name"]
		if not rows.has(key):
			continue
		var r: Dictionary = rows[key]
		settings[key] = {
			"mode": (r["mode"] as OptionButton).get_selected_id(),
			"pitch": (r["pitch"] as SpinBox).value,
			"volume_db": (r["volume"] as SpinBox).value,
		}
		allowed.append(fam)
	var written := Core.export_families(allowed, out, settings)
	EditorInterface.get_resource_filesystem().scan()
	status_label.text = "Wrote %d file%s to %s" % [written.size(), "" if written.size() == 1 else "s", out]
