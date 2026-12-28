## Clicking the button that opened a menu closes it and leaves it closed, with real mouse events
## (playtests 35941 U1/U2 and 32927: the menus in a conversation still flickered shut and open).
## Presses and releases go through Input as the engine delivers them, so the popup's own
## click-outside close runs before the button's press, as it does in play.
##   godot --headless --path . --script res://tools/test_menu_reclick.gd
extends SceneTree
const ColumnMenus = preload("res://ui/column_menus.gd")
const MainActions = preload("res://ui/main_actions.gd")

var checks := 0
var fails := 0
var m

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _frames(n: int) -> void:
	for _i in range(n):
		await process_frame

func _mouse(at: Vector2, down: bool) -> void:
	# In a real window the engine asks the system where the pointer is: move it there too.
	if DisplayServer.get_name() != "headless":
		DisplayServer.warp_mouse(Vector2i(at * Vector2(DisplayServer.window_get_size()) / root.get_visible_rect().size))
		OS.delay_msec(20)
		DisplayServer.process_events()
	var move := InputEventMouseMotion.new()
	move.position = at
	move.global_position = at
	move.button_mask = 0 if down else MOUSE_BUTTON_MASK_LEFT
	Input.parse_input_event(move)
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = down
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	ev.position = at
	ev.global_position = at
	Input.parse_input_event(ev)
	Input.flush_buffered_events()

## Press, hold for `held` seconds, release.
func click(at: Vector2, held: float = 0.05) -> void:
	_mouse(at, true)
	await create_timer(held).timeout
	_mouse(at, false)
	await _frames(4)

func button(starts: String) -> Button:
	for b in m.find_children("*", "Button", true, false):
		if b.text.begins_with(starts) and b.is_visible_in_tree() and not b.is_queued_for_deletion():
			return b
	return null

func _reclick(starts: String, held: float) -> void:
	var b := button(starts)
	check(b != null, "%s is on screen" % starts)
	if b == null:
		return
	var at: Vector2 = b.get_global_rect().get_center()
	await click(at)
	check(m.popup.visible, "%s: the first click opens its menu" % starts)
	await click(at, held)
	check(not m.popup.visible, "%s: a second click (held %d ms) closes it, and it stays closed" % [starts, int(held * 1000)])
	await click(at)
	check(m.popup.visible, "%s: the next click opens it again" % starts)
	m.popup.hide()
	await _frames(3)

func _menu(what: String, at: Callable, open: Callable, held: float) -> void:
	await click(at.call())
	await _frames(3)
	check(open.call(), "%s: the first click opens its menu" % what)
	await click(at.call(), held)
	await _frames(3)
	check(not open.call(), "%s: a second click (held %d ms) closes it, and it stays closed" % [what, int(held * 1000)])

func _run() -> void:
	root.size = Vector2i(1920, 1080)
	m = load("res://ui/main.tscn").instantiate()
	m.reduced_motion = true
	root.add_child(m)
	await _frames(6)
	m.title_screen.hide()
	m.seed_box.value = 7   # any deal will do: the menus are what's under test
	m._new_case()
	await _frames(8)
	if m.g.state == "approach":
		m._run("decline")
		m.finish_streaming()
		await _frames(4)
	if m.roles_showing:
		preload("res://ui/main_roles.gd").hide(m)
	var who = null
	for n in m.g.w.living():
		if m.g.can_see(n) and n.busy_with == "" and not n.silenced and not n.at_home():
			who = n
			break
	check(who != null, "someone is about to talk to")
	m._run("go " + who.loc)
	m.finish_streaming()
	await _frames(3)
	m._run("talk " + who.id)
	m.finish_streaming()
	await _frames(4)
	m.g.pending_request = {}
	MainActions.refresh(m)
	await _frames(4)
	for held in [0.05, 0.6]:
		for starts in ["Ask about", "Offer", "Ask where they were", "Ask about others"]:
			await _reclick(starts, held)
	# The card picker has no anchor: the button just clicked opened it.
	var show_card := button("Present a card")
	var card_at: Vector2 = show_card.get_global_rect().get_center()
	await click(card_at)
	check(m.popup.visible, "Present a card: the first click opens its picker")
	if not Rect2(m.popup.position, m.popup.size).has_point(card_at):
		await click(card_at)
		check(not m.popup.visible, "Present a card: a second click closes it")
	m.popup.hide()
	await _frames(3)
	# A click elsewhere closes the menu, and the button then opens it at the first press.
	var b := button("Offer")
	await click(b.get_global_rect().get_center())
	await click(Vector2(1700, 20))
	check(not m.popup.visible, "a click elsewhere closes the menu")
	await click(b.get_global_rect().get_center())
	check(m.popup.visible, "and the button's next click opens it")
	m.popup.hide()
	await _frames(3)

	# The dropdowns and menus that have their own button (#1212), by the same real clicks.
	var more: MenuButton = null
	for x in m.find_children("*", "MenuButton", true, false):
		if x.text.begins_with("More"):
			more = x
	for pair in [["More", more, more.get_popup()], ["the profile's name list", m.profile.person_opt, m.profile.person_opt.get_popup()]]:
		for held in [0.05, 0.6]:
			await _menu(pair[0], func(): return pair[1].get_global_rect().get_center(), func(): return ColumnMenus.is_open(pair[2]), held)
			ColumnMenus.close(pair[2])
			await create_timer(0.3).timeout

	# Your suspicions: the portrait circles.
	var guess = preload("res://ui/daily_guess.gd").open(m, func(_ok): pass, Callable())
	await create_timer(0.6).timeout
	var face: Control = guess._circles[0].face
	await _menu("a suspicion's circle", func(): return face.get_global_rect().get_center(), func(): return guess._picker != null and is_instance_valid(guess._picker) and guess._picker.visible, 0.3)
	guess.queue_free()
	await _frames(3)

	# The Workshop's own menus.
	m.case_view.visible = true
	m.case_view.refresh()
	m.case_view.open_workshop()
	await _frames(12)
	var ed = m.case_view.workshop.editor
	var add: Button = ed.top_row.get_node("AddProfileInfo")
	# It opens at the pointer, over the right half of its button: the clicks stay on the left edge,
	# moving left, so the second lands on the button and not on the menu.
	var spot := [40.0]
	await _menu("Add Profile Info", func():
		spot[0] -= 15.0
		return add.get_global_rect().position + Vector2(spot[0], add.size.y / 2.0), func(): return ColumnMenus.is_open(ed.field_menu), 0.3)
	var solver: MenuButton = ed.solver_menu
	await _menu("Evidence Tools", func(): return solver.get_global_rect().get_center(), func(): return ColumnMenus.is_open(solver.get_popup()), 0.3)
	# A premise's own field, drawn on the canvas.
	preload("res://ui/live_workshop_fields.gd").add_premise(ed)
	ed.canvas.queue_redraw()
	await _frames(6)
	var pid: String = ed.board.nodes.keys().filter(func(k): return ed.board.nodes[k].kind == "premise")[0]
	var field: Array = ed.canvas.fields.get(pid, []).filter(func(f): return f.field == "type")
	check(not field.is_empty(), "the premise draws its fields")
	if not field.is_empty():
		var r: Rect2 = field[0].rect
		var in_x := [30.0]
		await _menu("a premise's field", func():
			in_x[0] -= 12.0
			return ed.canvas.get_global_transform_with_canvas() * (r.position + Vector2(in_x[0], r.size.y / 2.0)), func(): return ColumnMenus.is_open(ed.field_menu), 0.3)
	print("Menu reclick: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
