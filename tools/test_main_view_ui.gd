## Main-view UI batch (Michael, Dec 1):
##   1. Map NPC clicks select a profile on a zoomed-in block, committed or not;
##      buildings stay gated by the Nov 29 commit rule.
##   2. "Listen to the gossip" shows once committed to the Square in the evening.
##   3. "Check the Town Hall Records (n/3)" shows once committed to the Square in the
##      morning/afternoon, greyed at 0/3, never hidden.
##   4. The profile panel is full-size before anyone is clicked, keeps the
##      dropdown-only "Choose someone" look while empty, and doesn't jump.
##   godot --headless --path . --script res://tools/test_main_view_ui.gd
extends SceneTree

const C = preload("res://sim/content.gd")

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
	for i in range(n):
		await process_frame

func _run() -> void:
	var scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	scene.pacing_enabled = false
	root.add_child(scene)
	await _frames()
	var g = scene.g
	if g.state == "approach":
		scene._run("decline")
	scene._refresh_all()
	await _frames()

	# The Town tab marks where you are and stays pressed when clicked (Michael, Dec 20).
	var town_tab: Button = scene.find_child("TownTab", true, false)
	check(town_tab != null and town_tab.button_pressed, "the Town tab shows pressed")
	if town_tab != null:
		town_tab.button_pressed = false   # what a click on a pressed toggle does
		check(town_tab.button_pressed, "and a click doesn't unpress it")

	# At night, a heading says Ward and Lookout exclude each other (Michael, Dec 7).
	var was_state: String = g.state
	g.state = "night"
	scene.inspect_pages.clear()
	scene._phase_held = false
	preload("res://ui/main_actions.gd").refresh(scene)
	var head = scene.actions.get_node_or_null("NightActionHeading")
	check(head != null and head.text == "Choose one night action" and scene.actions.get_child(0) == head, "the night's buttons sit under \"Choose one night action\" (%s)" % str(scene.actions.get_children().map(func(c): return str(c.get("text"))).slice(0, 3)))
	g.state = was_state
	preload("res://ui/main_actions.gd").refresh(scene)

	# --- 4. Profile panel: full-size from the first paint, with the first person chosen.
	var prof = scene.profile
	check(prof.current() == g.w.living()[0].id, "the first person in town is chosen at game start (Michael, Dec 20)")
	var empty_min: Vector2 = prof.get_combined_minimum_size()
	var empty_size: Vector2 = prof.size
	check(empty_min == Vector2(580, 721), "the panel reserves the filled footprint from the first paint (%s)" % empty_min)
	var first = g.w.living()[0]
	scene._select_person(first.id)
	await _frames()
	await _frames()
	var filled_min: Vector2 = prof.get_combined_minimum_size()
	check(filled_min == empty_min, "selecting a person doesn't grow the panel's footprint (%s)" % filled_min)
	check(prof.size.is_equal_approx(empty_size), "selecting a person doesn't move the panel (%s -> %s)" % [empty_size, prof.size])
	check(prof.custom_minimum_size == Vector2(580, 721), "the filled size is held as the panel minimum (%s)" % prof.custom_minimum_size)
	prof.person_opt.select(-1)
	prof.refresh()
	await _frames()
	check(prof.custom_minimum_size == Vector2(580, 721) and prof.get_combined_minimum_size() == Vector2(580, 721),
		"going back to empty keeps the held footprint")

	# --- 1. Map NPC clicks: profile on a zoomed-in block, before committing.
	var npc = null
	for n in g.w.living():
		if g.can_see_ui(n) and C.loc_block(n.loc) == "square":
			npc = n
			break
	if npc == null:
		for n in g.w.living():
			if g.can_see_ui(n) and C.loc_block(n.loc) != "":
				npc = n
				break
	if npc == null:
		for n in g.w.living():
			if C.loc_block(n.loc) != "":
				npc = n
				break
	var npc_block: String = C.loc_block(npc.loc)
	var on_block: Array = C.LOCATIONS.keys().filter(func(l): return C.loc_block(l) == npc_block)
	check(not on_block.is_empty(), "the zoomed block (%s) has a clickable building" % npc_block)
	scene.map.zoom_to(npc_block)
	await _frames()
	check(not g.moved, "still uncommitted on the zoomed-in block (%s)" % npc_block)
	# A building on the same block stays gated: no travel, no selection.
	var loc_before: String = g.loc
	if not on_block.is_empty():
		scene._on_map_clicked("location", str(on_block[0]))
		await _frames()
		check(not g.moved and g.loc == loc_before and prof.current() == "", "a building click while uncommitted doesn't travel or select")
	# The NPC click selects their profile.
	scene._on_map_clicked("npc", npc.id)
	await _frames()
	check(prof.current() == npc.id, "clicking %s on the zoomed-in block opens their profile" % npc.name)
	# A building on another block still zooms instead of travelling.
	scene._on_map_clicked("location", "wharf")
	await _frames()
	check(scene.map.zoom_block == "docks" and not g.moved and g.loc == loc_before, "a building on another block zooms there, still uncommitted")

	# --- 2. Gossip button: only once committed to the Square, in the evening.
	# Standing at the Town Hall (a Square spot, not the tavern) still counts.
	g.w.phase = C.EVENING
	g.moved = true
	g.loc = "town_hall"
	scene._sync_travel_button()
	check(scene.gossip_button.visible, "gossip shows committed to the Square in the evening, even at the Town Hall")
	g.w.phase = C.MORNING
	scene._sync_travel_button()
	check(not scene.gossip_button.visible, "gossip hides in the morning")
	g.w.phase = C.EVENING
	g.moved = false
	scene._sync_travel_button()
	check(not scene.gossip_button.visible, "gossip hides before committing (old whole-town behaviour gone)")
	g.moved = true
	g.loc = "wharf"
	scene._sync_travel_button()
	check(not scene.gossip_button.visible, "gossip hides committed to another block")

	# --- 3. Town Hall button: Square-committed, morning/afternoon; greyed at 0/3.
	check(scene.town_hall_button != null and scene.town_hall_button.get_parent() == scene.map_stage,
		"the Town Hall button sits beside the gossip button in the map slot")
	g.moved = true
	g.loc = "town_hall"
	g.w.town_hall_uses_left = 3
	g.w.phase = C.MORNING
	scene._sync_travel_button()
	check(scene.town_hall_button.visible and not scene.town_hall_button.disabled
		and scene.town_hall_button.text == "Check the Town Hall Records (3/3)",
		"morning on the Square: Town Hall button shows (3/3), enabled (%s)" % scene.town_hall_button.text)
	check(not scene.gossip_button.visible, "gossip and Town Hall never share the slot")
	g.w.phase = C.AFTERNOON
	scene._sync_travel_button()
	check(scene.town_hall_button.visible, "afternoon on the Square: Town Hall button still shows")
	g.w.phase = C.EVENING
	scene._sync_travel_button()
	check(not scene.town_hall_button.visible and scene.gossip_button.visible,
		"evening: Town Hall hides, gossip takes the slot")
	g.w.phase = C.MORNING
	g.moved = false
	scene._sync_travel_button()
	check(not scene.town_hall_button.visible, "Town Hall hides before committing")
	g.moved = true
	g.loc = "wharf"
	scene._sync_travel_button()
	check(not scene.town_hall_button.visible, "Town Hall hides committed to another block")
	g.loc = "town_hall"
	g.w.town_hall_uses_left = 0
	scene._sync_travel_button()
	check(scene.town_hall_button.visible and scene.town_hall_button.disabled
		and scene.town_hall_button.text == "Check the Town Hall Records (0/3)",
		"at 0/3 the button stays visible, greyed out, showing the budget (%s)" % scene.town_hall_button.text)
	# Pressing it from another Square spot runs go town_hall + records.
	g.w.town_hall_uses_left = 3
	g.loc = "tavern"
	scene._sync_travel_button()
	scene.town_hall_button.pressed.emit()
	await _frames(8)
	# Consulting ends the phase, so _end_phase clears loc/moved for the next phase.
	check(g.w.town_hall_uses_left == 2 and g.w.phase == C.AFTERNOON,
		"pressing the button walks to the Town Hall and consults (uses left %d, now %s)" % [g.w.town_hall_uses_left, C.PHASES[g.w.phase]])

	# Already standing there: no "go" first, which would be refused and stop the action
	# (Codex P2 on #715).
	scene.inspect_pages.clear()   # the last reading held the phase; read it through
	scene._phase_held = false
	g.state = "day"
	g.moved = true
	g.loc = "town_hall"
	# Read today (Michael, Dec 7): the button greys out with his refusal line, the map marker
	# greys, and the travel summary says so; the budget still shows.
	scene.conversation_view.hide()   # the records reading is read through
	scene._sync_travel_button()
	check(scene.town_hall_button.visible and scene.town_hall_button.disabled and scene.town_hall_button.text == "Check the Town Hall Records (2/3)"
		and scene.town_hall_button.tooltip_text == scene.TOWN_HALL_READ_TODAY, "read today: the button greys out with the refusal line, budget shown (%s)" % scene.town_hall_button.text)
	var tsum: Dictionary = preload("res://ui/travel_confirm.gd").summary(g, "square")
	check(tsum.lines.any(func(l): return "already been through the Town Hall's records today" in str(l)), "the travel summary says the records were read today")
	check(scene.map._action_marker("town_hall") != "", "the map marker stays on a day already read (greyed when drawn)")
	g.w.town_hall_day = -1   # once a day (Michael, Dec 6): as if the next day
	scene._sync_travel_button()
	check(not scene.town_hall_button.disabled and scene.town_hall_button.tooltip_text.begins_with("Learn two roles"), "the next day it's open again")
	scene.town_hall_button.pressed.emit()
	await _frames(8)
	check(g.w.town_hall_uses_left == 1, "pressing it at the Town Hall consults without walking (uses left %d)" % g.w.town_hall_uses_left)
	g.w.phase = C.EVENING
	g.state = "day"
	g.moved = true
	g.loc = "tavern"
	scene.inspect_pages.clear()
	scene._phase_held = false
	scene.go_then("tavern", "gossip")
	await _frames(8)
	var errs: Array = g.last_events.filter(func(e): return str(e.get("k", "")) == "error")
	check(errs.is_empty() and not scene.inspect_pages.is_empty(), "gossip at the tavern runs without walking (%s)" % str(errs))

	# The player's own abilities have a window of their own, between Case board and Notes
	# (Michael, Dec 6).
	var Toolkit = preload("res://ui/main_toolkit.gd")
	var top_names: Array = []
	for b in scene.find_children("*", "Button", true, false):
		if b.text in ["Case board", Toolkit.TITLE, "Notes"] and b.get_parent() is HBoxContainer:
			top_names.append(b.text)
	check(top_names.slice(0, 3) == ["Case board", Toolkit.TITLE, "Notes"], "the %s button sits between Case board and Notes (%s)" % [Toolkit.TITLE, str(top_names)])
	g.w.tools["ward"] = 1
	g.w.tools["clemency"] = 0
	Toolkit.open(scene)
	await _frames()
	var rows: Array = scene.toolkit_box.get_children().map(func(r): return str(r.name))
	check(scene.toolkit_win.visible and rows == ["Ability_ward", "Ability_clemency", "Ability_lookout"], "it lists the Ward, Clemency and Lookout (%s)" % str(rows))
	var heads: Array = scene.toolkit_box.find_children("*", "Label", true, false).map(func(l): return l.text).filter(func(t): return "  ·  " in t)
	check(heads == ["Ward  ·  Ready", "Clemency  ·  Used", "Lookout  ·  Each night"], "and says which is spent (%s)" % str(heads))
	Toolkit.toggle(scene)
	check(not scene.toolkit_win.visible, "clicking Apparatus again puts the window away")
	Toolkit.toggle(scene)
	check(scene.toolkit_win.visible, "clicking Apparatus once more brings it back")
	scene.toolkit_win.hide()

	# Presenting to one person (Michael, Dec 6): every case, and only the cards about them that
	# get a set reaction (Beadle, Dec 6).
	var Pickers = preload("res://ui/main_pickers.gd")
	var who = g.w.living()[0]
	var other = g.w.living()[1]
	var night_seen := {"kind": "sighting", "subject": [who.id], "phase": C.NIGHT, "source": other.id}
	var day_seen := {"kind": "sighting", "subject": [who.id], "phase": C.MORNING, "source": "player"}
	var reading := {"kind": "info", "subject": [other.id], "data": {"pair": [who.id, other.id]}, "role": "seer"}
	var case_card := {"kind": "deduction", "conclusion": {"type": "evil", "a": other.id}}
	var unrelated := {"kind": "sighting", "subject": [other.id], "phase": C.NIGHT, "source": "player"}
	var gossip := {"kind": "sighting", "subject": [who.id], "phase": C.NIGHT, "tavern_gossip": true}
	check(Pickers.reacts_to(who, night_seen) and Pickers.reacts_to(who, reading) and Pickers.reacts_to(who, case_card), "the picker offers a night sighting of them, a reading pairing them, and any case")
	check(not Pickers.reacts_to(who, day_seen) and not Pickers.reacts_to(who, unrelated) and not Pickers.reacts_to(who, gossip), "but not a day sighting, a card about someone else, or tavern gossip")
	check(Pickers.reacts_to(who, {"n": 90, "kind": "ward", "subject": [], "text": "ward"}), "and a ward receipt, which has its own effect when shown (Codex on #807)")
	check(not Pickers.reacts_to(who, {"n": 91, "kind": "scorched_sigil", "subject": [], "text": "sigil"}), "but not a held ward's scorched sigil, which the warded one announces (playtest 58715; Michael, Dec 20)")

	scene.queue_free()
	print("Main-view UI: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
