## "This case" (Michael, Dec 6): an NPC's vibe check on the case. How the hangings have gone
## by their reckoning, whom they most suspect and most trust, and how they feel about you.
##   godot --headless --path . --script res://tools/test_this_case.gd
extends SceneTree

const Mind = preload("res://sim/mind.gd")
const MD = preload("res://sim/mind_dialogue.gd")
const C = preload("res://sim/content.gd")
const Speech = preload("res://tools/speech.gd")
const Game = preload("res://game/game.gd")
const Evil = preload("res://sim/evil.gd")
const Fixtures = preload("res://tools/fixture_seeds.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	call_deferred("_run")

func _case(w, n) -> Array:
	n.pressed_today = 0   # no question fatigue, which can refresh the Workshop
	return _said(MD.answer_case(w, n))

## The town hangs p on `day` (the record taking stock reads), or takes it back.
func _hang(p, day: int) -> void:
	p.alive = false
	p.death_cause = "executed"
	p.death_day = day

func _unhang(p) -> void:
	p.alive = true
	p.death_cause = ""
	p.death_day = -1

func _said(r: Dictionary) -> Array:
	return r["lines"].map(func(l): return Speech.said(l))

func _run() -> void:
	# A ten-person deal with two evil and four good who can speak (Codex on #810: found, not named).
	var found: Dictionary = Fixtures.search_deal(func(cand):
		var lv: Array = cand.w.living()
		var ok: bool = lv.filter(func(x): return x.is_evil()).size() >= 2 and lv.filter(func(x): return not x.is_evil() and not x.silenced).size() >= 4
		return {"ok": true} if ok else {}, 10)
	if found.is_empty():
		check(false, "a deal with two evil and four speaking good")
		quit(1)
		return
	var g = found["g"]
	g.log_dir = "user://test_logs"
	var w = g.w
	var good: Array = w.living().filter(func(x): return not x.is_evil() and not x.silenced)
	var n = good[0]
	var other = w.living().filter(func(x): return x != n)[0]

	# As a command: one question, four things said.
	g.state = "talk"
	g.talk_with = n
	g.questions_left = 3
	g.free_repeats = 0
	g.command("ask case")
	var spoken: Array = g.last_events.filter(func(e): return e["k"] == "speech" and e.get("speaker", "") == n.id).map(func(e): return Speech.said(e))
	check(spoken.size() == 4 and g.questions_left == 2, "'ask case' answers in four lines and costs a question (%s)" % str(spoken))
	check(not spoken.is_empty() and spoken[0].begins_with("No one's gone to the gallows yet"), "before any hanging, they can't say how it's going")

	# The hangings, by what they think of the hanged: tallied as taking stock reads them
	# (sim/taking_stock.gd, Dec 17), from their suspicion of each person the town hanged.
	_hang(other, 1)
	n.suspicion[other.id] = 0.9
	var said: Array = _case(w, n)
	check(said[0] == "I believe we've hanged the right ones so far.", "sure the hanged was evil: going well")
	check(said[1].begins_with("By my count"), "then their count of the evil hanged (%s)" % said[1])
	n.suspicion[other.id] = 0.1
	check(_case(w, n)[0] == "I fear we've hanged nothing but innocents.", "sure they were innocent: going badly")
	n.suspicion[other.id] = 0.4
	check(_case(w, n)[0] == "I can't yet say whether we've hanged the right ones.", "in between: unsure")
	var second = w.living().filter(func(x): return x != n and x != other)[0]
	_hang(second, 2)
	n.suspicion[other.id] = 0.9
	n.suspicion[second.id] = 0.1
	check(_case(w, n)[0] == "Some we hanged were wicked, I think, and some weren't.", "one right, one wrong: mixed")
	n.suspicion[second.id] = 0.4
	check(_case(w, n)[0] == "I can't yet say whether we've hanged the right ones.", "one right, one unsure: unsure")
	n.suspicion[other.id] = 0.2
	check(_case(w, n)[0] == "I fear at least one we hanged was innocent.", "one wrong, one unsure: doubtful")
	_unhang(second)
	other.death_cause = "martyr"
	check(_case(w, n)[0].begins_with("No one's gone to the gallows yet"), "a Martyr's death isn't a hanging the town chose")
	_unhang(other)

	# Whom they suspect and trust, of the living, from beliefs set here.
	for o in w.living():
		n.suspicion[o.id] = 0.1
	var target = w.living().filter(func(x): return x != n)[1]
	n.suspicion[target.id] = 0.95
	var friend = w.living().filter(func(x): return x != n and x != target)[2]
	for o in w.living():
		n.npc_trust[o.id] = 0.5
	n.npc_trust[friend.id] = 0.9
	var lines: Array = _said(MD.answer_case(w, n))
	check(lines[1] == "If I had to name one, it'd be %s." % target.name, "they name their top suspect (%s)" % lines[1])
	check(lines[2] == "%s I'd trust before anyone." % friend.name, "and whom they trust most (%s)" % lines[2])
	target.alive = false
	lines = _said(MD.answer_case(w, n))
	check(lines[1] != "If I had to name one, it'd be %s." % target.name, "never the dead (%s)" % lines[1])
	target.alive = true
	for id in n.suspicion.keys():
		n.suspicion[id] = 0.1
	for o in w.living():
		n.npc_trust[o.id] = 0.5
	lines = _said(MD.answer_case(w, n))
	check(lines[1] == "No one stands out to me yet." and lines[2] == "I can't say I'd vouch for anyone yet.", "no strong feeling either way says so")

	# An Unrequited under the spell keeps its doubts of the beloved to itself (Michael, Nov 29;
	# Codex on #810).
	n.suspicion[target.id] = 0.95
	n.secret_mod = "unrequited"
	n.beloved = target.id
	lines = _case(w, n)
	check(not lines[1].contains(target.name), "an Unrequited won't name its beloved as its suspect (%s)" % lines[1])
	n.secret_mod = ""
	n.beloved = ""
	n.suspicion[target.id] = 0.1

	# How they feel about you.
	var bands := {0.1: "As for you, I'd keep my distance.", 0.4: "As for you, I haven't made up my mind.",
		0.6: "As for you, you've given me no cause for complaint.", 0.9: "As for you, I'm glad you're looking into this."}
	for t in bands:
		n.trust = t
		n.pressed_today = 0
		check(_said(MD.answer_case(w, n))[3] == bands[t], "trust %.1f: %s" % [t, bands[t]])

	# An evil speaker never names a teammate as its worst suspect.
	var ev = w.living().filter(func(x): return x.is_evil())
	if ev.size() >= 2:
		var e0 = ev[0]
		var mate = ev[1]
		w.evil_plan["scapegoat"] = ""
		Mind.shadow_eval(w, e0, func(sh): return true)
		if e0.shadow != null:
			for o in w.living():
				e0.shadow.suspicion[o.id] = 0.1
			e0.shadow.suspicion[mate.id] = 0.99
		lines = _said(MD.answer_case(w, e0))
		check(not lines[1].contains(mate.name), "an evil speaker covers its teammate (%s)" % lines[1])
		w.evil_plan["scapegoat"] = n.id
		lines = _said(MD.answer_case(w, e0))
		check(lines[1] == "If I had to name one, it'd be %s." % n.name, "and points at the scapegoat when there is one (%s)" % lines[1])
	else:
		check(false, "the deal has two evil players to test with")

	# The button, at the top of "Ask about others…".
	var scene = load("res://ui/main.tscn").instantiate()
	scene.show_script_at_start = false
	scene.pacing_enabled = false
	root.add_child(scene)
	for i in 4:
		await process_frame
	var sg = scene.g
	var talker = sg.w.living().filter(func(x): return not x.silenced)[0]
	sg.state = "talk"
	sg.talk_with = talker
	sg.questions_left = 3
	var anchor := Button.new()
	scene.add_child(anchor)
	preload("res://ui/main_pickers.gd").ask_about(scene, anchor)
	for i in 2:
		await process_frame
	var labels: Array = scene.popup.find_children("*", "Button", true, false).map(func(b): return b.text).filter(func(t): return t != "✕ Close")
	check(not labels.is_empty() and labels[0] == preload("res://ui/main_pickers.gd").THIS_CASE, "\"This case\" heads the Ask about others column (%s)" % str(labels.slice(0, 3)))
	scene.popup.hide()
	scene.queue_free()
	print("This case: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
