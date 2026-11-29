## The scroll cues (Michael, Nov 29): a chevron on a scroll's top or bottom edge, shown only
## while there's more past that edge; the script window carries them.
##   godot --headless --path . --script res://tools/test_scroll_cue.gd
extends SceneTree

const ScrollCue = preload("res://ui/scroll_cue.gd")
const Roles = preload("res://ui/main_roles.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	call_deferred("_run")

func _frames(n: int = 4) -> void:
	for i in n:
		await process_frame

func _run() -> void:
	# A bare scroll with tall content.
	var box = VBoxContainer.new()
	box.size = Vector2(200, 100)
	root.add_child(box)
	var sc = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(sc)
	var tall = Control.new()
	tall.custom_minimum_size = Vector2(100, 500)
	sc.add_child(tall)
	var cue = ScrollCue.wrap(sc)
	check(sc.get_parent() == cue and cue.get_parent() == box, "the cue holder takes the scroll's place")
	check(cue.up.mouse_filter == Control.MOUSE_FILTER_IGNORE and cue.down.mouse_filter == Control.MOUSE_FILTER_IGNORE, "the cues let clicks through")
	await _frames()
	check(not cue.up.visible and cue.down.visible, "at the top: only 'more below'")
	sc.scroll_vertical = 150
	await _frames()
	check(cue.up.visible and cue.down.visible, "in the middle: both")
	sc.scroll_vertical = 10000
	await _frames()
	check(cue.up.visible and not cue.down.visible, "at the end: only 'more above'")
	tall.custom_minimum_size = Vector2(100, 40)
	await _frames()
	check(not cue.up.visible and not cue.down.visible, "content that fits: neither")
	box.queue_free()

	# The script window.
	var scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	root.add_child(scene)
	scene.seed_box.value = 692
	scene._new_case()
	Roles.open(scene)
	await _frames(6)
	var rc = scene.roles_scroll_cue
	check(rc != null and rc.scroll.is_ancestor_of(scene.roles_box), "the script window's list has cues")
	var bar = rc.scroll.get_v_scroll_bar()
	var overflows: bool = bar.max_value - bar.page > 1.0
	check(rc.down.visible == overflows and not rc.up.visible, "opened at the top: 'more below' only if the list runs on (%s)" % overflows)

	print("Scroll cue: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
