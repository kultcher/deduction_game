## The player's settings (playtest release, Michael, Nov 29): the window mode and reduced
## motion, kept in user://settings.cfg beside the music's [audio] (ui/soundtrack.gd owns that).
## Headless runs (tests, tools) neither read nor write the file, so no run depends on an earlier one.
extends RefCounted

const SETTINGS_PATH := "user://settings.cfg"

static func _active() -> bool:
	return DisplayServer.get_name() != "headless"

static func _read(section: String, key: String, fallback):
	if not _active():
		return fallback
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return fallback
	return cfg.get_value(section, key, fallback)

static func _write(section: String, key: String, value) -> void:
	if not _active():
		return
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)  # keep the other sections ([audio], [new_case], ...)
	cfg.set_value(section, key, value)
	cfg.save(SETTINGS_PATH)

static func fullscreen() -> bool:
	return bool(_read("display", "fullscreen", true))

static func set_fullscreen(on: bool) -> void:
	_write("display", "fullscreen", on)
	apply_window_mode()

static func reduced_motion() -> bool:
	return bool(_read("motion", "reduced_motion", false))

static func set_reduced_motion(on: bool) -> void:
	_write("motion", "reduced_motion", on)

## Fullscreen as the project starts it, or a window of most of the screen, centred.
static func apply_window_mode() -> void:
	if not _active():
		return
	if fullscreen():
		if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		return
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED:
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	var screen: int = DisplayServer.window_get_current_screen()
	var usable: Rect2i = DisplayServer.screen_get_usable_rect(screen)
	var sz := Vector2i(int(usable.size.x * 0.85), int(usable.size.y * 0.85))
	DisplayServer.window_set_size(sz)
	DisplayServer.window_set_position(usable.position + (usable.size - sz) / 2)

## The release build hides the spoiler tools (the Debug toggle, the dev log, the command line).
## `--release-ui` shows a debug build as a release one, for screenshots and tests.
static func release_ui() -> bool:
	return not OS.is_debug_build() or "--release-ui" in OS.get_cmdline_user_args()

## Whether the player has finished or skipped the tutorial: the title's first New case starts it.
## Headless runs (tests, tools) keep no settings, so they count it as seen.
static func tutorial_seen() -> bool:
	return not _active() or bool(_read("tutorial", "seen", false))

static func set_tutorial_seen(on: bool) -> void:
	_write("tutorial", "seen", on)

## The version Bailiff sets (application/config/version); "" if none.
static func version() -> String:
	return preload("res://sim/build_info.gd").version()

## "Playtest build 0.1 (abc1234)": the commit names the exact build in a tester's report
## (Michael, Nov 29). Without a commit (no checkout, no export stamp), just the version.
static func version_label() -> String:
	var v: String = version()
	if v == "":
		return ""
	var sha: String = preload("res://sim/build_info.gd").short_commit()
	return "Playtest build %s (%s)" % [v, sha] if sha != "" else "Playtest build %s" % v
