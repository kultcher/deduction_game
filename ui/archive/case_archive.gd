## The case archive's files (Michael, Dec 23): one for each finished case, in the current profile's
## folder. Line one is the case's facts, which the archive lists and counts; line two is its grim
## reveal, much longer, read only when it's opened. Every total is worked out from the files, so a new
## figure covers old cases too, and a damaged file costs only its own case. Nothing in the game reads
## these. Headless runs write nothing unless a test passes its own folder, as with the notes.
extends RefCounted

const PlayerProfile = preload("res://ui/player_profile.gd")
const Snapshot = preload("res://ui/archive/case_snapshot.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const ENDING := ".case"
## What a case must hold to be listed; without them its file is damaged (Codex on #1343).
const NEEDED := {"id": TYPE_STRING, "played_at": TYPE_INT, "case_key": TYPE_STRING, "seed": TYPE_INT, "won": TYPE_BOOL,
	"day": TYPE_INT, "script": TYPE_DICTIONARY, "people": TYPE_ARRAY}

static func default_dir() -> String:
	return PlayerProfile.folder("archive")

static func _active(dir: String) -> bool:
	return DisplayServer.get_name() != "headless" or dir != default_dir()

static func _path(id: String, dir: String) -> String:
	return "%s/%s%s" % [dir, id, ENDING]


## An id for a case that has just ended: its time, so files sort by date, and its key, plus a little
## chance so the same case finished twice in a second still gets two.
static func new_id(case_key: String, when: int) -> String:
	return "%s-%s-%04x" % [Time.get_datetime_string_from_unix_time(when).replace(":", "").replace("-", ""), case_key, randi() & 0xffff]


## Saves a snapshot (CaseSnapshot.build) as entry `id`, over any earlier version of the same entry.
## Written beside it first and then moved into place, so a crash can't leave half an entry.
static func save(id: String, when: int, snapshot: Dictionary, dir: String = default_dir()) -> bool:
	if not _active(dir) or id == "":
		return false
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var head: Dictionary = {"id": id, "played_at": when}
	head.merge(snapshot.facts)
	var before = _line(id, 0, dir)
	if before != null and before.has("favorite"):
		head["favorite"] = before.favorite   # the player's star, which the snapshot doesn't know
	return _write(id, JSON.stringify(head, "", false, true), JSON.stringify(snapshot.reveal, "", false, true), dir)


## Stars a case, or takes the star off (Michael, Dec 23). Its reveal is copied over as it stands.
static func set_favorite(id: String, on: bool, dir: String = default_dir()) -> bool:
	var head = _line(id, 0, dir) if _active(dir) else null
	if head == null:
		return false
	head["favorite"] = on
	var f := FileAccess.open(_path(id, dir), FileAccess.READ)
	f.get_line()
	var reveal_line: String = f.get_line()
	f.close()   # Windows can't move the new file over one that's still open (review of #1350)
	return _write(id, JSON.stringify(head, "", false, true), reveal_line, dir)


static func _write(id: String, head: String, reveal_line: String, dir: String) -> bool:
	var path: String = ProjectSettings.globalize_path(_path(id, dir))
	var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if f == null:
		return false
	f.store_line(head)
	f.store_line(reveal_line)
	f.close()
	# Measured once it's closed: a full disk can fail only as the last of it is written out, and a
	# cut-off file mustn't replace a good one (review of #1350).
	var written := FileAccess.open(path + ".tmp", FileAccess.READ)
	var whole: int = head.to_utf8_buffer().size() + reveal_line.to_utf8_buffer().size() + 2
	var ok: bool = written != null and written.get_length() == whole
	written = null
	if not ok:
		DirAccess.remove_absolute(path + ".tmp")
		return false
	return DirAccess.rename_absolute(path + ".tmp", path) == OK


## Puts back a case whose last save stopped between taking the old file away and moving the new one in,
## as Windows can: all that's left of it is the whole new file (review of #1350). A cut-off one stays put.
static func _restore(name: String, dir: String) -> bool:
	var path: String = dir + "/" + name.trim_suffix(".tmp")
	if FileAccess.file_exists(path):
		return false   # an abandoned copy beside the case itself; the next save writes over it
	var lines: PackedStringArray = FileAccess.get_file_as_string(dir + "/" + name).split("\n")
	var parser := JSON.new()
	if lines.size() != 3 or lines[2] != "" or not [lines[0], lines[1]].all(func(l): return parser.parse(l) == OK and parser.data is Dictionary):
		return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(dir + "/" + name), ProjectSettings.globalize_path(path)) == OK


## Every case's facts, newest first, and how many files couldn't be read:
## {"cases": [facts...], "damaged": int, "newer": int}. A newer build's entries are left alone.
static func list(dir: String = default_dir()) -> Dictionary:
	var out := {"cases": [], "damaged": 0, "newer": 0}
	if not _active(dir) or not DirAccess.dir_exists_absolute(dir):
		return out
	for name in DirAccess.get_files_at(dir):
		if name.ends_with(ENDING + ".tmp") and _restore(name, dir):
			name = name.trim_suffix(".tmp")
		if not name.ends_with(ENDING):
			continue
		var head = _line(name.trim_suffix(ENDING), 0, dir)
		if head != null and head.get("schema") is int and head.schema > Snapshot.SCHEMA:
			out.newer += 1
		elif head == null or not NEEDED.keys().all(func(k): return typeof(head.get(k)) == NEEDED[k]):
			out.damaged += 1
		else:
			out.cases.append(head)
	out.cases.sort_custom(func(a, b): return [a.played_at, a.id] > [b.played_at, b.id])
	return out


## A case's grim reveal, for RevealOverlay.open_saved, or {} if it can't be read.
static func reveal(id: String, dir: String = default_dir()) -> Dictionary:
	if not _active(dir):
		return {}
	var r = _line(id, 1, dir)
	if r == null or int(r.get("schema", 0)) > Snapshot.SCHEMA or not r.has_all(["plan", "cast", "report", "pages"]):
		return {}
	return r


static func _line(id: String, number: int, dir: String):
	var f := FileAccess.open(_path(id, dir), FileAccess.READ)
	if f == null:
		return null
	for i in number:
		f.get_line()
	var parser := JSON.new()   # parse_string would print an error for a damaged file
	var line: String = f.get_line()
	if parser.parse(line) != OK or not parser.data is Dictionary:
		return null
	var data: Dictionary = Snapshot.plain(parser.data)
	return ScriptDef.with_current_ids(data) if ScriptDef.names_old_id(line) else data
