@tool
extends EditorExportPlugin
## At export time, reads the commit from the checkout (as BuildInfo does in the editor) and
## adds res://build_stamp.json to the pack. An exported build has no .git, so BuildInfo reads
## this file instead. Nothing is written into the project folder.

const BuildInfo = preload("res://sim/build_info.gd")

func _get_name() -> String:
	return "BuildStamp"

func _export_begin(_features: PackedStringArray, is_debug: bool, _path: String, _flags: int) -> void:
	var stamp: Dictionary = {
		"version": BuildInfo.version(),
		"commit": BuildInfo.git_commit(),
		# Tuning.fingerprint()'s hash of the source, which an export can't read back.
		"tuning": FileAccess.get_file_as_string("res://sim/tuning.gd").sha256_text().substr(0, 12),
		"exported_utc": Time.get_datetime_string_from_system(true),
		"debug": is_debug,
	}
	if stamp["commit"] == "":
		push_warning("Build stamp: no git commit found; the export will show no commit.")
	add_file(BuildInfo.STAMP_PATH, JSON.stringify(stamp, "\t").to_utf8_buffer(), false)
