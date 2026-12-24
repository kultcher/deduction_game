## The Wakeman (experimental; Michael, Dec 24): one person seen out on a block, or one who wasn't. What a sound gift
## says, a broken one, a night with nobody out, and that it walks.
##   godot --headless --path . --script res://tools/test_wakeman.gd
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
	s.name = "Wakeman test"
	s.town = s.town.map(func(r): return "wakeman" if r == "nightwatch" else r)
	s.forced = ["wakeman"]
	return s

## A night's walkers set by hand, `kill` the block the Demon hunted on: who is out is the town's choice, and what's
## tested is what the Wakeman makes of it. [person, block] each.
func _night(w, walks: Array) -> void:
	w.changeling_id = ""
	w.changeling_face = ""
	w.night_walkers = walks.map(func(x): return {"id": x[0].id, "block": x[1], "path": C.route(x[0].home_block, x[1]) if x[0].home_block != x[1] else [x[1]], "why": "test"})

func _reads(w, wm, block: String, times: int) -> Array:
	var out: Array = []
	for i in range(times):
		out.append(C.role_def("wakeman").generate_reading(w, wm, {"wake_block": block}, Mind))
	return out

func _run() -> void:
	check(ScriptDef.status_of("wakeman") == "experimental" and not ("wakeman" in ScriptDef.default_script().town), "experimental, and not on the Default script")
	var found: Dictionary = Seeds.search(1, func(g):
		var wm = g.w.living_with_role("wakeman")
		return {"wm": wm} if wm != null and wm.secret_mod == "" and not wm.gift_broken() and g.w.living_good().size() >= 5 else {}, 10, 1, 60, dealt_from)
	check(not found.is_empty(), "a 10-person town with a sound Wakeman on day 1")
	if found.is_empty():
		_done()
		return
	var w = found.g.w
	var wm = found.wm
	var own: Array = wm.info_log.filter(func(e): return e.get("role", "") == "wakeman")
	check(own.size() == 1 and own[0]["true"], "a true reading on the first night of a real game: %s" % [own.map(func(e): return e.text)])
	check(own.all(func(e): return str(wm.history.get(w.time_key(int(e.day), 3), "")) == "night:" + str(e.data.block)), "and it was out on that block")
	var rdef = C.role_def("wakeman")
	var last: Dictionary = own[-1]
	last["shared"] = false
	check(rdef.withholds_night_sightings(wm, int(last.day), Mind) != "" and rdef.withholds_night_sightings(wm, 99, Mind) == "", "it holds back a name it hasn't told, for that night only")
	# Asked where it was, before it shares readings: the block, one refusal, and no name.
	wm.claimed_role = "wakeman"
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
	# A Changeling out in the Wakeman's own face: that face isn't told of here, but it did walk (stand-in review of #1408).
	var away: String = C.BLOCKS.keys().filter(func(k): return k != demon.home_block)[0]
	_night(w, [[demon, away]])
	w.changeling_id = demon.id   # injected: who wore it doesn't matter, only that it's the Wakeman's face
	w.changeling_face = wm.id
	st.lean = "evil"
	var others: Array = w.living().filter(func(m): return m != wm and m != demon)
	check(w.night_face_of(demon.id, away) == wm.id and _reads(w, wm, away, 40 * others.size()).all(func(e): return not e.data.out and e.data.who != demon.id), "a walker in its own face is never one it \"didn't see\"")
	# On a dark night nobody could be seen, so it may be (the Vindictus). Injected: the dark, which is that Demon's to bring.
	w.dark_nights[w.day] = {"hanged": "", "marked": false}
	var blind: Array = _reads(w, wm, away, 40 * others.size())
	check(blind.all(func(e): return not e.data.out and e["true"]) and blind.any(func(e): return e.data.who == demon.id), "on a dark night it sees nobody, and that walker may be one it didn't see")
	w.dark_nights.erase(w.day)
	st.lean = "neutral"
	var frame: String = frames.frame(w, "demon")
	if frame != "" and frame != wm.id:
		_night(w, [])
		check(_reads(w, wm, w.by_id[frame].home_block, 20).all(func(e): return e.data.who == frame or frames.is_frame(w, e.data.who) or e.data.who == str(w.evil_plan.get("scapegoat", ""))), "with nobody out, it speaks for someone evil has been framing")
	# Injected: the poison is set by hand, to test the broken reading alone.
	wm.poisoned = true
	st.lean = "evil"
	st.mode = "evil"
	_night(w, [[demon, "docks"], [good[0], "docks"]])
	var all_broken: Array = _reads(w, wm, "docks", 400)
	var broken: Array = all_broken.filter(func(e): return not e["true"])
	var useless: Array = all_broken.filter(func(e): return e["true"])
	# 400 answers from this one deal, expected wrong at the Seer's rate; 0.07 is about three times the draw's own spread.
	check(absf(broken.size() / 400.0 - Tuning.Storyteller.SEER_BROKEN_WRONG) < 0.07, "poisoned and leaning evil, it's wrong three times in four (%d of 400), so it can't simply be turned round" % broken.size())
	var ST = load("res://sim/storyteller.gd")
	var rank: Array = ST.town_rank(w)
	var expected := func(e) -> bool:   # what the town already assumes: a trusted good soul, not one who walks or evil frames
		var m = w.by_id[e.data.who]
		return not e.data.out and ST.is_trusted(rank, m.id) and not m.is_evil() and not frames.is_frame(w, m.id) and not (m.claim_public and C.ROLES.get(m.claimed_role, {}).get("night_walk", false))
	check(not useless.is_empty() and useless.all(expected), "the rest of the time, it didn't see someone the town already trusts: %s" % [useless.map(func(e): return e.data.who).reduce(func(a, x): return a if x in a else a + [x], [])])
	check(broken.all(func(e): return (e.data.out and e.data.who == frame) or (not e.data.out and e.data.who == demon.id)), "and leaning evil at the murder, it clears the Demon or sees evil's frame there")
	check(all_broken.all(func(e): return e.data.out or e.data.who != frame), "never clearing that frame")
	# Nobody the town trusts who'd be thought at home: the least telling true answer. Injected: every trusted soul claims a night walk.
	var kept_claims: Array = w.npcs.map(func(m): return [m, m.claimed_role, m.claim_public])
	for m in w.living():
		if ST.is_trusted(rank, m.id):
			m.claimed_role = "lamplighter"
			m.claim_public = true
	useless = _reads(w, wm, "docks", 100).filter(func(e): return e["true"])
	check(not useless.is_empty() and useless.all(func(e): return not e.data.out and not w.by_id[e.data.who].is_evil() and ST.is_trusted(rank, e.data.who)), "with nobody like that, still a trusted soul it didn't see, before one the town doubts")
	for k in kept_claims:
		k[0].claimed_role = k[1]
		k[0].claim_public = k[2]
	wm.poisoned = false
	var ids: Array = w.npcs.map(func(p): return p.id)
	var receipt := func(d: Dictionary) -> Dictionary: return {"kind": "info", "source": wm.id, "observed_at": {"day": 1, "phase": "night"}, "content": {"role": "wakeman", "data": d}}
	check(Validity.reading_valid(receipt.call({"block": "docks", "who": good[0].id, "out": false}), ids, []) and not Validity.reading_valid(receipt.call({"block": "docks", "who": wm.id, "out": true}), ids, []), "its reading is good evidence, about anyone but itself")
	_done()

func _done() -> void:
	print("Wakeman: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
