## The Demon learns of an Augur's Hot on it the same night (docs/design/augur_rework.md;
## Michael, Nov 22; Evil.note_augur_hot):
##   - it suspects everyone it shared a building with that morning and afternoon, its teammates
##     aside, a threat of 1.0 shared among them; a public Augur claimant among them takes it all;
##   - the kill choice weighs it (known_threat);
##   - the only one it can be becomes its first target, after the usual reasons to spare someone (Dec 23);
##   - Warm, Cold, and a Hot it didn't cause (a Marked soul's) teach it nothing.
##   godot --headless --path . --script res://tools/test_augur_demon.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const Evil = preload("res://sim/evil.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

## A deal with an Augur `ag` and the Demon at `loc` this morning, with `with` there too and
## everyone else at home; it's the evening of day 2.
func _setup(sd: int, with_n: int):
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(sd, 10)
	var w = g.w
	w.day = 2
	w.phase = C.NIGHT  # the Augur learns at the start of the night (Michael, Dec 7)
	var goods: Array = w.living_good()
	var ag = goods[0]
	ag.role = "augur"
	ag.alignment = "good"
	ag.poisoned = false
	ag.secret_mod = ""
	ag.work_phases = []
	ag.info_log = []
	var d = w.demon()
	var loc: String = C.LOCATIONS.keys()[0]
	for ph in [C.MORNING, C.AFTERNOON]:
		for m in w.npcs:
			m.history[w.time_key(2, ph)] = "home:" + m.home_block
			if m.secret_mod == "marked":
				m.secret_mod = ""
	var others: Array = goods.slice(1, 1 + with_n)
	for m in [ag, d] + others:
		m.history[w.time_key(2, C.MORNING)] = loc
	# Start from no threat records, so what's measured is the Hot's alone.
	for k in d.intel.keys():
		if str(d.intel[k].get("kind", "")) == "threat":
			d.intel.erase(k)
	return {"g": g, "w": w, "ag": ag, "d": d, "others": others, "loc": loc, "base": {}}

func _threat_on(d, id: String) -> float:
	return Evil.intel_threat(d, id)

func _run(s: Dictionary) -> Dictionary:
	C.role_def("augur").run_night_start(s.w, s.ag, Mind)
	var e: Array = s.ag.info_log.filter(func(x): return x.get("role", "") == "augur")
	return e[0] if not e.is_empty() else {}

