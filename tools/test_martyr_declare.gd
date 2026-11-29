## The Martyr's public declaration (docs/design/martyr_rework.md; sim/martyr_declare.gd):
##   - a good Martyr that trusts the condemned and believes them good enough declares; if they're
##     good and its gift is whole, it hangs in their place, both proven good;
##   - never for a hanging it voted yes on, nor while silenced;
##   - poisoned, it fails: the condemned hangs and it says they were evil or its gift failed;
##   - evil bluffs it on a good condemned, once for the team, never on a teammate;
##   - the bar falls as the town shrinks.
##   godot --headless --path . --script res://tools/test_martyr_declare.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const MartyrDeclare = preload("res://sim/martyr_declare.gd")
const Evil = preload("res://sim/evil.gd")
const Mind = preload("res://sim/mind.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

## A deal with a good Martyr `m` sure of the good `c`, who is on the block at the meeting's end.
func _setup(sd: int) -> Dictionary:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(sd, 10)
	var w = g.w
	w.day = 2
	w.phase = C.EVENING
	var goods: Array = w.living_good()
	var m = goods[0]
	var c = goods[1]
	for x in w.npcs:
		if x.role == "martyr" and x != m:
			x.role = "clerk"
	m.role = "martyr"
	m.alignment = "good"
	m.poisoned = false
	m.secret_mod = ""
	m.gift_used = false
	m.silenced = false
	c.secret_mod = ""
	m.npc_trust[c.id] = 0.9
	m.suspicion[c.id] = 0.05
	w.open_meeting()
	w.meeting["block"] = c.id
	w.meeting["results"] = [{"nominee": c.id, "by": "", "yes": [], "no": [m.id]}]
	return {"g": g, "w": w, "m": m, "c": c}

func _init() -> void:
	_saves_good()
	_voted_yes()
	_poisoned_fails()
	_evil_condemned()
	_evil_bluff()
	_bluffer_drops_old_cover()
	_bar_falls()
	print("Martyr declaration: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _saves_good() -> void:
	var s: Dictionary = _setup(7001)
	var w = s.w
	var hanged: String = w.end_meeting()
	var decl: Dictionary = w.meeting.get("martyr_declared", {})
	_check(str(decl.get("by", "")) == s.m.id and bool(decl.get("saved", false)), "a good Martyr sure of a good condemned declares, and it works")
	_check(not s.m.alive and s.c.alive and w.meeting.has("martyr"), "the Martyr hangs in their place; the condemned lives")
	_check(w.public_log.any(func(e): return str(e.get("kind", "")) == "martyr_declared" and s.m.id in e.get("subjects", []) and bool(e.get("data", {}).get("saved", false))), "it posts martyr_declared {saved: true}")
	_check(s.m.claim_public and s.m.claimed_role == "martyr", "the declaration is its public claim")

func _voted_yes() -> void:
	var s: Dictionary = _setup(7002)
	var w = s.w
	w.meeting["results"] = [{"nominee": s.c.id, "by": "", "yes": [s.m.id], "no": []}]
	w.end_meeting()
	_check(w.meeting.get("martyr_declared", {}).get("by", "") != s.m.id and not s.c.alive, "never for a hanging it voted yes on")

func _poisoned_fails() -> void:
	var s: Dictionary = _setup(7003)
	var w = s.w
	s.m.poisoned = true
	w.end_meeting()
	var decl: Dictionary = w.meeting.get("martyr_declared", {})
	_check(str(decl.get("by", "")) == s.m.id and not bool(decl.get("saved", true)) and not s.c.alive and s.m.alive, "poisoned, it declares and fails: the condemned hangs")
	_check(w.meeting.has("martyr_failed") and s.m.info_log.any(func(e): return e.get("role", "") == "martyr" and bool(e.get("data", {}).get("evil", false)) and e.get("shared", false)), "and it tells the town they were evil, or its gift failed")

func _evil_condemned() -> void:
	var s: Dictionary = _setup(7004)
	var w = s.w
	var ev = w.living().filter(func(x): return x.is_evil())[0]
	s.m.npc_trust[ev.id] = 0.9
	s.m.suspicion[ev.id] = 0.05
	w.meeting["block"] = ev.id
	w.meeting["results"] = [{"nominee": ev.id, "by": "", "yes": [], "no": [s.m.id]}]
	w.end_meeting()
	_check(not ev.alive and s.m.alive and w.meeting.has("martyr_failed"), "declaring for an evil condemned does nothing: they hang")

func _evil_bluff() -> void:
	var tries := 0
	var bluffed := 0
	var never_mate := true
	var once := true
	for sd in range(7100, 7300):
		var s: Dictionary = _setup(sd)
		var w = s.w
		s.m.npc_trust[s.c.id] = 0.1  # the real Martyr won't declare
		# Only deals where some evil NPC could declare: alive, speaking, and not claimed as another gift.
		var eligible: bool = w.evil_team().any(func(e): return e.alive and not e.silenced and not (e.claim_public and e.claimed_role != "martyr"))
		var hanged: String = w.end_meeting()
		if not eligible:
			continue
		tries += 1
		var decl: Dictionary = w.meeting.get("martyr_declared", {})
		if not decl.is_empty():
			bluffed += 1
			var by = w.by_id[str(decl["by"])]
			once = once and by.is_evil() and not bool(decl.get("saved", true)) and w.evil_plan.get("martyr_bluffed", false)
		# A teammate on the block: never (checked on the first 40).
		if sd >= 7140:
			continue
		var s2: Dictionary = _setup(sd)
		var w2 = s2.w
		var team: Array = w2.living().filter(func(x): return x.is_evil())
		if team.size() >= 2:
			w2.meeting["block"] = team[0].id
			w2.meeting["results"] = [{"nominee": team[0].id, "by": "", "yes": [], "no": []}]
			s2.m.npc_trust[team[0].id] = 0.1
			w2.end_meeting()
			never_mate = never_mate and w2.meeting.get("martyr_declared", {}).is_empty()
	var p: float = float(bluffed) / maxf(1.0, float(tries))
	print("evil bluffs a declaration on a good condemned: %d of %d (%.2f)" % [bluffed, tries, p])
	_check(tries >= 150 and absf(p - float(Tuning.Roles.MARTYR.bluff_chance)) < 0.08 and once, "evil bluffs on a good condemned about bluff_chance of the time; nothing happens")
	_check(never_mate, "evil never declares for a teammate")

func _bar_falls() -> void:
	var s: Dictionary = _setup(7005)
	var w = s.w
	var full: float = MartyrDeclare.sure_bar(w, s.c)
	var killed := 0
	for x in w.living():
		if x != s.m and x != s.c and w.living().size() > 4:
			x.alive = false
	var late: float = MartyrDeclare.sure_bar(w, s.c)
	_check(is_equal_approx(full, float(Tuning.Roles.MARTYR.sure_start)) and is_equal_approx(late, float(Tuning.Roles.MARTYR.sure_end)), "the bar falls from sure_start to sure_end as the town shrinks to four (%.2f, %.2f)" % [full, late])

## A bluffer switching its untold cover to the Martyr doesn't volunteer the old cover's readings
## (Codex on #641).
func _bluffer_drops_old_cover() -> void:
	var cases := 0
	var shadows := 0
	var ok := true
	for sd in range(7100, 7300):
		var s: Dictionary = _setup(sd)
		var w = s.w
		s.m.npc_trust[s.c.id] = 0.1
		var ev: Array = w.evil_team().filter(func(e): return e.alive and not e.claim_public)
		if ev.is_empty():
			continue
		var e0 = ev[0]
		w.evil_plan["bluffs"][e0.id] = "seer"
		e0.info_log.append({"day": 1, "role": "seer", "fake": true, "shared": false, "true": false, "data": {"pair": [s.c.id, s.m.id], "yes": true}, "text": "an old Seer bluff"})
		# And one still held back, due out at the next pass (Codex on #641, second finding).
		e0.held_fakes.append({"until": w.day, "entry": {"day": w.day, "role": "seer", "fake": true, "shared": false, "true": false, "data": {"pair": [s.c.id, s.m.id], "yes": false}, "text": "a held-back Seer bluff"}})
		# Its shadow (what its good self would believe) takes the Seer bluff as its own reading.
		Mind.update_from_own_info(w)
		var had_shadow: bool = e0.shadow != null and e0.shadow.info_log.any(func(x): return x.get("role", "") == "seer")
		w.end_meeting()
		var decl: Dictionary = w.meeting.get("martyr_declared", {})
		if str(decl.get("by", "")) != e0.id:
			continue
		cases += 1
		Evil.make_fake_info(w)
		var old: Array = e0.info_log.filter(func(x): return x.get("role", "") == "seer")
		ok = ok and old.all(func(x): return not x.get("shared", false) and x.get("disowned", false)) and not decl.get("facts", []).any(func(f): return str(f.get("role", "")) == "seer")
		ok = ok and not e0.held_fakes.any(func(h): return str(h.get("entry", {}).get("role", "")) == "seer")
		# Its shadow is now a Martyr's, without the Seer bluff's evidence (Codex on #641, third).
		if had_shadow:
			shadows += 1
			ok = ok and e0.shadow.role == "martyr" and not e0.shadow.info_log.any(func(x): return x.get("role", "") == "seer")
	_check(cases >= 5 and shadows >= 5 and ok, "a bluffer's old cover's untold readings aren't volunteered with the declaration, and its shadow drops them (%d cases, %d with a shadow)" % [cases, shadows])

