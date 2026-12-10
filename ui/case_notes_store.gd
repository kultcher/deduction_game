## Per-case free-form notes persistence (Michael, Dec 9; release audit P1 item 6).
## Stores each case's notes under user://notes/case_<seed>.txt. Headless runs stay isolated
## unless an explicit test directory is passed.
extends RefCounted

const NOTES_DIR := "user://notes"

static func _active(dir: String) -> bool:
	return DisplayServer.get_name() != "headless" or dir != NOTES_DIR

static func path_for(seed_value: int, dir: String = NOTES_DIR) -> String:
	return "%s/case_%d.txt" % [dir, seed_value]

static func load_notes(seed_value: int, dir: String = NOTES_DIR) -> String:
	if not _active(dir):
		return ""
	var path: String = path_for(seed_value, dir)
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	return f.get_as_text()

static func save_notes(seed_value: int, text: String, dir: String = NOTES_DIR) -> void:
	if not _active(dir):
		return
	var path: String = path_for(seed_value, dir)
	var abs_path: String = ProjectSettings.globalize_path(path)
	if text == "":
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(abs_path)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(text)
