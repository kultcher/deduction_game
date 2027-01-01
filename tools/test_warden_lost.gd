## A Warden whose guarded person is killed keeps it to itself at first, then owns up: to one friend it trusts, or to the town once nominated or
## hard pressed (Michael, Dec 31; docs/roles/warden.md row 2). Evil's says the victim was the one it guarded 1 night in 30 (Michael, Jan 1).
## A failed guard is rare (0 of 73 nights counted), so the death is made here on a real deal: the Warden's gift is broken, its door is
## written down, and World._kill does the killing, as it would on a night it was poisoned.
extends SceneTree
const Seeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const MM = preload("res://sim/mind_meeting.gd")
const Social = preload("res://sim/social.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks: int = 0
var fails: int = 0
var WD = C.role_def("warden")

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_real()
	_town()
	_defence()
	_evil()
	print("Warden lost: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## A dealt town on the day after night 2, when `v` was killed. {g, w, n: the Warden (or evil bluffing one), v, friend}
func _deal(evil: bool) -> Dictionary:
	var f: Dictionary = Seeds.search_deal(func(g):
		var w = g.w
		var real: Array = w.npcs.filter(func(m): return m.role == "warden" and not m.is_evil() and m.secret_mod == "")
		if evil:
			return {"n": w.evil_team().filter(func(m): return m.id != w.demon_id)[0]} if w.npcs.all(func(m): return m.role != "warden") and w.evil_team().size() > 1 else {}
		return {} if real.is_empty() else {"n": real[0]}, 10)
	check(not f.is_empty(), "a deal with %s (setup only)" % ("a Minion to bluff the Warden" if evil else "a real Warden"))
	var w = f.g.w
	var others: Array = w.living_good().filter(func(m): return m != f.n)
	var v = others[0]
	w.day = 2
	w.phase = C.NIGHT
	if evil:
		w.evil_plan["bluffs"][f.n.id] = "warden"
		f.n.history[w.time_key(2, C.NIGHT)] = "home:" + f.n.home_block
	else:
		f.n.poisoned = true
		f.n.warden_log["2"] = v.id
		f.n.history[w.time_key(2, C.NIGHT)] = "night:" + v.home_block
	w._kill(v)
	w.day = 3
	w.phase = C.MORNING
	return {"g": f.g, "w": w, "n": f.n, "v": v, "friend": others[1], "other": others[2]}

func _heard(l, n, v) -> bool:
	return l.ledger.values().any(func(e): return str(e.get("meta", {}).get("workshop_card", {}).get("content", {}).get("guard_claim", "")) == v.id and str(e.get("meta", {}).get("workshop_teller", "")) == n.id)

func _told(n) -> String:
	return str(n.dialogue_memory.get("loss_confided", ""))

func _real() -> void:
	var s: Dictionary = _deal(false)
	s.n.npc_trust[s.friend.id] = Tuning.Roles.WARDEN_TELL_TRUST + 0.1
	s.n.npc_trust[s.other.id] = Tuning.Roles.WARDEN_TELL_TRUST + 0.1
	WD.maybe_own_up(s.w, s.n, s.friend)
	check(_told(s.n) == "", "the day after, it keeps quiet, even to a friend")
	s.w.day = 4
	s.n.npc_trust[s.friend.id] = Tuning.Roles.WARDEN_TELL_TRUST - 0.1
	WD.maybe_own_up(s.w, s.n, s.friend)
	check(_told(s.n) == "", "it doesn't own up to someone it doesn't trust")
	s.n.npc_trust[s.friend.id] = Tuning.Roles.WARDEN_TELL_TRUST + 0.1
	s.n.protect_lock = true
	WD.maybe_own_up(s.w, s.n, s.friend)
	check(_told(s.n) == "", "nor having promised to tell the Demonologist first")
	s.n.protect_lock = false
	Social.converse(s.w, s.n, s.friend, "morning")
	check(_told(s.n) == s.friend.id and _heard(s.friend, s.n, s.v), "the day after that, talking with a friend, it owns up")
	check(str(s.friend.known_claims.get(s.n.id, {}).get("role", "")) == "warden", "and the friend knows it for the Warden")
	check(not _heard(s.other, s.n, s.v), "nobody else hears")
	Social.converse(s.w, s.n, s.other, "morning")
	check(_told(s.n) == s.friend.id and not _heard(s.other, s.n, s.v), "it owns up to one person in all")

func _town() -> void:
	var s: Dictionary = _deal(false)
	s.w.day = 4
	s.w.meeting = {"nominated": []}
	s.n.pressure = 0.0
	var lines: Array = []
	var facts: Array = []
	MM._go_public(s.w, s.n, lines, facts)
	check(s.n.claim_public and not facts.any(func(f): return str(f.get("guard_claim", "")) == s.v.id), "coming out unpressed, it says nothing of it")
	s.w.meeting["nominated"] = [s.n.id]
	lines = []
	facts = []
	MM._go_public(s.w, s.n, lines, facts)
	check(facts.any(func(f): return str(f.get("guard_claim", "")) == s.v.id and bool(f.get("public", false)) and not f.get("save_claim", false)), "nominated, it owns up to the town")
	check(lines.any(func(l): return s.v.name in str(l.get("text", ""))) and _heard(s.other, s.n, s.v), "in words, and the town takes it in")
	check(lines.any(func(l): return "I guarded %s on the second night" % s.v.name in str(l.get("text", ""))), "naming the night as people say it")
	lines = []
	facts = []
	MM._go_public(s.w, s.n, lines, facts)
	check(not facts.any(func(f): return str(f.get("guard_claim", "")) == s.v.id), "once")

## Already out when it's nominated, it says so in its defence, before the vote (Codex on #1801).
func _defence() -> void:
	for evil in [false, true]:
		var s: Dictionary = _deal(evil)
		s.w.day = 4
		s.w.meeting = {"nominated": [], "results": [], "pending": {}}
		s.n.pressure = 0.0
		if evil:
			s.w.decision_draw_override = func(_d, _p, _n, topic, _t, _e, draw, _s2): return 0.0 if topic == "warden_lost_door" else draw
		MM._go_public(s.w, s.n, [], [])
		var df: Dictionary = Mind.defend_self(s.w, s.n, s.friend.id)
		var at: int = df.lines.find_custom(func(l): return "I guarded %s" % s.v.name in str(l.get("text", "")))
		check(s.n.claim_public and at >= 0 and _heard(s.other, s.n, s.v), "%s already out owns up as it defends itself" % ("evil" if evil else "a Warden"))
		check(not Mind.defend_self(s.w, s.n, s.friend.id).lines.any(func(l): return "I guarded %s" % s.v.name in str(l.get("text", ""))), "and only once")

func _evil() -> void:
	for yes in [true, false]:
		var s: Dictionary = _deal(true)
		s.w.day = 4
		s.w.decision_draw_override = func(_d, _p, _n, topic, _t, _e, draw, _s2): return (0.0 if yes else 0.99) if topic == "warden_lost_door" else draw
		s.n.npc_trust[s.friend.id] = 0.9
		WD.maybe_own_up(s.w, s.n, s.friend)
		if yes:
			check(WD.warden_door(s.w, s.n, 2) == s.v.id and _heard(s.friend, s.n, s.v), "evil that says so owns up to a friend as a real one would")
			check(s.w.dlog.entries.any(func(e): return str(e.get("actor", "")) == s.n.id and e["data"].get("use", "") == "warden_lost_door" and e["data"].get("lie", false)), "and it's logged as a lie")
		else:
			check(_told(s.n) == "" and WD.warden_door(s.w, s.n, 2) != s.v.id, "otherwise its door was someone living's")
	var fit: Dictionary = _deal(true)
	fit.w.decision_draw_override = func(_d, _p, _n, topic, _t, _e, draw, _s2): return 0.0 if topic == "warden_lost_door" else draw
	var elsewhere: String = C.BLOCKS.keys().filter(func(b): return b != fit.v.home_block)[0]
	fit.n.history[fit.w.time_key(2, C.NIGHT)] = "night:" + elsewhere
	check(WD.losses(fit.w, fit.n).is_empty(), "never at a door that doesn't fit where it was")
	fit.n.history[fit.w.time_key(2, C.NIGHT)] = "home:" + fit.n.home_block
	fit.n.warden_log["2"] = fit.friend.id
	check(WD.losses(fit.w, fit.n).is_empty() and fit.n.warden_log["2"] == fit.friend.id, "nor once it has told of another door")
	_late()

## Under a Demon that kills the night after its visit, one person killed fits two nights. Evil is asked about each of them once.
func _late() -> void:
	var s: Dictionary = _deal(true)
	s.w.case_script.demons = s.w.case_script.demons + ["breathstealer"]
	# Somebody else was killed the night before, so that neither night is quiet. Set by hand.
	s.other.alive = false
	s.other.death_cause = "demon"
	s.other.death_day = 1
	s.w.day = 4
	var asked: Array = []
	s.w.decision_draw_override = func(_d, _p, _n, topic, target, _e, draw, _s2):
		if topic == "warden_lost_door":
			asked.append(target)
			return 0.99
		return draw
	WD.losses(s.w, s.n)
	WD.losses(s.w, s.n)
	check(s.v.id in asked and asked.all(func(a): return asked.count(a) == 1), "where the Demon may kill late, each person killed is weighed once (%s)" % [asked])
