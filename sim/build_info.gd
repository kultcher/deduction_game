@tool
## Which code a case ran on, for dev logs (case_start "build"), so a replay can check out the
## same commit, and the version an exported build shows. In a checkout it reads the project's
## git metadata directly (no subprocess). An exported build has no .git, so it reads
## res://build_stamp.json, which addons/build_stamp adds to every export.
extends RefCounted

const STAMP_PATH := "res://build_stamp.json"

static var _commit: String = ""
static var _read: bool = false
static var _stamp: Dictionary = {}
static var _stamp_read: bool = false

## The commit this build runs on: git in a checkout, else the export's stamp, else "".
static func commit() -> String:
	if _read:
		return _commit
	_read = true
	_commit = git_commit()
	if _commit == "":
		_commit = str(_stamp_data().get("commit", ""))
	return _commit

## The first seven characters of commit(), or "".
static func short_commit() -> String:
	return commit().substr(0, 7)

## The project's version (project.godot, application/config/version), e.g. "0.1".
static func version() -> String:
	return str(ProjectSettings.get_setting("application/config/version", ""))

## Whether this is an exported build carrying a stamp (not a checkout).
static func is_stamped_export() -> bool:
	return git_commit() == "" and not _stamp_data().is_empty()

## A field of the export's stamp ("commit", "version", "tuning", ...), or "" in a checkout.
static func stamp_value(key: String) -> String:
	return str(_stamp_data().get(key, ""))

static func _stamp_data() -> Dictionary:
	if not _stamp_read:
		_stamp_read = true
		if FileAccess.file_exists(STAMP_PATH):
			var parsed = JSON.parse_string(FileAccess.get_file_as_string(STAMP_PATH))
			if parsed is Dictionary:
				_stamp = parsed
	return _stamp

## The commit read from the checkout's git metadata; "" outside a checkout.
static func git_commit() -> String:
	var found: String = ""
	var git_dir: String = ProjectSettings.globalize_path("res://.git")
	if FileAccess.file_exists(git_dir):
		# A worktree: .git is a file naming the real git dir.
		var line: String = FileAccess.get_file_as_string(git_dir).strip_edges()
		if not line.begins_with("gitdir:"):
			return found
		git_dir = line.trim_prefix("gitdir:").strip_edges()
		if git_dir.is_relative_path():
			git_dir = ProjectSettings.globalize_path("res://").path_join(git_dir)
	if not FileAccess.file_exists(git_dir.path_join("HEAD")):
		return found
	var head: String = FileAccess.get_file_as_string(git_dir.path_join("HEAD")).strip_edges()
	if not head.begins_with("ref:"):
		found = head
		return found
	var ref: String = head.trim_prefix("ref:").strip_edges()
	var common: String = git_dir
	if FileAccess.file_exists(git_dir.path_join("commondir")):
		common = git_dir.path_join(FileAccess.get_file_as_string(git_dir.path_join("commondir")).strip_edges()).simplify_path()
	for base in [git_dir, common]:
		if FileAccess.file_exists(base.path_join(ref)):
			found = FileAccess.get_file_as_string(base.path_join(ref)).strip_edges()
			return found
	var packed: String = common.path_join("packed-refs")
	if FileAccess.file_exists(packed):
		for l in FileAccess.get_file_as_string(packed).split("\n"):
			if l.ends_with(" " + ref):
				found = l.get_slice(" ", 0)
				break
	return found
