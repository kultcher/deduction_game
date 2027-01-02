## Per-case free-form notes persistence (Michael, Dec 9; release audit P1 item 6).
## Stores each case's notes under user://notes/<case key>.txt. A case is its number, town size
## and script together (Michael, Dec 11): the same number dealt for another town or script is
## another case, with notes of its own. Headless runs stay isolated unless an explicit test
## directory is passed.
extends RefCounted

const ScriptDef = preload("res://sim/script_def.gd")
const NOTES_DIR := "user://notes"

static func _active(dir: String) -> bool:
	return DisplayServer.get_name() != "headless" or dir != NOTES_DIR

## The case's key: "case_<number>_<town size>_<script tag>", the tag a short hash of the script.
static func case_key(w) -> String:
	return key_of(w.seed_value, w.npcs.size(), w.case_script.to_dict() if w.case_script != null else {})

## The same key from its parts, for a case read back from a log (ui/archive/log_import.gd).
static func key_of(seed_value: int, size: int, script: Dictionary) -> String:
	return _key(seed_value, size, JSON.stringify(script) if not script.is_empty() else "")

static func _key(seed_value: int, size: int, script_text: String) -> String:
	# A renamed role keeps its first id here, so a case played before the rename keeps its key, and its notes with it.
	for old in ScriptDef.RENAMED_IDS:
		if old in ["wakeman", "diviner"]:
			continue   # the Night Watch and the Dowser they became were there before them, and every case with one is keyed by that
		script_text = script_text.replace("\"%s\"" % ScriptDef.RENAMED_IDS[old], "\"%s\"" % old)
	return "case_%d_%d_%08x" % [seed_value, size, script_text.hash() & 0xffffffff]

## The key a case had while its script's Dowser was still the Diviner (Dec 24 to 31), or "" for a case without one. Loading such a script now gives the
## Dowser, so its notes are looked for here too (Codex on #1771).
static func diviner_key(w) -> String:
	if w.case_script == null or not "dowser" in w.case_script.town:
		return ""
	return _key(w.seed_value, w.npcs.size(), JSON.stringify(w.case_script.to_dict()).replace("\"dowser\"", "\"diviner\""))

static func path_for(key: String, dir: String = NOTES_DIR) -> String:
	return "%s/%s.txt" % [dir, key]

## Notes saved before Dec 11 were named by case number alone (case_<number>.txt). The first case
## opened with that number takes the old file over, renaming it to its own key, so it's never
## shared by every case dealt from the same number (Codex on #924).
static func legacy_path_for(seed_value: int, dir: String = NOTES_DIR) -> String:
	return "%s/case_%d.txt" % [dir, seed_value]

static func load_notes(key: String, dir: String = NOTES_DIR, legacy_seed: int = -1, earlier_key: String = "") -> String:
	if not _active(dir) or key == "":
		return ""
	var path: String = path_for(key, dir)
	if earlier_key != "" and not FileAccess.file_exists(path) and FileAccess.file_exists(path_for(earlier_key, dir)):
		DirAccess.rename_absolute(ProjectSettings.globalize_path(path_for(earlier_key, dir)), ProjectSettings.globalize_path(path))
	if legacy_seed >= 0 and not FileAccess.file_exists(path) and FileAccess.file_exists(legacy_path_for(legacy_seed, dir)):
		DirAccess.rename_absolute(ProjectSettings.globalize_path(legacy_path_for(legacy_seed, dir)), ProjectSettings.globalize_path(path))
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	return f.get_as_text()

static func save_notes(key: String, text: String, dir: String = NOTES_DIR) -> void:
	if not _active(dir) or key == "":
		return
	var path: String = path_for(key, dir)
	var abs_path: String = ProjectSettings.globalize_path(path)
	if text == "":
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(abs_path)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(text)
