<<<<<<<< HEAD:tools/test_night_watch_bluff.gd
## Evil and the Night Watch (the Night Watch's rules, Michael, Dec 24): its made-up reports, the night story that goes with them, and
## how anyone it says it saw takes it.
##   godot --headless --path . --script res://tools/test_night_watch_bluff.gd
========
## Evil and the Night Watch (Michael, Dec 24 and 28): its made-up reports, the night story that goes with them, and
## how anyone it says it saw takes it.
##   godot --headless --path . --script res://tools/test_nightwatch_bluff.gd
>>>>>>>> origin/claude/quill-night-watch:tools/test_nightwatch_bluff.gd
extends SceneTree
const Seeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Evil = preload("res://sim/evil.gd")
const EvilFrames = preload("res://sim/evil_frames.gd")
const FakeTruth = preload("res://sim/fake_truth.gd")
const Gifts = preload("res://sim/gifts.gd")
const Mind = preload("res://sim/mind.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

static func dealt_from():
	var s = ScriptDef.default_script()
	s.name = "Night Watch bluff test"
	s.forced_bluffs = ["nightwatch"]
	return s

## Decides the two draws a made-up report turns on: whether it was at the murder block, and whether it covers its Demon.
func _draws(w, at_kill: bool, covers: bool) -> void:
	w.evil_plan["watch_split"] = {}
	w.decision_draw_override = func(_day, _phase, _actor, kind, _t, _r, draw, _i):
		return (0.0 if at_kill else 1.0) if kind == "watch_bluff_at_kill" else ((0.0 if covers else 1.0) if kind == "nightwatch_covers" else draw)

func _run() -> void:
	# A town after its second night, with a kill, a living evil soul bluffing the Night Watch who isn't the Demon, and both frames.
	var find := func(want_demon: bool): return func(g):
		var w = g.w
		var who = null
		for m in w.evil_team():
			if m.alive and str(w.evil_plan.get("bluffs", {}).get(m.id, "")) == "nightwatch" and (m.id == w.demon_id) == want_demon:
				who = m
		var mf: String = EvilFrames.frame(w, "minion")
		var df: String = EvilFrames.frame(w, "demon")
		if who == null or mf == "" or df == "" or mf == df or Evil.strike_block(w, w.day - 1) == "":
			return {}
		# The Demon frame open to a plant: not braked, nor just after denying one.
		# Asked as of the night just gone, when the reports are made.
		w.day -= 1
		var open: bool = EvilFrames.plant_target(w) == df and not Evil.plant_cooling(w, df, w.day + 1)
		w.day += 1
		if not open:
			return {}
		return {"who": who, "mf": w.by_id[mf], "df": w.by_id[df]}
	var found: Dictionary = Seeds.search(3, find.call(true), 10, 1, 60, dealt_from)
	check(not found.is_empty(), "a town after a kill, its Demon bluffing the Night Watch")
	if found.is_empty():
		_done()
		return
	var w = found.g.w
	var d = found.who
	var rdef = C.role_def("nightwatch")
	var night: int = w.day - 1
	var own: Dictionary = Evil._own_fake_reading(d, night, "nightwatch")
	check(not own.is_empty() and own.data.has("who") and own.data.has("out"), "it has a report for last night (%s)" % str(own.get("text", "")))
	if own.is_empty():
		_done()
		return
	w.day = night   # reports are made for the night just gone
	var kill: String = Evil.strike_block(w, night)
	var mate = w.evil_team().filter(func(m): return m.alive and m != d)[0]
	_draws(w, true, true)
	var e: Dictionary = rdef.generate_bluff_reading(w, mate, w.evil_plan, found.mf.id, null, []).entry
	check(e.data == {"block": kill, "who": d.id, "out": false}, "at the murder, covering: it didn't see its Demon (%s)" % e.text)
	_draws(w, true, false)
	e = rdef.generate_bluff_reading(w, mate, w.evil_plan, found.mf.id, null, []).entry
	check(e.data == {"block": kill, "who": found.df.id, "out": true}, "at the murder: it saw the Demon frame (%s)" % e.text)
	_draws(w, true, true)
	e = rdef.generate_bluff_reading(w, d, w.evil_plan, found.mf.id, null, []).entry
	check(e.data.who != d.id, "the Demon never vouches for itself")
	_draws(w, false, false)
	e = rdef.generate_bluff_reading(w, mate, w.evil_plan, found.mf.id, null, []).entry
	check(e.data == {"block": found.mf.home_block, "who": found.mf.id, "out": true}, "elsewhere: evil's frame, out on their own block (%s)" % e.text)
	var none: Dictionary = rdef.generate_bluff_reading(w, mate, w.evil_plan, "", null, [])
	check(not none.is_empty() and not w.by_id[none.entry.data.who].is_evil() and not (not none.entry.data.out and EvilFrames.is_frame(w, none.entry.data.who)),
		"with nobody to frame: somebody good, and no frame spoken for (%s)" % str(none.get("entry", {}).get("text", "")))
	var alts: Array = rdef.bluff_alternatives(w, mate, w.evil_plan, found.mf.id, null, e)
	check(not alts.is_empty() and alts.all(func(a): return a.entry.data.block == e.data.block and a.entry.data != e.data), "its other reports come from the same walk")
	w.decision_draw_override = Callable()
	var no_df: Dictionary = {"role": "nightwatch", "day": night, "data": {"block": kill, "who": found.df.id, "out": false}}
	check(EvilFrames.clears_demon_frame(w, no_df), "not seeing the Demon frame at the murder clears it, so evil won't say so")
	var relayed: Dictionary = {"role": "medium", "day": night + 1, "data": {"dead": d.id, "item": {"type": "reading", "entry": no_df.duplicate(true)}}}
	check(EvilFrames.clears_demon_frame(w, relayed), "nor pass it on for the dead")
	no_df.data.block = C.BLOCKS.keys().filter(func(b): return b != kill)[0]
	check(not EvilFrames.clears_demon_frame(w, no_df), "not seeing it elsewhere doesn't")
	w.day = night + 1

	# The night story.
	d.claim_public = true   # injected: claimed before the town, as it would once asked for its gift
	d.claimed_role = "nightwatch"
<<<<<<<< HEAD:tools/test_night_watch_bluff.gd
	check(rdef.uses_night_duty_alibi(w, d, night, false), "asked where it was, it was on its round")
========
	check(rdef.uses_night_duty_alibi(w, d, night, false), "asked where it was, it was on its watch")
>>>>>>>> origin/claude/quill-night-watch:tools/test_nightwatch_bluff.gd
	var alibi: Dictionary = rdef.night_duty_alibi(w, d, night, false, d.home_block, Mind, C.block_name)
	check(str(alibi.fact.block) == str(own.data.block), "on the block its report names")
	var told: Dictionary = {"kind": "saw", "who": own.data.who, "block": own.data.block, "day": night, "phase": C.NIGHT}
	own["shared"] = false   # injected: put back as untold, whatever the played days did with it
	d.told_readings = 0
	d.dialogue_memory.erase("told_player_readings")
	check(rdef.check_public_sighting_pregate(w, d, told, Mind) == -1, "no sighting of that night before the report is told")
	own["shared"] = true
	check(rdef.check_public_sighting_pregate(w, d, told, Mind) == (1 if own.data.out else -1), "after it, only the one it reported")
	check(Evil.told_walks(w, d).get(night, "") == str(own.data.block), "evil's others know where it says it walked")
	own["shared"] = false

	# Whom it names.
	var seen: Dictionary = {"role": "nightwatch", "day": night, "data": {"block": kill, "who": found.df.id, "out": true}}
	var unseen: Dictionary = {"role": "nightwatch", "day": night, "data": {"block": kill, "who": found.df.id, "out": false}}
	check(Gifts.seen_out(seen) == [found.df.id] and Gifts.seen_out(unseen).is_empty() and Gifts.subjects(unseen) == [found.df.id], "seen out counts as a sighting of them; not seen doesn't")
	# Someone home that night, named as out by it, knows it for a lie.
	var LieGuilt = load("res://sim/lie_guilt.gd")
	var homes: Array = w.living_good().filter(func(m): return str(m.history.get(w.time_key(night, C.NIGHT), "")).begins_with("home") and not m.summoned_nights.has(night))
	check(not homes.is_empty(), "somebody good was home that night")
	if not homes.is_empty():
		var h = homes[0]
		var lie: float = LieGuilt.guilt(w, h, d.id, {"kind": "nightwatch", "night": night, "block": kill})
		check(lie > 0.0, "named as out, %s takes it for a lie (%.2f)" % [h.name, lie])
	var walkers: Array = w.night_walkers
	w.night_walkers = [{"id": found.df.id, "block": kill, "path": [kill], "why": "test"}]   # set by hand: one walker, to judge both answers
	check(bool(FakeTruth.judge(w, "nightwatch", seen.data, d.id, night).get("truth", false)) and not bool(FakeTruth.judge(w, "nightwatch", unseen.data, d.id, night).get("truth", true)), "the sweep's truth counter judges it")
	_dark(w, d, mate, found, night, kill, seen, unseen)
	w.night_walkers = walkers
	_done()

## A night evil knows was dark, nobody could be seen out (the Vindictus): it says it saw no one, whatever the draws.
## Injected: the darkness, on a deal with another Demon; the rest is as the game dealt it.
func _dark(w, d, mate, found: Dictionary, night: int, kill: String, seen: Dictionary, unseen: Dictionary) -> void:
	var rdef = C.role_def("nightwatch")
	var late := func() -> Dictionary: return rdef.fake_medium_reading(w, d, mate, found.mf.id, found.mf, w.demon(), [], Callable(), {"role": "nightwatch", "day": night}, false)
	var alts := func() -> Array:
		return rdef.bluff_alternatives(w, mate, w.evil_plan, found.mf.id, null, {"role": "nightwatch", "day": night, "data": {"block": found.mf.home_block, "who": d.id, "out": false}})
	check(not late.call().is_empty() and alts.call().any(func(a): return a.entry.data.out), "on another night it could make up a sighting, its own or a dead Night Watch's")
	w.dark_nights[night] = {"hanged": mate.id, "marked": false}
	check(late.call().is_empty() and not alts.call().is_empty() and alts.call().all(func(a): return not a.entry.data.out), "on a dark night neither, by day too")
	check(not bool(FakeTruth.judge(w, "nightwatch", seen.data, d.id, night).get("truth", true)) and bool(FakeTruth.judge(w, "nightwatch", unseen.data, d.id, night).get("truth", false)), "and the truth counter takes nobody as seen, though one walked")
	w.day = night
	var made: Array = []
	for at_kill in [true, false]:
		_draws(w, at_kill, false)
		for s in [found.mf.id, ""]:
			made.append(rdef.generate_bluff_reading(w, mate, w.evil_plan, s, null, []).entry)
	check(made.all(func(m): return not m.data.out and not w.by_id[m.data.who].is_evil() and not EvilFrames.is_frame(w, m.data.who)), "its reports are of someone good it didn't see (%s)" % str(made.map(func(m): return m.text)))
	_draws(w, true, true)
	check(rdef.generate_bluff_reading(w, mate, w.evil_plan, found.mf.id, null, []).entry.data == {"block": kill, "who": d.id, "out": false}, "or cover its Demon at the murder")
	w.dark_nights[night].marked = true
	_draws(w, false, false)
	check(rdef.generate_bluff_reading(w, mate, w.evil_plan, found.mf.id, null, []).entry.data.out, "one a Marked soul's hanging brought it isn't told of, and says what it would")
	w.dark_nights.erase(night)
	w.decision_draw_override = Callable()
	w.day = night + 1

func _done() -> void:
	print("Night Watch bluff: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
