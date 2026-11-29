## BuildInfo (sim/build_info.gd) gives a checkout's git commit and the project's version, and
## the export's stamp is wired up: an exported build has no .git, so it reads
## res://build_stamp.json, which the build_stamp editor plugin adds at export time. The export
## itself is checked by hand (docs/release/windows_export.md).
##   godot --headless --path . --script res://tools/test_build_info.gd
extends SceneTree
const BuildInfo = preload("res://sim/build_info.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var git: String = BuildInfo.git_commit()
	check(git.length() == 40 and git.is_valid_hex_number(), "a checkout reads a 40-character commit from git (%s)" % git)
	check(BuildInfo.commit() == git, "commit() prefers git in a checkout")
	check(BuildInfo.short_commit() == git.substr(0, 7), "short_commit() is the first seven characters")
	check(BuildInfo.version() != "", "project.godot sets application/config/version (%s)" % BuildInfo.version())
	check(not BuildInfo.is_stamped_export(), "a checkout is not a stamped export")
	check(not FileAccess.file_exists(BuildInfo.STAMP_PATH), "no build_stamp.json sits in the project folder (exports add it)")
	var plugins: PackedStringArray = ProjectSettings.get_setting("editor_plugins/enabled", PackedStringArray())
	check("res://addons/build_stamp/plugin.cfg" in plugins, "the build_stamp plugin is enabled, so every export is stamped")
	# Playtest 94541: once the version was set, case_start logged "0.1" instead of the commit.
	var g = preload("res://game/game.gd").new()
	g.new_case(1, 7, null)
	check(g.w.trace_build == git, "a case's dev log records the commit, not the version (%s)" % g.w.trace_build)
	check(BuildInfo.stamp_value("tuning") == "", "a checkout has no stamped tuning fingerprint")
	check(g.w.trace_tuning == FileAccess.get_file_as_string("res://sim/tuning.gd").sha256_text().substr(0, 12),
		"the tuning fingerprint is the source hash the export stamp also records")
	var presets := ConfigFile.new()
	check(presets.load("res://export_presets.cfg") == OK, "export_presets.cfg loads")
	var windows := -1
	for s in presets.get_sections():
		if presets.get_value(s, "platform", "") == "Windows Desktop":
			windows = int(s.trim_prefix("preset."))
	check(windows >= 0, "there is a Windows Desktop preset")
	if windows >= 0:
		var ex: String = presets.get_value("preset.%d" % windows, "exclude_filter", "")
		for f in ["tools/*", "docs/*", "tests/*", "logs/*", "Claude outputs/*"]:
			check(f in ex, "the Windows preset excludes %s" % f)
	print("Build info: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
