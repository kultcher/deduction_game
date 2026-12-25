## The execution and the night's reveal (Michael, Nov 22; ui/pacing/): the beats each builds
## from the world, in Michael's words, and the overlay's flow: a click lands or moves on, a
## Continue waits, Skip ends it, reduced motion halves the pauses. Presentation only.
##   godot --headless --path . --script res://tools/test_pacing.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Game = preload("res://game/game.gd")
const PacingPlans = preload("res://ui/pacing/pacing_plans.gd")
const PacingOverlay = preload("res://ui/pacing/pacing_overlay.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	call_deferred("_run")

func _types(beats: Array) -> Array:
	return beats.map(func(b): return str(b.type))

func _texts(beats: Array) -> Array:
	return beats.filter(func(b): return b.type == "headline").map(func(b): return str(b.text))

func _run() -> void:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(692, 10)
	var w = g.w
	var a = w.npcs[0]
	var b = w.npcs[1]
	var c = w.npcs[2]
	var rng_before = w.rng.state

	# The execution.
	var ex: Array = PacingPlans.execution(w, a.id)
	check(_types(ex) == ["fade", "portrait", "headline", "beat", "mark", "beat", "headline", "continue"], "a hanging: fade, portrait, headline, beat, the mark, beat, headline, Continue")
	check((PacingPlans.EXEC_ABOVE % PacingPlans._named(w, a.id)) in _texts(ex) and PacingPlans.EXEC_BELOW in _texts(ex), "in Michael's words, the name in its colour")
	check(PacingPlans.execution(w, "").is_empty(), "no hanging, no sequence")
	# Playtest 58715: a hanging that wins the case doesn't say evil still lurks. The game ends with
	# exactly this state when the Demon's host is hanged (world_meeting._finish); it's set directly
	# here because the plan only reads it, and it's put back at once.
	w.game_over = true
	w.winner = "good"
	var won: Array = PacingPlans.execution(w, a.id)
	w.game_over = false
	w.winner = ""
	check(PacingPlans.EXEC_WON_BELOW in _texts(won) and not PacingPlans.EXEC_BELOW in _texts(won), "a winning hanging says the town is saved, not that evil still lurks")
	check(won.any(func(x): return x.get("won", false)), "and marks its line, so no toll rings under it")
	var mt: Array = PacingPlans.execution(w, b.id, {"martyr": a.id, "saved": b.id})
	check(mt.filter(func(x): return x.type == "portrait")[0].id == a.id and (PacingPlans.MARTYR_ABOVE % [PacingPlans._named(w, a.id), PacingPlans._named(w, b.id)]) in _texts(mt), "a Martyr: their own portrait, dying in the saved one's place")

	# The night.
	var alive: Array = w.npcs.map(func(n): return n.id)
	a.death_cause = "demon"
	w.deaths_last_night = [a.id]
	var one: Array = PacingPlans.night(w, "You kept watch.", alive)
	check(_types(one).slice(0, 4) == ["fade", "panel", "continue", "clear"], "the night's result first, held for Continue")
	var wheels: Array = one.filter(func(x): return x.type == "wheel")
	check(wheels.size() == 1 and wheels[0].victim == a.id and wheels[0].kill and wheels[0].people.size() == alive.size(), "one kill, one wheel of everyone alive, landing on the victim")
	check(PacingPlans.NIGHT_HEAD in _texts(one) and (PacingPlans.KILL_BELOW % PacingPlans._named(w, a.id)) in _texts(one), "the red lead and the grim end, in Michael's words")
	b.death_cause = "demon"
	w.deaths_last_night = [a.id, b.id]
	var two: Array = PacingPlans.night(w, "", alive)
	var w2: Array = two.filter(func(x): return x.type == "wheel")
	check(w2.size() == 2 and w2[1].people.size() == alive.size() - 1 and not w2[1].people.any(func(p): return p.id == a.id), "two kills: a second wheel without the first victim")
	check(PacingPlans.AGAIN in _texts(two) and not "panel" in _types(two), "...and the fiend was not finished; no result panel when the night said nothing")
	c.death_cause = "maniac"
	w.deaths_last_night = [c.id]
	var quiet: Array = PacingPlans.night(w, "", alive)
	var qw: Array = quiet.filter(func(x): return x.type == "wheel")
	check(qw.size() == 1 and not qw[0].kill and PacingPlans.QUIET_BELOW in _texts(quiet), "no Demon kill: a harmless wheel, in blue words")
	# A quiet night that isn't the player's ward lands on no one: the pitchfork collapses, so it
	# never points at whoever a Warden saved (Michael, Dec 21; playtest 73956).
	check(qw[0].collapse and qw[0].victim == "" and not qw[0].warded, "a quiet night without your ward lands on no one: the pitchfork collapses")
	w.deaths_last_night = []
	var warded: Array = PacingPlans.night(w, "", alive, b.id)
	var ww: Dictionary = warded.filter(func(x): return x.type == "wheel")[0]
	check(ww.victim == b.id and ww.warded and not ww.collapse, "a ward that held: the wheel lands on the warded door and bounces off it")
	var wtexts: String = " ".join(PackedStringArray(_texts(warded)))
	check(w.by_id[b.id].name in wtexts and "chalked sigil" in wtexts and not (PacingPlans.QUIET_BELOW in _texts(warded)),
		"and says so: your sigil held at their door, not 'mettle or miracle' (Michael, Nov 29)")
	check(PacingPlans.QUIET_BELOW in _texts(quiet), "a save you can't know of keeps 'mettle or miracle'")
	check(w.rng.state == rng_before, "building the beats moves no RNG")

	# The overlay's flow.
	var host = Control.new()
	host.size = Vector2(1280, 720)
	root.add_child(host)
	var ended: Array = []
	var o = PacingOverlay.open(host, w, PacingPlans.execution(w, a.id), false, func(): ended.append(true))
	check(o.index == 0 and o.get_node_or_null("Skip") != null, "it opens on the first beat, with Skip")
	var guard := 0
	while o.index < ex.size() - 1 and guard < 50:
		o.click()
		o._process(0.01)
		guard += 1
	check(o._waiting and o.get_node("Continue").visible, "clicking through reaches the Continue")
	check(o.get_node("Above").text.contains(a.name) and o.get_node("Below").text.contains("evil still lurks"), "both headlines are up")
	o.click()
	check(ended == [true], "Continue at the end closes it and says so")
	await process_frame
	var o2 = PacingOverlay.open(host, w, PacingPlans.night(w, "", alive), true, func(): ended.append(true))
	check(o2.reduced_motion and is_equal_approx(o2._secs(1.0), 0.5), "reduced motion halves the pauses (small call)")
	o2.finish()
	check(ended.size() == 2, "Skip or Esc ends the whole sequence")
	await process_frame
	# Codex on #537: a real click on the night's result panel moves on (the panel doesn't eat it).
	var o3 = PacingOverlay.open(host, w, PacingPlans.night(w, "You kept watch.", alive), false, func(): ended.append(true))
	var g3 := 0
	while not o3._waiting and g3 < 200:
		o3._process(0.1)
		g3 += 1
	await process_frame
	var panel: Control = o3.find_child("NightResult", true, false)
	var panel_ignores: bool = panel != null and panel.mouse_filter == Control.MOUSE_FILTER_IGNORE
	var at_panel: int = o3.index
	var click_ev = InputEventMouseButton.new()
	click_ev.button_index = MOUSE_BUTTON_LEFT
	click_ev.pressed = true
	click_ev.position = panel.get_global_rect().get_center() if panel != null else Vector2.ZERO
	root.push_input(click_ev, true)
	await process_frame
	check(panel_ignores and o3.index > at_panel, "a click on the result panel goes on")
	o3.finish()
	await process_frame
	check(host.get_child_count() == 0, "and the overlay is gone")
	# Codex on #537: a kill that ends the game brings no dawn, but it still plays (then the reveal).
	var scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	root.add_child(scene)
	await process_frame
	var g2 = Game.new()
	g2.detailed_logging = false
	g2.new_case(692, 10)
	scene.g = g2
	var v = g2.w.npcs[4]
	v.alive = false
	v.death_cause = "demon"
	g2.w.deaths_last_night = [v.id]
	g2.w.game_over = true
	var final_plan: Array = scene._pacing_plan([{"k": "narration", "text": "You sleep."}, {"k": "headline", "kind": "ending", "text": "Defeat"}])
	check(final_plan.any(func(x): return x.type == "wheel" and x.victim == v.id and x.kill), "a game-ending kill still gets its wheel, though no dawn comes")
	check(scene._pacing_plan([{"k": "headline", "kind": "phase", "text": "Afternoon"}]).is_empty(), "an ordinary phase change plays nothing")
	# Codex on #537: a spent ward that saved nobody doesn't decide the landing; a save does.
	v.death_cause = ""
	v.alive = true
	g2.w.deaths_last_night = []
	g2.w.game_over = false
	g2.w.day = 3
	var warded_id: String = g2.w.npcs[6].id
	g2.ward_log[2] = warded_id
	g2.w.ward_saves = []
	var dawn: Array = [{"k": "headline", "kind": "dawn", "text": "Day 3 Dawns"}]
	g2.remove_meta("paced")
	var spent: Array = scene._pacing_plan(dawn).filter(func(x): return x.type == "wheel")
	check(spent.size() == 1 and spent[0].collapse and spent[0].victim == "", "a ward that saved nobody: the wheel lands on no one, like any quiet night")
	check(scene._pacing_plan(dawn).is_empty(), "the same night doesn't play twice (look repeats the morning's header)")
	g2.remove_meta("paced")
	g2.w.ward_saves = [{"night": 2, "target": warded_id}]
	var saved: Array = scene._pacing_plan(dawn).filter(func(x): return x.type == "wheel")
	check(saved.size() == 1 and saved[0].victim == warded_id and not saved[0].collapse, "a ward that held: the wheel lands on that door")
	# Codex on #537: the condemned's last words finish on the courtroom stage before it opens.
	var stage = scene.meeting_view.stage
	stage.queue.append({"speaker": v.id, "name": v.name, "text": "Remember me kindly.", "expression": "", "log": {}})
	scene._open_pacing_when_settled(PacingPlans.execution(g2.w, v.id), [])
	await process_frame
	check(scene.get_node_or_null("Pacing") == null, "while last words are still on the stage, the hanging waits")
	stage.queue.clear()
	scene.meeting_view.settled.emit()
	await process_frame
	check(scene.get_node_or_null("Pacing") != null, "and it plays once the stage has settled")
	check(is_zero_approx(scene.headlines.modulate.a), "headlines already showing are hidden while it plays (Codex on #537)")
	scene.get_node("Pacing").finish()
	await process_frame
	check(is_equal_approx(scene.headlines.modulate.a, 1.0), "and come back when it ends")
	scene.queue_free()
	print("Pacing: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
