## The Gainsayer (experimental; Michael, Dec 24; docs/roles/gainsayer.md): a Minion and a burden that aren't in play,
## and a person who isn't the Demon. What a sound gift says, a broken one under a neutral and an evil lean, evil's
## bluff, and the script editor's warning.
##   godot --headless --path . --script res://tools/test_gainsayer.gd
extends SceneTree
const Seeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Mind = preload("res://sim/mind.gd")
const Tuning = preload("res://sim/tuning.gd")
const Gainsayer = preload("res://sim/roles/gainsayer.gd")
const EvilFrames = preload("res://sim/evil_frames.gd")
const Evil = preload("res://sim/evil.gd")
const FabricationCheck = preload("res://sim/fabrication_check.gd")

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
	s.name = "Gainsayer test"
	s.town = s.town.map(func(r): return "gainsayer" if r == "surveyor" else r)
	s.forced = ["gainsayer"]
	return s

## `times` readings as on the first night. Injected: the day is set back to the first night, since the gift reads
## only then, and the game is searched to its day-1 meeting so the town is fully dealt and seated.
func _reads(w, gs, times: int) -> Array:
	var kept: int = w.day
	w.day = 0
	var out: Array = []
	for i in range(times):
		out.append(C.role_def("gainsayer").generate_reading(w, gs, {}, Mind))
	w.day = kept
	return out

## Which of a reading's facts are false, against the deal.
func _false_facts(w, d: Dictionary) -> Array:
	var out: Array = []
	if str(d.minion) != "" and str(d.minion) in Gainsayer.dealt_minions(w):
		out.append("minion")
	if str(d.secret) != "" and str(d.secret) == Gainsayer.secret_in(w):
		out.append("secret")
	if str(d.person) == w.demon_id:
		out.append("person")
	return out

