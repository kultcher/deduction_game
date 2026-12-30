## The player's settings (playtest release, Michael, Nov 29): the window mode and reduced
## motion, kept in user://settings.cfg beside the music's [audio] (ui/soundtrack.gd owns that).
## Headless runs (tests, tools) neither read nor write the file, so no run depends on an earlier one.
extends RefCounted

const SETTINGS_PATH := "user://settings.cfg"
## Windowed resolution presets and UI scale factors (Michael, Dec 9; release audit P0 items 4-5).
const RESOLUTIONS := [
	{"key": "auto", "label": "Auto (fit screen)", "size": Vector2i.ZERO},
	{"key": "1280x720", "label": "1280 × 720", "size": Vector2i(1280, 720)},
	{"key": "1280x800", "label": "1280 × 800", "size": Vector2i(1280, 800)},
	{"key": "1600x900", "label": "1600 × 900", "size": Vector2i(1600, 900)},
	{"key": "1920x1080", "label": "1920 × 1080", "size": Vector2i(1920, 1080)},
	{"key": "2560x1440", "label": "2560 × 1440", "size": Vector2i(2560, 1440)},
]
# Up to 125% (Michael, Dec 11): the town profile scrolls and the pinned script panel undocks
# when the logical screen is short (main_layout.gd _fit_profile, main_roles.gd dock_fits), so
# the layout's minimum (~1438x602) fits 1920x1080 / 1.25 = 1536x864. It was capped at 100%
# while the profile held 721 px (Codex on #902).
const UI_SCALES := [
	{"value": 0.80, "label": "80% (Compact)"},
	{"value": 0.85, "label": "85%"},
	{"value": 0.90, "label": "90%"},
	{"value": 1.0, "label": "100% (Standard)"},   # Michael, Dec 19: not "(Default)", since a short screen starts at 125%
	{"value": 1.10, "label": "110%"},
	{"value": 1.25, "label": "125%"},
]
## Optional override for unit tests so headless runs can exercise settings persistence safely.
static var _test_settings_path: String = ""
## Optional override for unit tests: the screen height default_ui_scale reads (0 = the real screen).
static var _test_screen_height: int = 0

## Until the player chooses a UI scale, a short screen (800 px tall or less: the Steam Deck, 720p)
## starts at 125%, which fits every screen there (#1108) and reads better than 100% (Michael,
## Dec 19). Elsewhere it starts at 100%. A scale the player picks in Settings is kept.
const SMALL_SCREEN_HEIGHT := 800

static func _active() -> bool:
	return DisplayServer.get_name() != "headless" or _test_settings_path != ""

static func _settings_path() -> String:
	return _test_settings_path if _test_settings_path != "" else SETTINGS_PATH

static func _read(section: String, key: String, fallback):
	if not _active():
		return fallback
	var cfg := ConfigFile.new()
	if cfg.load(_settings_path()) != OK:
		return fallback
	return cfg.get_value(section, key, fallback)

static func _write(section: String, key: String, value) -> void:
	if not _active():
		return
	var path: String = _settings_path()
	var cfg := ConfigFile.new()
	cfg.load(path)  # keep the other sections ([audio], [new_case], ...)
	cfg.set_value(section, key, value)
	cfg.save(path)

static func fullscreen() -> bool:
	return bool(_read("display", "fullscreen", true))

static func set_fullscreen(on: bool) -> void:
	_write("display", "fullscreen", on)
	apply_window_mode()

static func reduced_motion() -> bool:
	return bool(_read("motion", "reduced_motion", false))

static func set_reduced_motion(on: bool) -> void:
	_write("motion", "reduced_motion", on)

## Whether the "Your suspicions" question opens after each meeting (Settings; Michael, Dec 20).
## The question's own "Don't ask again this case" still turns it off for one case.
static func ask_suspicions() -> bool:
	return bool(_read("prompts", "suspicions", true))

static func set_ask_suspicions(on: bool) -> void:
	_write("prompts", "suspicions", on)

static func normalize_resolution_key(key: String) -> String:
	for entry in RESOLUTIONS:
		if str(entry.key) == key:
			return key
	return "auto"

static func resolution_index(key: String = "") -> int:
	var k: String = resolution_key() if key == "" else normalize_resolution_key(key)
	for i in range(RESOLUTIONS.size()):
		if str(RESOLUTIONS[i].key) == k:
			return i
	return 0

