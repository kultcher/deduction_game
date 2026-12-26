## The names Michael changed on Dec 26 don't come back: nothing a player can read still says the old one. Work on other branches was written with the
## old names, so this catches a stray as it merges. Ids and file names keep the old names in lower case, on purpose; comments may cite old playtests.
extends SceneTree

const C = preload("res://sim/content.gd")
const MapView = preload("res://ui/map_view.gd")
const MapMourning = preload("res://ui/map_mourning.gd")
const RENAMED := {"isolde": ["Isolde", "Isobel"], "dorian": ["Dorian", "Desmond"], "merrin": ["Merrin", "Merritt"],
	"fenwick": ["Fenwick", "Finnegan"], "hollis": ["Hollis", "Howell"]}
const OLD_TOWN := "Hollowmere"

var failures := 0

func _check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
		print("FAIL: ", what)

func _init() -> void:
	var ids := {}
	for c in C.CAST:
		ids[c.id] = c.name
	for id in RENAMED:
		_check(ids.get(id, "") == RENAMED[id][1], "%s is shown as %s" % [id, RENAMED[id][1]])
	for c in C.CAST:
		# The map finds a cottage and its door by id, so a new name can't lose them.
		_check(ResourceLoader.exists("res://assets/art/%s.png" % MapView.cottage_art(c)), "%s has a cottage" % c.name)
		_check(MapMourning.DOORS.has(c.id), "%s has a door" % c.name)
	var old := RegEx.create_from_string("\\b(%s|%s)" % ["|".join(PackedStringArray(RENAMED.values().map(func(n): return n[0]))), OLD_TOWN])
	var read := 0
	for path in _files("res://"):
		read += 1
		var n := 0
		for line in FileAccess.get_file_as_string(path).split("\n"):
			n += 1
			if path.ends_with(".gd") and line.strip_edges().begins_with("#"):
				continue
			var found := old.search(line)
			_check(found == null, "%s:%d still says %s: %s" % [path, n, "" if found == null else found.get_string(), line.strip_edges().left(120)])
	_check(read > 200, "the files were read (%d)" % read)
	print("OLD NAMES: %s" % ("all passed" if failures == 0 else "%d FAILED" % failures))
	quit(1 if failures else 0)

func _files(dir: String) -> Array:
	var out: Array = []
	for top in (["sim", "game", "ui", "workshop"] if dir == "res://" else []):
		out.append_array(_files(dir + top + "/"))
	if dir == "res://":
		return out
	for d in DirAccess.get_directories_at(dir):
		out.append_array(_files(dir + d + "/"))
	for f in DirAccess.get_files_at(dir):
		if f.get_extension() in ["gd", "txt"]:
			out.append(dir + f)
	return out
