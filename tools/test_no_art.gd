## The build without the AI art (Michael, Dec 26; "Windows (no art)" in export_presets.cfg, docs/release/windows_export.md): what stands in for a
## missing picture, and that nothing the game loads at start-up needs one. This checkout has the art, so it checks the stand-ins themselves; the
## exported pack is checked by tools/check_no_art_pack.py.
extends SceneTree

const StandIn = preload("res://ui/stand_in.gd")
const Credits = preload("res://ui/credits_panel.gd")
const PlaceIcons = preload("res://ui/place_icons.gd")
const C = preload("res://sim/content.gd")

var failures := 0

func _check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
		print("FAIL: ", what)

func _init() -> void:
	_stand_ins()
	_no_direct_references()
	_pictures_are_held()
	_presets()
	_check(not StandIn.needed(), "this checkout has its art")
	_check(Credits.lines() == Credits.LINES, "the normal build's credits are untouched")
	_check(not "AI-free" in Credits.NOTE and not "AI-free" in Credits.NO_ART_LINE, "never called AI-free")
	print("NO ART: %s" % ("all passed" if failures == 0 else "%d FAILED" % failures))
	quit(1 if failures else 0)

## A texture loaded inside _draw is freed before the frame shows, and draws as a white box: the wheel's pitchfork did (Bailiff on #1494).
func _pictures_are_held() -> void:
	var fork = load("res://ui/fx/kill_wheel.gd").Pitchfork.new()
	_check(fork.art != null, "the pitchfork holds its picture")
	fork.free()
	for path in _files("res://ui/"):
		var in_draw := false
		if not path.ends_with(".gd"):
			continue
		for line in FileAccess.get_file_as_string(path).split("\n"):
			if line.strip_edges().begins_with("func ") or line.strip_edges().begins_with("static func "):
				in_draw = "func _draw" in line
			_check(not (in_draw and "draw_texture" in line and "load(" in line), "%s draws a picture nothing holds: %s" % [path, line.strip_edges()])

func _stand_ins() -> void:
	var initials := {}
	for c in C.CAST:
		initials[str(c.name)[0]] = true
		for dir in StandIn.PEOPLE:
			var img: Image = StandIn.image(dir + c.id)
			_check(img != null and img.get_size() == StandIn.PEOPLE[dir], "%s%s has a stand-in the size of its picture" % [dir, c.id])
	_check(initials.size() == C.CAST.size(), "no two people share an initial")
	var face: Image = StandIn.image("art/portraits/agnes")
	var ink := 0
	for x in face.get_width():
		for y in face.get_height():
			if face.get_pixel(x, y).get_luminance() < 0.2:
				ink += 1
	_check(ink > 1500, "the initial is written in the circle")
	for rel in StandIn.WORDS:
		_check(StandIn.image(rel).get_size() == StandIn.WORDS[rel][1], rel + " has its word")
		_check(ResourceLoader.exists("res://assets/%s.png" % rel), rel + " is still a picture the game uses")
	for rel in ["ui/checkbox_off", "ui/checkbox_on", "ui/checkbox_off_disabled", "ui/checkbox_on_disabled"]:
		_check(StandIn.image(rel) != null, rel + " is drawn")
	_check(StandIn.image("ui/checkbox_on").get_data() != StandIn.image("ui/checkbox_off").get_data(), "a ticked box looks ticked")
	for rel in StandIn.PLAQUES:
		_check(StandIn.plaque(rel, [1, 2, 3, 4]).content_margin_bottom == 4, rel + " has a flat plaque")
	_check(StandIn.image("ui/roles/seer") == null, "a role's icon has no stand-in: its name is beside it")
	var short := {}
	for l in C.LOCATIONS:
		short[PlaceIcons.short_name(l)] = true
	_check(short.size() == C.LOCATIONS.size(), "each place's two letters are its own")

## A preload or a scene's reference to a picture breaks its script or scene when the picture isn't there.
func _no_direct_references() -> void:
	for path in _files("res://"):
		var text: String = FileAccess.get_file_as_string(path)
		for line in text.split("\n"):
			var hard: bool = "preload(\"res://assets/art" in line or "preload(\"res://assets/ui" in line
			hard = hard or (path.ends_with(".tscn") and "path=\"res://assets/art" in line) or (path.ends_with(".tscn") and "path=\"res://assets/ui" in line)
			_check(not hard, "%s needs a picture to load at all: %s" % [path, line.strip_edges().left(120)])

func _files(dir: String) -> Array:
	var out: Array = []
	for d in DirAccess.get_directories_at(dir):
		if not d.begins_with(".") and not dir + d in ["res://tools", "res://docs", "res://export", "res://logs", "res://assets"]:
			out.append_array(_files(dir + d + "/"))
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd") or (f.ends_with(".tscn") and dir != "res://ui/puppets/"):   # the presets leave the puppets' scenes out
			out.append(dir + f)
	return out

## Each no-art preset is its normal preset plus the same things left out.
func _presets() -> void:
	var cfg := ConfigFile.new()
	_check(cfg.load("res://export_presets.cfg") == OK, "the presets can be read")
	var left_out := {}
	for i in 4:
		left_out[cfg.get_value("preset.%d" % i, "name")] = str(cfg.get_value("preset.%d" % i, "exclude_filter"))
	for pair in [["Windows Desktop", "Windows (no art)"], ["Linux (smoke test)", "Linux (no art, smoke test)"]]:
		_check(left_out.has(pair[1]) and left_out[pair[1]].begins_with(left_out[pair[0]]), pair[1] + " leaves out all its normal preset does")
		for what in ["assets/art/*", "assets/ui/*", "ui/puppets/*.tscn", "assets/audio/music/town_square_*"]:
			_check(what in left_out[pair[1]] and not what in left_out[pair[0]], "%s leaves out %s, and the normal one doesn't" % [pair[1], what])
	# The old expression portraits ship only if the game can show them (release size; Michael, Dec 29).
	var switching: bool = preload("res://ui/vn_portraits.gd").EXPRESSION_SWITCHING_ENABLED
	for normal in ["Windows Desktop", "Linux (smoke test)"]:
		for what in ["assets/art/cast_expressions/*", "assets/art/portrait_expression_poc/*"]:
			_check((what in left_out[normal]) != switching, "%s leaves out %s only while expressions are switched off" % [normal, what])
	# The game's icon is the Demon's mask, which is AI art, so the versions without the art turn it off (Michael, Dec 31).
	_check(ResourceLoader.exists(str(ProjectSettings.get_setting("application/config/icon"))) and str(ProjectSettings.get_setting("application/config/icon.no_art")) == "", "the game has an icon, and a build marked no_art has none")
	for i in 4:
		var preset: String = cfg.get_value("preset.%d" % i, "name")
		_check((str(cfg.get_value("preset.%d" % i, "custom_features")) == "no_art") == ("(no art" in preset), "only the no-art presets are marked no_art (%s)" % preset)
		if preset.begins_with("Windows"):
			_check((str(cfg.get_value("preset.%d.options" % i, "application/icon")) != "") != ("(no art" in preset), "only the normal Windows preset names the icon (%s)" % preset)
	_check(left_out["Windows (no art)"] == left_out["Linux (no art, smoke test)"], "both no-art presets leave out the same things")