static func resolution_key() -> String:
	return normalize_resolution_key(str(_read("display", "resolution", "auto")))

static func resolution_size(key: String = "") -> Vector2i:
	return RESOLUTIONS[resolution_index(key)].size

static func clamp_window_size(chosen: Vector2i, usable: Vector2i) -> Vector2i:
	if chosen == Vector2i.ZERO:
		return Vector2i(int(usable.x * 0.85), int(usable.y * 0.85))
	return Vector2i(mini(chosen.x, usable.x), mini(chosen.y, usable.y))

static func set_resolution(key: String) -> void:
	_write("display", "resolution", normalize_resolution_key(key))
	apply_window_mode(true)

static func normalize_ui_scale(value: float) -> float:
	var best: float = 1.0
	var best_d: float = INF
	for entry in UI_SCALES:
		var v: float = float(entry.value)
		var d: float = absf(v - value)
		if d < best_d:
			best_d = d
			best = v
	return best

static func ui_scale_index(value: float = -1.0) -> int:
	var target: float = ui_scale() if value < 0.0 else normalize_ui_scale(value)
	for i in range(UI_SCALES.size()):
		if is_equal_approx(float(UI_SCALES[i].value), target):
			return i
	return 3

static func ui_scale() -> float:
	return normalize_ui_scale(float(_read("display", "ui_scale", default_ui_scale())))

## The scale used before the player picks one: 125% on a screen SMALL_SCREEN_HEIGHT tall or less,
## else 100%. Headless runs count as a 1080 px screen.
static func default_ui_scale(screen_height: int = -1) -> float:
	var h: int = screen_height
	if h < 0:
		if _test_screen_height > 0:
			h = _test_screen_height
		elif DisplayServer.get_name() == "headless":
			h = 1080
		else:
			h = DisplayServer.screen_get_size(DisplayServer.window_get_current_screen()).y
	return 1.25 if h <= SMALL_SCREEN_HEIGHT else 1.0

static func set_ui_scale(value: float, window: Window = null) -> void:
	_write("display", "ui_scale", normalize_ui_scale(value))
	apply_ui_scale(window)

static func apply_ui_scale(window: Window = null) -> void:
	if not _active():
		return
	var win: Window = window
	if win == null:
		var loop := Engine.get_main_loop()
		if loop is SceneTree:
			win = (loop as SceneTree).root
	if win != null:
		win.content_scale_factor = ui_scale()
		if not win.has_meta("fits_art"):
			win.set_meta("fits_art", true)
			win.size_changed.connect(_fit_art_later.bind(win))
		_fit_art(win)

## The shrunk art is made again for the window's new size, so it stays sharp. That can take a second or two with a whole
## town's art loaded, so a window being dragged waits until it has held still.
static var _resizes: int = 0
static func _fit_art_later(win: Window) -> void:
	_resizes += 1
	var mine: int = _resizes
	await (Engine.get_main_loop() as SceneTree).create_timer(0.3).timeout
	if mine == _resizes and is_instance_valid(win):
		_fit_art(win)

static func _fit_art(win: Window) -> void:
	preload("res://ui/theme.gd").fit_window(win)

## Fullscreen as the project starts it, or the chosen windowed resolution (clamped and centred).
static func apply_window_mode(force_resize: bool = false) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if fullscreen():
		if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		return
	var already_windowed: bool = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED
	if not already_windowed:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	if not already_windowed or force_resize:
		var screen: int = DisplayServer.window_get_current_screen()
		var usable: Rect2i = DisplayServer.screen_get_usable_rect(screen)
		var sz := clamp_window_size(resolution_size(), usable.size)
		DisplayServer.window_set_size(sz)
		DisplayServer.window_set_position(usable.position + (usable.size - sz) / 2)

## The release build hides the spoiler tools (the Debug toggle, the dev log, the command line).
## `--release-ui` shows a debug build as a release one, for screenshots and tests.
static func release_ui() -> bool:
	return not OS.is_debug_build() or "--release-ui" in OS.get_cmdline_user_args()

## Whether the player has finished the tutorial or chosen to skip it, not merely left it (Michael, Dec 28): until then the title recommends it.
## Headless runs (tests, tools) keep no settings unless a test sets a path, so they count it as seen.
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
