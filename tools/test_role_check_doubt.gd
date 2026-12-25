## A reading the listener doubts honestly (a poisoned or misled night) speaks through the role
## check only as far as it's trusted (CaseEval._doubted_role_fits, Nov 17). Before, a Seer's
## Red Herring placement, an Archivist's or a Gravedigger's role reading still moved its people
## in full after the listener learned its night was misled, under both belief models.
##   godot --headless --path . --script res://tools/test_role_check_doubt.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const Mind = preload("res://sim/mind.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const SourceDoubt = preload("res://workshop/source_doubt.gd")
const History = preload("res://workshop/live_history.gd")
const Solver = preload("res://workshop/solver.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	# The judge's own helper on chosen numbers: the acting layer (Michael, Dec 15 and 16) changes the
	# listener's suspicion that feeds these priors, and has its own checks.
	preload("res://workshop/connections.gd").acting_layer = false
	# These checks compare the doubt a heard argument brings with none at all; the standing
	# poison self-doubt on one's own readings (test_poison_self_doubt) is off here.
	SourceDoubt.poison_self_doubt = false
	for role in ["seer", "archivist", "gravedigger"]:
		CaseEval.doubted_role_check = false
		var before: Dictionary = _one(role)
		CaseEval.doubted_role_check = true
		var after: Dictionary = _one(role)
		var moved: float = absf(after.mid - after.pre)
		check(moved > 0.03, "%s: the listener's own reading moves its subject (%.3f -> %.3f)" % [role, after.pre, after.mid])
		check(absf(before.end - before.mid) < 0.005, "%s: with the switch off, doubting it changes nothing (%.3f -> %.3f), as before the fix" % [role, before.mid, before.end])
		# Gravedigger naming an evil role has a small world-share q (~0.14 vs old fixed 0.50)
		# and 30% Marked misread weight, so exact Bayes recovery at 80% doubt is ~26% of moved.
		var max_rem: float = 0.80 if role == "gravedigger" else 0.35
		check(absf(after.end - after.pre) < max_rem * moved, "%s: once its night is doubted (0.8), most of what it did goes (%.3f -> %.3f, from %.3f)" % [role, after.mid, after.end, after.pre])
		check(is_equal_approx(before.mid, after.mid), "%s: an undoubted reading is read exactly as before" % role)
	# A night-specific "lied" argument (Codex on #186) is doubt that the teller lied, which the
	# role check already handles by letting an evil teller lie: it must not soften the reading.
	for role in ["seer", "archivist"]:
		CaseEval.doubted_role_check = false
		var off: Dictionary = _one(role, "lied")
		CaseEval.doubted_role_check = true
		var on: Dictionary = _one(role, "lied")
		check(is_equal_approx(off.end, on.end), "%s: a \"lied\" argument isn't read as an honest error (%.3f with the fix, %.3f without)" % [role, on.end, off.end])
	CaseEval.doubted_role_check = true
	_mixture()
	_two_doubted()
	print("Role check doubt: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## The listener reads `role` on night 1; its subject's suspicion before, with the reading, and
## after a misled argument doubts that night.
func _one(role: String, doubt_kind: String = "misled") -> Dictionary:
	var t = _setup(_deal_seed())
	var w = t["w"]
	var L = t["L"]
	L.role = role
	var evil: Array = w.npcs.filter(func(m): return m.is_evil() and m.id != L.id)
	var good: Array = w.npcs.filter(func(m): return not m.is_evil() and m.id != L.id)
	var minion: Array = evil.filter(func(m): return m.id != w.demon_id)
	var reading: Dictionary
	var subject: String
	if role == "seer":
		reading = _seer(1, w.demon_id, good[0].id)
		subject = good[0].id
	elif role == "archivist":
		var m = minion[0] if not minion.is_empty() else evil[0]
		reading = {"day": 1, "role": "archivist", "data": {"pair": [m.id, good[0].id], "role": m.role}, "text": "archivist test"}
		subject = good[0].id
	else:
		# A hanged Minion, as the Archivist case names one (a hanged Demon would end the case).
		var hm = minion[0] if not minion.is_empty() else evil[0]
		_hang(w, hm, 1)
		reading = _verdict(1, hm.id, hm.role)
		subject = good[0].id
	var pre: float = Mind.susp(L, subject)
	Mind.apply_info(w, L, L, reading, 1.0)
	var mid: float = Mind.susp(L, subject)
	if doubt_kind == "misled":
		_doubt(t, L.id, 1)
	else:
		Mind.ledger_hear(t["w"], L, "arg:test-%s:%s:1" % [doubt_kind, L.id], [], 1.0, [],
			{"kind": "arg", "conclusion": {"type": doubt_kind, "a": L.id, "night": 1}})
	return {"pre": pre, "mid": mid, "end": Mind.susp(L, subject)}

## The first deal from 5110 on whose Minion is neither a Revenant nor the Poisoner: a hanged
## Revenant curses a voter, which moves everyone, and a confirmed Poisoner bears on the poison
## ("misled") argument these checks use; they want a hanged Minion that does nothing more. Found,
## not named, since the deal moves with the Storyteller's curation (Dec 6).
var _found_seed: int = -1
func _deal_seed() -> int:
	if _found_seed >= 0:
		return _found_seed
	for sd in range(5110, 5200):
		var g = Game.new()
		g.detailed_logging = false
		g.log_dir = "user://test_logs"
		g.new_case(sd)
		if g.w.minion_ids.all(func(id): return not g.w.by_id[id].role in ["revenant", "poisoner"]):
			_found_seed = sd
			return sd
	return 5110

func _setup(sd: int) -> Dictionary:
	var g = Game.new()
	g.detailed_logging = false
	g.log_dir = "user://test_logs"
	g.new_case(sd)
	var w = g.w
	w.day = 3
	for p in w.npcs:
		for m in [p, p.shadow]:
			if m == null:
				continue
			m.info_log = []
			m.known_claims = {}
			m.beliefs = []
			m.ledger = {}
			for id in m.suspicion:
				m.suspicion[id] = 0.1
			Mind.refresh_beliefs(w, m, " (clean)")
	# The listener holds no burden (an Unrequited one never suspects its beloved; a Delusional
	# one already doubts its gift), so the checks see the belief model alone.
	var L = w.living_good().filter(func(n): return n.secret_mod == "")[0]
	var others: Array = w.npcs.filter(func(x): return x != L)
	return {"g": g, "w": w, "L": L, "A": others[0], "B": others[1], "C": others[2], "D": others[3]}

func _seer(night: int, x: String, y: String) -> Dictionary:
	return {"day": night, "role": "seer", "data": {"pair": [x, y], "yes": true}, "text": "seer test"}

func _hang(w, who, day: int) -> void:
	who.alive = false
	who.death_day = day
	who.death_cause = "executed"
	# The public execution is logged on the day it happened, which is what dates the
	# Gravedigger's reading that night (purge 3 rejects a reading with no such execution).
	var today: int = w.day
	w.day = day
	w.public_event("execution", [who.id], "town")
	w.day = today
	w.executions.append({"day": day, "id": who.id, "nominator": "player", "yes": [], "no": [], "player_yes": true, "player_nominated": true})

func _verdict(night: int, who: String, role: String) -> Dictionary:
	return {"day": night, "role": "gravedigger", "data": {"executed": who, "role": role}, "text": "verdict test"}

func _watch(night: int, block: String, seen: Array) -> Dictionary:
	return {"day": night, "role": "nightwatch", "data": {"block": block, "seen": seen}, "text": "watch test"}

func _doubt(t: Dictionary, src: String, night: int) -> void:
	Mind.ledger_hear(t["w"], t["L"], "arg:test-misled:%s:%d" % [src, night], [], 1.0, [],
		{"kind": "arg", "conclusion": {"type": "misled", "a": src, "night": night}})

func _h(t: Dictionary, id: String) -> float:
	var L = t["L"]
	var r_sd: float = Mind.reliability(L, id, -1, "report")
	var s_pen: float = clampf(0.8 * maxf(0.0, Mind.susp(L, id) - 0.1), 0.0, 0.7) if not Mind.demon_victim(t["w"], id) else 0.0
	return minf(r_sd, 1.0 - s_pen)


## The judge's mix, on a hand-made case: a doubted reading is "genuine" with the listener's
## trust and otherwise a broken reading, which says these words only by chance (Nov 17). The
## result should sit near trust x (with the reading) + doubt x (with only the claim). Before,
## the broken side counted as certain to say what it said, and the doubt weighed about
## double (a 10% doubt moved a Clerk reading as far as 20% should).
func _mixture() -> void:
	var cd = {"id": "cd", "fact_id": "cd", "kind": "claim", "source": "d", "subject": "d", "subjects": ["d"], "role": "seer", "data": {}}
	var rd = {"id": "rd", "fact_id": "rd", "kind": "report", "source": "b", "role": "clerk", "night": 1, "data": {"pair": ["a", "d"], "role": "dowser"}, "observed_at": {"day": 1, "phase": "night"}}
	var claim_only: float = _p([cd], {})
	var with_it: float = _p([cd, rd], {})
	check(with_it < claim_only - 0.1, "mix: the Clerk's own reading (a or the Seer claimant is the Dowser) clears a (%.3f -> %.3f)" % [claim_only, with_it])
	for d in [0.1, 0.3]:
		var doubted: float = _p([cd, rd], {"rd": d})
		var mix: float = (1.0 - d) * with_it + d * claim_only
		check(doubted - with_it <= 1.1 * (mix - with_it) and doubted - with_it >= 0.3 * (mix - with_it), "mix: a %d%% doubt gives back about that share of what the reading did (%.3f; the plain mix is %.3f)" % [int(d * 100), doubted, mix])

## Two doubted readings in one set are weighed symmetrically (Michael, Nov 19, Steward A3):
## all genuine, or exactly one broken, renormalised. Before, each mixed in turn against the
## others read in full, so the result depended on the cards' order.
func _two_doubted() -> void:
	var cd = {"id": "cd", "fact_id": "cd", "kind": "claim", "source": "d", "subject": "d", "subjects": ["d"], "role": "seer", "data": {}}
	var rd = {"id": "rd", "fact_id": "rd", "kind": "report", "source": "b", "role": "clerk", "night": 1, "data": {"pair": ["a", "d"], "role": "dowser"}, "observed_at": {"day": 1, "phase": "night"}}
	var re = {"id": "re", "fact_id": "re", "kind": "report", "source": "e", "role": "seer", "night": 1, "data": {"pair": ["a", "c"], "yes": true}, "observed_at": {"day": 1, "phase": "night"}}
	var ce = {"id": "ce", "fact_id": "ce", "kind": "claim", "source": "e", "subject": "e", "subjects": ["e"], "role": "seer", "data": {}}
	var doubts: Dictionary = {"rd": 0.4, "re": 0.3}
	var one_way: float = _p([cd, ce, rd, re], doubts)
	var other_way: float = _p([cd, ce, re, rd], doubts)
	check(one_way >= 0.0 and is_equal_approx(one_way, other_way), "two doubted readings: the order of the cards doesn't matter (%.4f, %.4f)" % [one_way, other_way])
	# Each doubt still does something with the other present.
	var only_rd: float = _p([cd, ce, rd, re], {"rd": 0.4})
	var only_re: float = _p([cd, ce, rd, re], {"re": 0.3})
	var none: float = _p([cd, ce, rd, re], {})
	check(absf(one_way - none) > absf(only_rd - none) * 0.5 and absf(one_way - only_rd) > 1e-4 and absf(one_way - only_re) > 1e-4,
		"two doubted readings: each doubt counts with the other present (%.4f; one alone %.4f and %.4f; none %.4f)" % [one_way, only_rd, only_re, none])

func _p(cards: Array, doubt: Dictionary) -> float:
	var people: Array = []
	for id in ["a", "b", "c", "d", "e", "f", "g"]:
		people.append({"id": id, "name": id, "home": "market"})
	var view: Dictionary = {"people": people, "cards": cards, "evil_count": 2, "day": 2, "alignment_epoch": "Original alignment", "live_activity": true,
		"timeline": History.from_events([{"kind": "demon_death", "subjects": ["g"], "at": {"day": 1, "phase": "night"}}]),
		"world_options": {"roles": true, "identities": true, "modifiers": ["marked", "delusional", "sleepwalker", "lovers"]}}
	var c = Solver.empty_case()
	c.conclusion = {"type": "evil", "target": "a", "at": view.alignment_epoch}
	c.cards = cards.map(func(x): return x.id)
	var l: Dictionary = CaseEval.neutral_listener(view)
	l["knowledge"] = {"self": "b", "own_role": "clerk", "own_reports": ["rd"]}
	if not doubt.is_empty():
		l["reading_doubt"] = doubt
	return float(CaseEval.evaluate(view, c, l).get("posterior", -1))
