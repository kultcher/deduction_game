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
		return {"gs": gs} if gs != null and gs.secret_mod == "" and not gs.gift_broken() else {}, 10, Seeds.SEEDS_FROM, 40, dealt_from)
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
	var sound: Array = _reads(w, gs, 300)
	check(sound.all(func(e): return e["true"] and _false_facts(w, e.data).is_empty() and str(e.data.person) != gs.id), "sound, every fact is true (300 readings)")
	var minions: Array = w.npcs.filter(func(m): return m.id in w.initial_minion_ids)
	check(sound.any(func(e): return minions.any(func(m): return m.id == str(e.data.person))), "and the person it names can be a Minion")
	var marked = w.npcs.filter(func(m): return m.secret_mod == "marked" and m != gs)
	if not marked.is_empty():
		var pool: int = Gainsayer.person_pool(w, gs).size()
		var share: float = sound.filter(func(e): return str(e.data.person) == marked[0].id).size() / 300.0
		# Expected about half an ordinary soul's 1/pool share; checked only as below an even share.
		check(share < 1.0 / pool, "a Marked soul is named less often than an even share (%.2f against %.2f)" % [share, 1.0 / pool])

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
	check(evil_lean.all(func(e): return w.by_id[str(e.data.person)].is_evil()), "and the person named is always evil: the Demon or a Minion")
	var live: String = Gainsayer.secret_in(w)
	if live != "delusional":
		check(evil_lean.all(func(e): return not ("secret" in _false_facts(w, e.data))), "the burden fact stays true, when the burden in play isn't Delusional")
	check(evil_lean.all(func(e): return "minion" in _false_facts(w, e.data)), "the Minion fact names a dealt Minion")
	var hard: Array = Gainsayer.dealt_minions(w).filter(func(r): return Gainsayer.hard_to_confirm(r) > 0.0)
	if not hard.is_empty():
		check(evil_lean.all(func(e): return str(e.data.minion) in hard), "preferring one that's hard to confirm (%s)" % [hard])
	gs.poisoned = false
	st.mode = "auto"
	st.lean = "neutral"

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
		check(bluffs.all(func(b): return str(b.entry.data.secret) != live), "with the Ill-Omened on the script, its burden fact is always true too")
	check(bluffs.any(func(b): return str(b.entry.data.person) == w.demon_id), "it can clear the Demon")
	if frame != "":
		check(bluffs.all(func(b): return str(b.entry.data.person) != frame), "but never evil's Demon frame")

	# The script editor (Michael, Dec 24).
	var warn := "The Gainsayer doesn't have any valid targets for one or more of its readings."
	var ok_script = dealt_from()
	check(not (warn in ok_script.check().warnings), "no warning on a script with Minions and burdens to spare")
	var thin = dealt_from()
	thin.secrets = ["marked"]
	check(warn in thin.check().warnings, "a warning when the script lists one burden")
	var few = dealt_from()
	few.minions = few.minions.slice(0, C.SETUPS[10].minions)
	check(warn in few.check().warnings, "and when it lists no more Minions than a town deals")
	_done()

func _done() -> void:
	print("Gainsayer: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
