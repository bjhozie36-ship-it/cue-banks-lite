@tool
class_name CueBanksCore
extends RefCounted

const MAX_FAMILIES := 3
const EXTENSIONS := ["wav", "ogg", "mp3"]
const UPGRADE_TEXT := "Cue Banks for Godot 4 (full version) exports every family, with weights and auditioning: https://bhoz4.itch.io/cue-banks?utm_source=godot-asset-library&utm_medium=plugin"

const MODE_RANDOM_NO_REPEATS := 0
const MODE_RANDOM := 1
const MODE_SEQUENTIAL := 2


static func split_name(file_name: String) -> Dictionary:
	var base := file_name.get_basename()
	var rx := RegEx.new()
	rx.compile("^(.*?)[\\s_\\-]*(\\d+)$")
	var m := rx.search(base)
	if m == null or m.get_string(1) == "":
		return {"family": base, "number": -1}
	return {"family": m.get_string(1), "number": m.get_string(2).to_int()}


static func scan_folder(folder: String) -> Array[Dictionary]:
	var groups := {}
	var result: Array[Dictionary] = []
	var dir := DirAccess.open(folder)
	if dir == null:
		return result
	for f in dir.get_files():
		if f.get_extension().to_lower() not in EXTENSIONS:
			continue
		var parts := split_name(f)
		var key: String = parts["family"]
		if not groups.has(key):
			groups[key] = {"name": key, "files": [], "numbers": []}
		groups[key]["files"].append(folder.path_join(f))
		if int(parts["number"]) >= 0:
			groups[key]["numbers"].append(int(parts["number"]))
	var keys := groups.keys()
	keys.sort()
	for k in keys:
		var g: Dictionary = groups[k]
		g["files"].sort()
		g["takes"] = g["files"].size()
		g["gaps"] = find_gaps(g["numbers"])
		g["skipped"] = g["takes"] < 2
		result.append(g)
	return result


static func find_gaps(numbers: Array) -> Array:
	var gaps: Array = []
	if numbers.is_empty():
		return gaps
	var sorted_numbers := numbers.duplicate()
	sorted_numbers.sort()
	var present := {}
	for n in sorted_numbers:
		present[n] = true
	var first: int = sorted_numbers[0]
	var last: int = sorted_numbers[sorted_numbers.size() - 1]
	for n in range(mini(first, 1), last + 1):
		if not present.has(n):
			gaps.append(n)
	return gaps


static func exportable(families: Array) -> Array:
	var out: Array = []
	for fam in families:
		if not fam["skipped"]:
			out.append(fam)
	return out


static func export_families(families: Array, out_folder: String, settings: Dictionary) -> Array[String]:
	var written: Array[String] = []
	for fam in exportable(families):
		if written.size() >= MAX_FAMILIES:
			break
		var s: Dictionary = settings.get(fam["name"], {})
		var r := AudioStreamRandomizer.new()
		r.playback_mode = int(s.get("mode", MODE_RANDOM_NO_REPEATS))
		r.random_pitch = float(s.get("pitch", 1.0))
		r.random_volume_offset_db = float(s.get("volume_db", 0.0))
		var idx := 0
		for path in fam["files"]:
			var stream := load(path) as AudioStream
			if stream == null:
				continue
			r.add_stream(idx, stream)
			idx += 1
		if idx == 0:
			continue
		var target := out_folder.path_join(String(fam["name"]).validate_filename() + ".tres")
		if ResourceSaver.save(r, target) == OK:
			written.append(target)
	return written