func _run() -> void:
	check(ScriptDef.status_of("gainsayer") == "experimental" and not ("gainsayer" in ScriptDef.default_script().town), "experimental, and not on the Default script")
	check("gainsayer" in C.START_ROLES and "gainsayer" in C.HINT_PACKAGES["affairs"].roles and not ("gainsayer" in C.HINT_PACKAGES["official"].roles), "a start-knowledge gift, of the town's affairs")
	var found: Dictionary = Seeds.search(1, func(g):
		var gs = g.w.living_with_role("gainsayer")
		return {"gs": gs} if gs != null and gs.secret_mod == "" and not gs.gift_broken() and not Gainsayer.holding(gs) else {}, 10, Seeds.SEEDS_FROM, 40, dealt_from)
	check(not found.is_empty(), "a 10-person town with a sound Gainsayer on day 1")
	if found.is_empty():
		_done()
		return
	var w = found.g.w
	var gs = found.gs
	var own: Array = gs.info_log.filter(func(e): return e.get("role", "") == "gainsayer")
	check(own.size() == 1 and own[0]["true"] and _false_facts(w, own[0].data).is_empty(), "one true reading on the first night of a real game: %s" % [own.map(func(e): return e.text)])
	check(own.size() == 1 and str(own[0].data.person) != gs.id and own[0].data.minion != "" and own[0].data.secret != "", "naming all three facts, and never itself")

	var st = w.storyteller
	st.lean = "neutral"
	# Holding back is its own check below: here it tells all three at once (the keeping-back draw set by hand).
	w.decision_draw_override = func(_d, _p, _w, topic, _t, _e, draw, _n): return 1.0 if topic == "gainsayer_hold_back" else draw
	var sound: Array = _reads(w, gs, 300)
	check(sound.all(func(e): return e["true"] and _false_facts(w, e.data).is_empty() and str(e.data.person) != gs.id), "sound, every fact is true (300 readings)")
	var minions: Array = w.npcs.filter(func(m): return m.id in w.initial_minion_ids)
	check(sound.any(func(e): return minions.any(func(m): return m.id == str(e.data.person))), "and the person it names can be a Minion")
	var marked = w.npcs.filter(func(m): return m.secret_mod == "marked" and m != gs)
	if not marked.is_empty():
		var pool: int = Gainsayer.person_pool(w, gs, null).size() + 1
		var share: float = sound.filter(func(e): return str(e.data.person) == marked[0].id).size() / 300.0
		# Named only when the Mark doesn't register as the Demon: about a third of an even share (Quill, Dec 24).
		check(share < 0.7 / pool, "a Marked soul is named less often than an even share (%.2f against %.2f)" % [share, 1.0 / pool])

	# Injected: the poison is set by hand, to test the broken reading alone.
	gs.poisoned = true
	st.lean = "neutral"
	var frame: String = EvilFrames.frame(w, "demon")
	var neutral: Array = _reads(w, gs, 400)
	for fact in ["minion", "secret", "person"]:
		var rate: float = neutral.filter(func(e): return fact in _false_facts(w, e.data)).size() / 400.0
		# 400 readings of one deal, each fact expected false at the Seer's rate; 0.07 is about three times the draw's spread.
		check(absf(rate - Tuning.Storyteller.SEER_BROKEN_WRONG) < 0.07, "poisoned, neutral: the %s fact is false %.2f of the time" % [fact, rate])
	check(neutral.all(func(e): return e["true"] == _false_facts(w, e.data).is_empty()), "a reading is marked true only when every fact is")
	if frame != "" and frame != w.demon_id:
		check(neutral.all(func(e): return str(e.data.person) != frame), "a broken reading never clears evil's Demon frame")

	st.lean = "evil"
	st.mode = "evil"
	var evil_lean: Array = _reads(w, gs, 300)
	check(evil_lean.all(func(e): var k: int = _false_facts(w, e.data).size(); return k >= 1 and k <= 2), "poisoned, leaning evil: always one or two lies, never none or three")
	# 300 readings of one deal; "about one time in four" (Michael, Dec 24), only where the other facts leave room for a truth.
	var good_named: float = evil_lean.filter(func(e): return not w.by_id[str(e.data.person)].is_evil()).size() / 300.0
	check(good_named > 0.1 and good_named < 0.35, "the person named is a good soul about one time in four (%.2f), otherwise the Demon or a Minion" % good_named)
	if frame != "":
		check(evil_lean.all(func(e): return str(e.data.person) != frame), "never evil's Demon frame")
	var live: String = Gainsayer.secret_in(w)
	# Spiteful follows the lean 65% of the time, like Balanced (Quill, adopted Dec 24), so neither fact always goes one way.
	var secret_false: float = evil_lean.filter(func(e): return "secret" in _false_facts(w, e.data)).size() / 300.0
	var minion_false: float = evil_lean.filter(func(e): return "minion" in _false_facts(w, e.data)).size() / 300.0
	if live != "delusional":
		check(secret_false > 0.1 and secret_false < 0.4, "Spiteful: the burden fact is usually true, not always (false %.2f)" % secret_false)
	check(minion_false > 0.8 and minion_false < 1.0, "and the Minion fact usually names a dealt Minion, not always (%.2f)" % minion_false)
	var hard: Array = Gainsayer.dealt_minions(w).filter(func(r): return Gainsayer.hard_to_confirm(r) > 0.0)
	if not hard.is_empty() and hard.size() < Gainsayer.dealt_minions(w).size():
		var named_false: Array = evil_lean.filter(func(e): return "minion" in _false_facts(w, e.data))
		check(named_false.all(func(e): return str(e.data.minion) in hard), "preferring one that's hard to confirm (%s)" % [hard])

	# Friendly (Quill, adopted Dec 24): broken, no lean, each fact wrong three times in four, and a false Minion fact
	# picks one likely to show itself first.
	st.lean = "good"
	st.mode = "good"
	var friendly_broken: Array = _reads(w, gs, 300)
	var fb_rate: float = friendly_broken.filter(func(e): return "person" in _false_facts(w, e.data)).size() / 300.0
	check(absf(fb_rate - Tuning.Storyteller.SEER_BROKEN_WRONG) < 0.08, "Friendly, broken: the person fact is false %.2f of the time" % fb_rate)
	var shows: Array = Gainsayer.dealt_minions(w).filter(func(r): return r in ["changeling", "scion"])
	if not shows.is_empty() and shows.size() < Gainsayer.dealt_minions(w).size():
		var fm: Array = friendly_broken.filter(func(e): return "minion" in _false_facts(w, e.data))
		var fm_share: float = fm.filter(func(e): return str(e.data.minion) in shows).size() / maxf(1.0, fm.size())
		check(fm_share > float(shows.size()) / Gainsayer.dealt_minions(w).size(), "and falsely rules out the Changeling or the Scion more often than an even share (%.2f)" % fm_share)
	gs.poisoned = false
	# Friendly, sound: weighted draws, never a certainty.
	var friendly: Array = _reads(w, gs, 300)
	check(friendly.all(func(e): return e["true"]), "Friendly, sound: every fact still true")
	var good_share: float = friendly.filter(func(e): return not w.by_id[str(e.data.person)].is_evil()).size() / 300.0
	var even_good: float = float(Gainsayer.person_pool(w, gs, null).filter(func(m): return not m.is_evil()).size()) / Gainsayer.person_pool(w, gs, null).size()
	check(good_share > even_good and good_share < 1.0, "clearing a good soul more often than an even share (%.2f against %.2f), never always" % [good_share, even_good])
	st.mode = "auto"
	st.lean = "neutral"

	# Holding back (Michael, Dec 24). The keeping-back draw set by hand.
	w.decision_draw_override = func(_d, _p, _w, topic, _t, _e, draw, _n): return 0.0 if topic == "gainsayer_hold_back" else draw
	var held_read: Dictionary = _reads(w, gs, 1)[0]
	check(Gainsayer.holding(gs) and str(held_read.data.secret) == "" and "third thing" in held_read.text, "it can keep the burden back, and says it's keeping something: %s" % held_read.text)
	var kept: String = str(gs.dialogue_memory[Gainsayer.HELD].secret)
	check(kept in Gainsayer.secrets_out(w), "what it keeps is still true")
	check(Gainsayer.release_reason(w, gs) == "" or w.living().size() <= 4, "with no reason yet, it keeps it")
	# Injected: someone's public claim of that burden, the reason under test.
	var claimant = w.living_good().filter(func(m): return m != gs)[0]
	w.burden_claims[kept + ":public"] = [claimant.id]
	var why: String = Gainsayer.release_reason(w, gs)
	check(why != "", "someone claiming that burden is a reason to tell it (%s)" % why)
	var before: int = gs.info_log.size()
	Gainsayer.release_held(w, gs, why)
	w.burden_claims.erase(kept + ":public")
	var late: Dictionary = gs.info_log[-1] if gs.info_log.size() > before else {}
	check(not Gainsayer.holding(gs) and late.get("late", false) and str(late.data.secret) == kept and late["true"] and int(late.day) == 0, "told, it's a reading of its own from the first night: %s" % late.get("text", ""))
	gs.info_log.pop_back()
	# What it's worth to the Demon while the town knows it keeps something (Beadle, adopted Dec 24).
	# Injected: its claim (its real gift) and a told two-fact reading.
	Seeds.inject_claim(gs, "gainsayer")
	var told: Dictionary = gs.info_log.filter(func(e): return e.get("role", "") == "gainsayer")[0]
	var was_shared: bool = bool(told.get("shared", false))
	told["shared"] = true
	var demon = w.by_id[w.demon_id]
	var spent: Dictionary = Evil.kill_parts(w, demon, gs, false)
	gs.dialogue_memory[Gainsayer.HELD] = {"secret": kept, "true": true}
	var keeps: Dictionary = Evil.kill_parts(w, demon, gs, false)
	gs.dialogue_memory.erase(Gainsayer.HELD)
	told["shared"] = was_shared
	check(float(spent.get("info_claim", 0.0)) == 0.0 and spent.has("gift_spent"), "all told, it's spent to the Demon: %s" % [spent])
	check(absf(float(keeps.get("info_claim", 0.0)) - 0.5 * Evil.public_claim_value("seer", 0)) < 1e-9 and not keeps.has("gift_spent"), "keeping one back, it's worth half a claimed Seer: %s" % [keeps])
	# Evil can tell a reading that cleared its own Demon was false (and so takes its reader for Delusional).
	check(FabricationCheck.believed_true(w, {"role": "gainsayer", "data": {"minion": "", "secret": "", "person": w.demon_id}}) == 0, "evil knows a reading clearing its Demon is false")
	check(FabricationCheck.believed_true(w, told) == 1, "and takes a true one as true")
	w.decision_draw_override = func(_d, _p, _w, topic, _t, _e, draw, _n): return 1.0 if topic == "gainsayer_hold_back" else draw

	# Evil's bluff, as made on the first night. Injected: the day, as above.
	var liar = w.living().filter(func(m): return m.is_evil() and m.id != w.demon_id)[0]
	var kept_day: int = w.day
	w.day = 0
	var bluffs: Array = []
	for i in range(200):
		bluffs.append(C.role_def("gainsayer").generate_bluff_reading(w, liar, {}, "", null, []))
	w.day = kept_day
	check(bluffs.all(func(b): return not b.is_empty() and b.why != ""), "evil can bluff it, every lie with its reason")
	check(bluffs.all(func(b): return not (str(b.entry.data.minion) in Gainsayer.dealt_minions(w))), "its Minion fact is always true: evil knows what's dealt")
	if "ill_omened" in w.case_script.secrets:
		if live == "ill_omened":
			check(bluffs.all(func(b): return str(b.entry.data.secret) != live), "with the Ill-Omened in play, its burden fact is always true too")
		else:
			# "Nobody is Ill-Omened" about half the time (Michael, Dec 25), counting the bluffs that kept the burden back out.
			var named: Array = bluffs.filter(func(b): return str(b.entry.data.secret) != "")
			var omen: float = named.filter(func(b): return str(b.entry.data.secret) == "ill_omened").size() / maxf(1.0, named.size())
			check(omen > 0.38 and omen < 0.62, "with the Ill-Omened on the script but not in play, it says so about half the time (%.2f)" % omen)
			check(named.any(func(b): return str(b.entry.data.secret) == live), "and otherwise guesses, now and then wrongly")
	check(bluffs.any(func(b): return str(b.entry.data.person) == w.demon_id), "it can clear the Demon")
	var bluff_good: float = bluffs.filter(func(b): return not w.by_id[str(b.entry.data.person)].is_evil()).size() / 200.0
	check(bluff_good > 0.5, "but mostly names a good soul (%.2f)" % bluff_good)
	if frame != "":
		check(bluffs.all(func(b): return str(b.entry.data.person) != frame), "but never evil's Demon frame")

	# The script editor (Herald's wording, approved by Michael, Dec 24).
	var gs_warn := func(sc): return sc.check().warnings.filter(func(t): return str(t).begins_with("The Gainsayer"))
	check(gs_warn.call(dealt_from()).is_empty(), "no warning on a script with minions and burdens to spare")
	var thin = dealt_from()
	thin.secrets = ["marked"]
	check(gs_warn.call(thin) == ["The Gainsayer learns a burden that isn't in play, but every burden on this script would be dealt. Add another."], "a burden warning when the script lists one burden")
	var few = dealt_from()
	few.minions = few.minions.slice(0, C.SETUPS[10].minions)
	check(gs_warn.call(few) == ["The Gainsayer learns a minion that isn't in play, but a 10-person town would deal every minion on this script. Add another."], "and a minion warning when a 10-person town would deal every minion")
	_done()

func _done() -> void:
	print("Gainsayer: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
