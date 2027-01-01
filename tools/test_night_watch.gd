## The Night Watch (the Wakeman's rules, Michael, Dec 24; its own since Dec 28): one person seen out on a block, or one who wasn't. What a sound gift
## says, a broken one, a night with nobody out, and that it walks.
##   godot --headless --path . --script res://tools/test_night_watch.gd
extends SceneTree
const Seeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Validity = preload("res://workshop/live_assessment_validity.gd")
const Mind = preload("res://sim/mind.gd")
const Tuning = preload("res://sim/tuning.gd")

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
	s.name = "Night Watch test"
	s.forced = ["nightwatch"]
	return s

## A night's walkers set by hand, `kill` the block the Demon hunted on: who is out is the town's choice, and what's
## tested is what the Night Watch makes of it. [person, block] each.
func _night(w, walks: Array) -> void:
	w.changeling_id = ""
	w.changeling_face = ""
	w.night_walkers = walks.map(func(x): return {"id": x[0].id, "block": x[1], "path": C.route(x[0].home_block, x[1]) if x[0].home_block != x[1] else [x[1]], "why": "test"})

func _reads(w, wm, block: String, times: int) -> Array:
	var out: Array = []
	for i in range(times):
		out.append(C.role_def("nightwatch").generate_reading(w, wm, {"watch_block": block}, Mind))
	return out