func _init() -> void:
	_hot_alone()
	_hot_in_crowd()
	_claimant()
	_warm_teaches_nothing()
	_only_one()
	print("Augur and the Demon: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _hot_alone() -> void:
	var s: Dictionary = _setup(5151, 0)
	var e: Dictionary = _run(s)
	_check(str(e.get("data", {}).get("level", "")) == "hot", "the Augur reads Hot with the Demon in its building (%s)" % str(e.get("data", {})))
	_check(_threat_on(s.d, s.ag.id) - float(s.base.get(s.ag.id, 0.0)) > 0.5, "alone with it, the Augur takes the whole threat (%.2f)" % _threat_on(s.d, s.ag.id))
	var kill: String = Evil.choose_kill_target(s.w)
	var think: Array = s.w.dlog.entries.filter(func(x): return x.get("data", {}).has("scores") and x.get("data", {}).has("zag"))
	var parts: Dictionary = think[-1].get("data", {}).get("scores", {}).get(s.ag.id, {}).get("parts", {}) if not think.is_empty() else {}
	_check(parts.has("known_threat") and float(parts["known_threat"]) > 0.5, "the kill choice weighs it as a known threat (%s; chose %s)" % [str(parts.get("known_threat", "none")), kill])

func _hot_in_crowd() -> void:
	var s: Dictionary = _setup(5152, 3)
	_run(s)
	var each: Array = ([s.ag] + s.others).map(func(m): return _threat_on(s.d, m.id))
	_check(each.all(func(t): return is_equal_approx(t, 0.25)), "in a crowd of four, each is suspected a quarter (%s)" % str(each))

func _claimant() -> void:
	var s: Dictionary = _setup(5153, 3)
	Seeds.inject_claim(s.ag, "augur")
	_run(s)
	_check(_threat_on(s.d, s.ag.id) >= 0.99 and s.others.all(func(m): return _threat_on(s.d, m.id) == 0.0), "a public Augur claimant in the crowd takes it all")

func _warm_teaches_nothing() -> void:
	var s: Dictionary = _setup(5154, 1)
	# The Demon elsewhere on the block, not in the building: a Warm.
	var blk: String = C.loc_block(s.loc)
	var near: Array = C.LOCATIONS.keys().filter(func(l): return l != s.loc and C.loc_block(l) == blk)
	if near.is_empty():
		_check(false, "a second place on the block")
		return
	s.d.history[s.w.time_key(2, C.MORNING)] = near[0]
	var e: Dictionary = _run(s)
	_check(str(e.get("data", {}).get("level", "")) != "hot" and _threat_on(s.d, s.ag.id) == 0.0, "a Warm (or Cold) teaches the Demon nothing (%s)" % str(e.get("data", {})))

## A Hot that leaves only one who can be the Augur (Michael, Dec 23: "Yes, first target").
func _only_one() -> void:
	var s: Dictionary = _setup(5151, 0)
	_run(s)
	var w = s.w
	# Someone else is worth far more to kill, and the Demon would never be unpredictable here.
	var juicy = w.living_good().filter(func(m): return m != s.ag and m.id != Evil.EvilFrames.frame(w, "demon"))[0]
	Evil.add_intel(w, s.d, "threat", juicy.id, 3.0, "a far greater threat")
	Seeds.inject_claim(juicy, str(juicy.role))
	w.evil_plan["demon_frame"] = juicy.id if s.ag.id == w.evil_plan["demon_frame"] else w.evil_plan["demon_frame"]
	w.evil_plan["failed"] = []
	_check(Evil.augur_target(w) == s.ag.id and Evil.choose_kill_target(w) == s.ag.id, "alone with the Demon on a Hot day, they're its first target")
	# The usual reasons to spare them come first.
	var frame_was: String = str(w.evil_plan["demon_frame"])
	w.evil_plan["demon_frame"] = s.ag.id
	_check(Evil.augur_target(w) == "", "not while they're its Demon frame")
	w.evil_plan["demon_frame"] = frame_was
	Evil.note_player_offer(w, s.d, "ward", s.ag.id)
	_check(Evil.augur_target(w) == "", "nor on a night it knows the Demonologist will ward them")
	for k in s.d.intel.keys():
		if s.d.intel[k].kind == "player_ward":
			s.d.intel.erase(k)
	# A claim to another gift is taken at its word, even a false one.
	Seeds.inject_claim(s.ag, "dowser", true, "an Augur hiding its gift behind another, to show evil takes a claim at its word")
	_check(Evil.augur_target(w) == "", "nor once they've claimed another gift")
	# In company, one who hasn't claimed another gift among those who have.
	var c: Dictionary = _setup(5152, 3)
	for m in c.others:
		Seeds.inject_claim(m, str(m.role))  # each its own gift
	_run(c)
	_check(str(c.w.evil_plan.get("augur_target", "")) == c.ag.id, "in company, the only one who hasn't claimed another gift")
	var many: Dictionary = _setup(5152, 3)
	_run(many)
	_check(str(many.w.evil_plan.get("augur_target", "")) == "", "with several it could be, nobody")
	# Told to evil in private, a claim singles them out as one before the town does (Codex on #1380).
	var told: Dictionary = _setup(5152, 3)
	_tell(told, told.ag)
	_run(told)
	_check(str(told.w.evil_plan.get("augur_target", "")) == told.ag.id and _threat_on(told.d, told.ag.id) >= 0.99, "in company, one who has told evil they're the Augur")
	# The only suspect lives, and then someone good who wasn't there is known to claim the Augur (Bailiff on #1380).
	var later: Dictionary = _setup(5151, 0)
	_run(later)
	later.w.evil_plan["demon_frame"] = ""  # whoever it had framed is spared for that
	var away = later.w.living_good().filter(func(m): return m != later.ag)[0]
	_check(Evil.augur_target(later.w) == later.ag.id, "(setup) the only suspect")
	Seeds.inject_claim(away, "augur", true, "a good soul bluffing a gift to draw evil off")
	_check(Evil.augur_target(later.w) == "", "once someone who wasn't there claims the Augur, the suspect is no longer the first target")
	# Someone who was there claims it: them.
	many.ag.role = "augur"
	Seeds.inject_claim(many.ag, "augur")
	_check(Evil.augur_target(many.w) == many.ag.id, "with several it could be, the one of them who then claims it")


## `n` tells the Demon in private that it's the Augur.
func _tell(s: Dictionary, n) -> void:
	Evil.add_intel(s.w, s.d, "heard_claim", n.id, 0.0, "told me they're the Augur", {"role": "augur", "teller": n.id, "hearer": s.d.id, "day": s.w.day})
