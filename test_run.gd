extends SceneTree

const Core := preload("res://addons/cue_banks_lite/cue_banks_core.gd")


func _init() -> void:
	var fails := 0
	var fams := Core.scan_folder("res://sample")
	if fams.size() != 2:
		fails += 1
		print("FAIL families ", fams.size())
	var s := Core.split_name("step 3.wav")
	if s["family"] != "step" or s["number"] != 3:
		fails += 1
		print("FAIL split ", s)
	var out := "res://test_out"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var written := Core.export_families(fams, out, {})
	if written.size() != 2:
		fails += 1
		print("FAIL written ", written.size())
	for p in written:
		var r := load(p) as AudioStreamRandomizer
		if r == null or r.streams_count != 3:
			fails += 1
			print("FAIL load ", p)
	print("RESULT ", "PASS" if fails == 0 else "FAIL")
	quit(fails)