func _run() -> void:
	check(ScriptDef.status_of("nightwatch") == "ready" and "nightwatch" in ScriptDef.default_script().town and "nightwatch" in ScriptDef.starter_script().town, "ready, and on both built-in scripts")
	# Saved scripts from before Dec 28: the Wakeman loads as the Night Watch, once where a script had both.
	check(ScriptDef.from_dict({"name": "old", "town": ["seer", "wakeman"]}).town == ["seer", "nightwatch"] and ScriptDef.from_dict({"name": "both", "town": ["wakeman", "seer", "nightwatch"]}).town == ["seer", "nightwatch"], "an old script's Wakeman is the Night Watch now")
	var found: Dictionary = Seeds.search(1, func(g):
		var wm = g.w.living_with_role("nightwatch")
		return {"wm": wm} if wm != null and wm.secret_mod == "" and not wm.gift_broken() and g.w.living_good().size() >= 5 else {}, 10, 1, 60, dealt_from)
	check(not found.is_empty(), "a 10-person town with a sound Night Watch on day 1")
	if found.is_empty():
		_done()
		return
	var w = found.g.w
	var wm = found.wm
	var own: Array = wm.info_log.filter(func(e): return e.get("role", "") == "nightwatch")
	check(own.size() == 1 and own[0]["true"], "a true reading on the first night of a real game: %s" % [own.map(func(e): return e.text)])
	check(own.all(func(e): return str(wm.history.get(w.time_key(int(e.day), 3), "")) == "night:" + str(e.data.block)), "and it was out on that block")
	var rdef = C.role_def("nightwatch")
	var last: Dictionary = own[-1]
	last["shared"] = false
	check(rdef.withholds_night_sightings(wm, int(last.day), Mind) != "" and rdef.withholds_night_sightings(wm, 99, Mind) == "", "it holds back a name it hasn't told, for that night only")
	# Asked where it was, before it shares readings: the block, one refusal, and no name.
	wm.claimed_role = "nightwatch"
	wm.max_tier = 3
	var asked: Dictionary = Mind.answer_night(w, wm, int(last.day))
	var words: Array = asked.lines.map(func(l): return str(l.text))
	check(asked.lines.size() == 2 and words.all(func(t): return not (w.by_id[last.data.who].name in t)), "asked where it was: %s" % [words])
	var good: Array = w.living_good().filter(func(n): return n != wm)
	# What it may tell the town of that night (stand-in review of #1408). Injected: the reading and whether it's told.
	var said: Dictionary = last.data.duplicate()
	var sight := func(who, block: String) -> Dictionary: return {"kind": "saw", "who": who.id, "block": block, "day": int(last.day), "phase": 3, "how": "street"}
	var gate := func(who, block: String) -> int: return rdef.check_public_sighting_pregate(w, wm, sight.call(who, block), Mind)
	last.data = {"block": "docks", "who": good[0].id, "out": false}
	check(gate.call(good[1], "docks") == -1, "while its reading is held back, no sighting from that walk")
	last["shared"] = true
	check(gate.call(good[1], "docks") == 0 and gate.call(good[0], "docks") == -1 and gate.call(good[0], "hill") == 0, "once told, any but one of the person it said it didn't see there")
	check(rdef.override_night_sightings(w, wm, int(last.day), [sight.call(good[0], "docks"), sight.call(good[1], "docks")]).reported.map(func(b): return b.who) == [good[1].id], "nor to the player")
	# And in "when did you last see them?" (game/recent_sightings.gd). Injected: what it saw in the street on that walk.
	var Recent = preload("res://game/recent_sightings.gd")
	var kept_beliefs: Array = wm.beliefs
	var kept_history: Dictionary = wm.history.duplicate()
	wm.beliefs = [sight.call(good[0], "docks"), sight.call(good[1], "docks")]
	wm.history[w.time_key(int(last.day), 3)] = "night:docks"
	var told := func(who) -> int: return Recent._night_candidates(w, wm, who, []).size()
	check(int(last.day) == w.day - 1 and told.call(good[1]) == 1 and told.call(good[0]) == 0, "asked when it last saw someone, it keeps to its own word (%d, %d)" % [told.call(good[1]), told.call(good[0])])
	last["shared"] = false
	check(told.call(good[1]) == 0, "and tells nothing of that walk while its reading is held back")
	wm.beliefs = kept_beliefs
	wm.history = kept_history
	last.data = said
	var demon = w.by_id[w.demon_id]
	var st = w.storyteller
	var frames = load("res://sim/evil_frames.gd")
	st.lean = "neutral"
	# Someone walked past from another block: they don't count where they live unless they were out there.
	_night(w, [[good[0], "docks"]])
	check(_reads(w, wm, "docks", 20).all(func(e): return e.data.out and e.data.who == good[0].id and e["true"]), "with someone out there, it's told of them")
	_night(w, [])
	var quiet: Array = _reads(w, wm, "docks", 20)
	check(quiet.all(func(e): return not e.data.out and e["true"] and not ("nobody" in e.text)), "with nobody out, always someone who wasn't, and never that the block was empty")
	_night(w, [[demon, "docks"], [good[0], "docks"]])
	check(_reads(w, wm, "docks", 20).all(func(e): return e.data.who == demon.id and e.data.out), "it catches an evil out before a good soul")
	# A Changeling out in the watcher's own face is the night's report by itself (test_own_face), so nobody is said not to have been there, whoever wore it.
	var away: String = C.BLOCKS.keys().filter(func(k): return k != demon.home_block)[0]
	_night(w, [[demon, away]])
	w.changeling_id = demon.id   # injected: who wore it doesn't matter, only that it's the watcher's face
	w.changeling_face = wm.id
	st.lean = "evil"
	var others: Array = w.living().filter(func(m): return m != wm and m != demon)
	check(w.night_face_of(demon.id, away) == wm.id and _reads(w, wm, away, 40 * others.size()).all(func(e): return e.data.has("own_face") and not e.data.has("who")), "with only its own face out there, it names nobody at all")
	# On a dark night nobody could be seen, so it may be (the Vindictus). Injected: the dark, which is that Demon's to bring.
	w.dark_nights[w.day] = {"hanged": "", "marked": false}
	var blind: Array = _reads(w, wm, away, 40 * others.size())
	check(blind.all(func(e): return not e.data.out and e["true"]) and blind.any(func(e): return e.data.who == demon.id), "on a dark night it sees nobody, and that walker may be one it didn't see")
	w.dark_nights.erase(w.day)
	st.lean = "neutral"
	var frame: String = frames.frame(w, "demon")
	# Whom it didn't see, with nobody out (Michael, Dec 26). Injected: evil's scapegoat, what the town thinks of them, and the murder's block.
	var minds_were: Dictionary = {}
	for m in w.npcs:
		minds_were[m.id] = m.suspicion.duplicate()
	var plan_was: Dictionary = w.evil_plan.duplicate()
	w.evil_plan["demon_frame"] = ""
	var street := func(k: String) -> Array: return w.living().filter(func(m): return m != wm and m.home_block == k)
	var victim = good.filter(func(m): return street.call(m.home_block).size() >= 2)[0]
	var there: String = victim.home_block
	var far: String = C.BLOCKS.keys().filter(func(k): return k != there and not street.call(k).is_empty())[0]
	w.evil_plan["scapegoat"] = victim.id
	_night(w, [])
	var names := func(block: String) -> Array:
		var out: Array = []
		for e in _reads(w, wm, block, 200):
			if not e.data.who in out:
				out.append(e.data.who)
		out.sort()
		return out
	var ids_of := func(ms: Array) -> Array:
		var out: Array = ms.map(func(m): return m.id)
		out.sort()
		return out
	check(names.call(there) == ids_of.call(street.call(there)), "a frame nobody has taken up counts for nothing: it's anyone who lives there")
	var believe := func(x: float) -> void:
		for m in w.living_good():
			for id in m.suspicion:
				m.suspicion[id] = x if id == victim.id else 0.1
	var count: int = w.living().size()
	var twice: float = 0.2 * (count - 1) / (count - 2)  # twice the town's average, their own share of it included
	believe.call(twice - 0.005)
	check(names.call(there) == ids_of.call(street.call(there)), "nor does one the town only half believes")
	believe.call(twice + 0.005)
	check(names.call(there) == [victim.id], "once the town suspects them, it speaks for them on their own street")
	check(names.call(far) == ids_of.call(street.call(far)), "but not on another, where it would clear them of nothing")
	var kin: Array = street.call(demon.home_block)
	check(demon in kin and demon.id in names.call(demon.home_block) if demon.home_block != there else true, "and it may speak for someone evil who lives there")
	var walker = good.filter(func(m): return m != victim)[0]
	_night(w, [[demon, far], [walker, far]])
	check(_reads(w, wm, far, 20).all(func(e): return e.data.who == demon.id and e.data.out), "seeing someone still comes first")
	_night(w, [[demon, far]])
	w.dark_nights[w.day] = {"hanged": "", "marked": false}   # injected: the Demon passes unseen
	check(names.call(far) == [victim.id], "at the murder it speaks for them wherever they live")
	w.dark_nights.erase(w.day)
	for m in w.npcs:
		m.suspicion = minds_were[m.id]
	w.evil_plan = plan_was
	# Injected: the poison is set by hand, to test the broken reading alone.
	wm.poisoned = true
	st.lean = "evil"
	st.mode = "evil"
	_night(w, [[demon, "docks"], [good[0], "docks"]])
	var all_broken: Array = _reads(w, wm, "docks", 400)
	var broken: Array = all_broken.filter(func(e): return not e["true"])
	var right: Array = all_broken.filter(func(e): return e["true"])
	# 400 answers from this one deal, expected wrong at the Seer's rate; 0.07 is about three times the draw's own spread.
	check(absf(broken.size() / 400.0 - Tuning.Storyteller.SEER_BROKEN_WRONG) < 0.07, "poisoned and leaning evil, it's wrong three times in four (%d of 400), so it can't simply be turned round" % broken.size())
	check(right.all(func(e): return e.data.out) and [demon, good[0]].all(func(m): return right.any(func(e): return e.data.who == m.id)), "the rest of the time it saw someone really out there, either of them: an evil soul isn't picked before a good one")
	check(broken.all(func(e): return (e.data.out and e.data.who == frame) or (not e.data.out and e.data.who == demon.id)), "and leaning evil at the murder, it clears the Demon or sees evil's frame there")
	check(all_broken.all(func(e): return e.data.out or e.data.who != frame), "never clearing that frame")
	# Wrong but not one of evil's (Michael, Dec 29): it didn't see a good person who did walk there. Asked of what it draws from.
	var pals: Array = good.filter(func(m): return m.id != frame)
	_night(w, [[demon, "docks"], [pals[0], "docks"], [pals[1], "docks"], [pals[2], "market"]])
	var false_ones: Array = rdef._options(w, wm, "docks", rdef._faces(w, wm, "docks"), true)
	var suspicions: Dictionary = {}
	for m in w.living_good():
		suspicions[m.id] = m.suspicion.duplicate()
		for x in w.npcs:
			m.suspicion[x.id] = 0.1
	for x in w.npcs.filter(func(x): return x.is_evil()).slice(0, 2) + [pals[1]]:   # injected: whom the town suspects
		for m in w.living_good():
			m.suspicion[x.id] = 0.9
	var rank: Array = st.town_rank(w)
	check(st.is_suspected(rank, pals[1].id) and not st.is_suspected(rank, pals[0].id), "of the two good people who walked there, the town suspects one (injected)")
	check(rdef._denied(w, "docks", false_ones) == [{"who": pals[1].id, "out": false}], "it says it didn't see that one, who'll look like a liar")
	for m in w.living_good():
		m.suspicion[pals[1].id] = 0.1
		m.suspicion[pals[2].id] = 0.9
	check(rdef._denied(w, "docks", false_ones).map(func(o): return o.who) == w.npcs.filter(func(m): return m in [pals[0], pals[1]]).map(func(m): return m.id), "with neither suspected, either of them, and nobody who wasn't there")
	_night(w, [[demon, "docks"]])
	check(rdef._denied(w, "docks", rdef._options(w, wm, "docks", rdef._faces(w, wm, "docks"), true)).is_empty(), "with only evil out there, nobody fits")
	st.lean = "neutral"
	st.mode = "neutral"
	check(_reads(w, wm, "docks", 60).filter(func(e): return not e["true"]).all(func(e): return (e.data.out and e.data.who == frame) or (not e.data.out and e.data.who == demon.id)), "and then a wrong one helps evil, whatever the lean")
	st.lean = "evil"
	st.mode = "evil"
	for m in w.living_good():
		m.suspicion = suspicions[m.id]
	_night(w, [])
	var home: String = good[1].home_block
	right = _reads(w, wm, home, 200).filter(func(e): return e["true"])
	var locals: Array = w.living().filter(func(m): return m != wm and m.id != frame and m.home_block == home).map(func(m): return m.id)
	check(not right.is_empty() and right.all(func(e): return not e.data.out and e.data.who != frame and (locals.is_empty() or e.data.who in locals)), "with nobody out, when it's right it didn't see someone who lives there, and still never clears that frame")
	wm.poisoned = false
	var ids: Array = w.npcs.map(func(p): return p.id)
	var receipt := func(d: Dictionary) -> Dictionary: return {"kind": "info", "source": wm.id, "observed_at": {"day": 1, "phase": "night"}, "content": {"role": "nightwatch", "data": d}}
	check(Validity.reading_valid(receipt.call({"block": "docks", "who": good[0].id, "out": false}), ids, []) and not Validity.reading_valid(receipt.call({"block": "docks", "who": wm.id, "out": true}), ids, []), "its reading is good evidence, about anyone but itself")
	_done()

func _done() -> void:
	print("Night Watch: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
