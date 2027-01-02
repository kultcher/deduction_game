## Every script, scene and picture the game's scripts load by a path written out in full is there (Michael, Jan 2: the clean-up). A broken load() only
## shows when its line runs, which may be one rare night in a hundred games.
##   godot --headless --path . --script res://tools/test_load_paths.gd
extends SceneTree

const DIRS := ["sim", "workshop", "game", "ui"]

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL: " + label)


func _init() -> void:
	var loads := RegEx.create_from_string("\\b(?:pre)?load\\(\\s*[\"'](res://[^\"']+)[\"']\\s*\\)")
	var extending := RegEx.create_from_string("^extends\\s+[\"'](res://[^\"']+)[\"']")
	var where: Dictionary = {}   # path -> the first place that loads it
	var scripts: int = 0
	for dir in DIRS:
		for file in _scripts("res://" + dir):
			scripts += 1
			var n: int = 0
			for line in FileAccess.get_file_as_string(file).split("\n"):
				n += 1
				if line.strip_edges().begins_with("#"):
					continue
				for m in loads.search_all(line) + extending.search_all(line):
					where.get_or_add(m.get_string(1), "%s:%d" % [file, n])
	for path in where:
		check(ResourceLoader.exists(path), "%s loads %s, which isn't there" % [where[path], path])
	# Or the search itself has stopped finding them.
	check(scripts > 200 and where.size() > 300, "the scripts and their loads were found (%d scripts, %d paths)" % [scripts, where.size()])
	check(not ResourceLoader.exists("res://sim/no_such_script.gd"), "a path that isn't there is noticed")
	print("Load paths: %d scripts, %d paths, %d checks, %d failures" % [scripts, where.size(), checks, fails])
	quit(1 if fails else 0)


func _scripts(dir: String) -> Array:
	var out: Array = []
	for file in DirAccess.get_files_at(dir):
		if file.ends_with(".gd"):
			out.append(dir + "/" + file)
	for sub in DirAccess.get_directories_at(dir):
		out.append_array(_scripts(dir + "/" + sub))
	return out
