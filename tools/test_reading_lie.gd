## Caught lying about me, by a reading (Michael, Dec 6): a good listener told firsthand a reading
## that names it and that its own judge finds all but proven false (LieGuilt.reading_false >=
## LIE_PROVEN_MIN), by what it knows rather than the base rate (LIE_PROVEN_LIFT), trusts the teller less, by the #760 scale with guilt = p_false x (1 - the
## teller's honest share); it remembers the lie as a reading's and tells friends only its distrust.
## A reading that may be right, hearsay of one, and an evil listener change nothing.
##   godot --headless --path . --script res://tools/test_reading_lie.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Social = preload("res://sim/social.gd")
const Mind = preload("res://sim/mind.gd")
const LieGuilt = preload("res://sim/lie_guilt.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks: int = 0
var fails: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	# The judge's own helper on chosen numbers: the acting layer (Michael, Dec 15 and 16) changes the
	# listener's suspicion that feeds these priors, and has its own checks.
	preload("res://workshop/connections.gd").acting_layer = false
	_main()
	print("Reading lie: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _find() -> Dictionary:
	# The second day's meeting: a good listener X, a Demon victim Y, a living teller A with no
	# gift claimed (so the reading claims no second gift), and a living stranger Z.
	var found: Dictionary = Seeds.search(2, func(g):
		var w = g.w
		var ys: Array = w.npcs.filter(func(m): return not m.alive and m.death_cause == "demon")
		var minions: Array = w.npcs.filter(func(m): return m.is_evil() and m.id != w.demon_id)
		if ys.is_empty() or minions.is_empty():
			return {}
		var goods: Array = w.living_good()
		goods.sort_custom(func(a, b): return a.id < b.id)
		for x in goods:
			var plan: Dictionary = g._workshop_plans.get(x.id + ":good", {})
			if plan.is_empty() or not plan.get("ready", false):
				continue
			# A victim no Dowser it has heard, itself included, counted in a crowd with a Minion: that leaves some doubt whether they were one, so a reading
			# that says so isn't all but disproved (seed 100000, where the listener's own "yes" had the victim in its crowd; #1771).
			var mourned: Array = ys.filter(func(m): return not plan.prepared.view.cards.any(func(c):
				return str(c.get("role", "")) == "dowser" and c.get("data", {}).get("yes", false) and m.id in c.get("data", {}).get("group", [])))
			if mourned.is_empty():
				continue
			# No gift the listener has heard it claim or read: the reading claims no second one.
			var claimed: Array = plan.prepared.view.cards.filter(func(c): return str(c.get("kind", "")) in ["claim", "report"]).map(func(c): return str(c.get("source", "")))
			var cands: Array = w.npcs.filter(func(m): return m.alive and m != x and Mind.susp(x, m.id) < 0.35 and m.role != "archivist" and not m.id in claimed \
				and m.id != str(x.beloved))  # an Unrequited tells nobody its distrust of its beloved
			cands.sort_custom(func(a, b): return a.id < b.id)
			# The control: the living soul it suspects most, whom a reading may well be right about.
			var others: Array = w.npcs.filter(func(m): return m.alive and m != x and not cands.slice(0, 1).has(m))
			others.sort_custom(func(a, b): return Mind.susp(x, a.id) > Mind.susp(x, b.id) or (Mind.susp(x, a.id) == Mind.susp(x, b.id) and a.id < b.id))
			if cands.is_empty():
				continue
			# A second teller with no gift claimed, for the control reading (a claimed gift would make
			# an Archivist reading false on its own; Lantern on #1224).
			var c2s: Array = w.npcs.filter(func(m): return m.alive and m != x and m != cands[0] and m.id != mourned[0].id and str(m.claimed_role) == "" and not m.id in claimed)
			if c2s.is_empty():
				continue
			# The control suspect: the most suspected soul whom "it or the listener is the Minion" may
			# be right about (a soul it reads as the Demon would make that likely false; the reading
			# is a setup input, Lantern on #1224).
			Mind.flush_beliefs(w)
			for z in others:
				if Mind.susp(x, z.id) < 0.2 or z == c2s[0]:
					continue
				var ctrl: Dictionary = {"day": 0, "phase": 3, "role": "archivist", "data": {"pair": [x.id, z.id], "role": minions[0].role}, "text": "test"}
				var pf: Dictionary = LieGuilt.reading_false(w, x, c2s[0].id, ctrl)
				if pf.is_empty() or float(pf.p_false) < Tuning.Social.LIE_PROVEN_MIN:
					return {"x": x.id, "y": mourned[0].id, "a": cands[0].id, "z": z.id, "c2": c2s[0].id, "role": minions[0].role}
		return {})
	return found


func _item(a, entry: Dictionary, tag: String, relay: bool = false) -> Dictionary:
	return {"kind": "reading", "entry": entry, "about": "", "from": a.id, "key": "reading:0:archivist:" + tag, "relay": relay}


func _main() -> void:
	var found: Dictionary = _find()
	check(not found.is_empty(), "found a listener, a Demon victim, a teller with no gift claimed, and a suspect")
	if found.is_empty():
		return
	var g = found.g
	var w = g.w
	var x = w.by_id[found.x]
	var a = w.by_id[found.a]
	var entry: Dictionary = {"day": 0, "phase": 3, "role": "archivist", "data": {"pair": [x.id, found.y], "role": found.role}, "text": "test"}
	var open: Dictionary = {"day": 0, "phase": 3, "role": "archivist", "data": {"pair": [x.id, found.z], "role": found.role}, "text": "test"}
	# Firsthand, all but proven false: trust falls by the judge's guilt. Checked first, before the
	# other readings below are heard: they give the listener its own reasons to doubt (Lantern).
	Mind.flush_beliefs(w)
	var rf: Dictionary = LieGuilt.reading_false(w, x, a.id, entry)
	check(not rf.is_empty() and float(rf.p_false) >= Tuning.Social.LIE_PROVEN_MIN, "the judge finds it all but proven false (%s)" % [rf])
	check(Social._proof_lift(rf) >= Tuning.Social.LIE_PROVEN_LIFT, "and what it knows made it so, not the base rate (lift %.1f)" % Social._proof_lift(rf))
	# A Seer's "yes" on it and a soul it has no reason to clear: false on the base rate alone (one
	# in nine others is the Demon), not by anything it knows. Scored before any delivery below.
	var seer_pick: Dictionary = {}
	for s in w.npcs:
		if not s.alive or s == x or s == a or s.id == found.z:
			continue
		var se: Dictionary = {"day": 0, "phase": 3, "role": "seer", "data": {"pair": [x.id, s.id], "yes": true}, "text": "test"}
		var sr: Dictionary = LieGuilt.reading_false(w, x, a.id, se)
		if sr.is_empty() or Social._proof_lift(sr) >= Tuning.Social.LIE_PROVEN_LIFT:
			continue
		if seer_pick.is_empty() or float(sr.p_false) > float(seer_pick.rf.p_false):
			seer_pick = {"entry": se, "rf": sr}
	# Checked against the base rate, the prior (Michael, Dec 21; #1224): what the listener knows moves
	# the posterior with the deal (on 100001 it half-suspects every stranger, so it falls below the
	# prior), and the pick already requires it moved too little to call the reading proven.
	check(not seer_pick.is_empty() and float(seer_pick.rf.p_false_prior) >= 0.8, "a Seer's yes on it and a stranger is likely false on the base rate (%s)" % [seer_pick.get("rf", {})])
	# Asked of the same teller, it isn't caught out (caught_lying returns before changing anything).
	if not seer_pick.is_empty():
		check(not Social.caught_lying(w, x, a.id, "reading", {"entry": seer_pick.entry}), "so it isn't a lie it can see")
	# A reading that may be right (naming it and a soul it suspects), from another teller: nothing.
	# Its teller has no gift claimed (found in the search), so the reading claims no second one.
	# Heard before the proven-false reading below, which gives the listener its own reasons to doubt
	# others (Michael, Dec 21; #1224: the control scored and heard first, as the Seer pick is).
	var c2 = w.by_id[found.c2]
	x.npc_trust[c2.id] = 0.7
	Social._deliver(w, c2, x, _item(c2, open, "open"))
	check(float(x.npc_trust[c2.id]) >= 0.7 - 0.0001, "a reading that may be right costs no trust (%.3f)" % float(x.npc_trust[c2.id]))
	check(not x.dialogue_memory.get("lied_about_me", []).any(func(r): return r.liar == c2.id), "nor is it remembered as a lie")
	# The proven-false reading's guilt as the judge now finds it, with the control heard.
	Mind.flush_beliefs(w)
	rf = LieGuilt.reading_false(w, x, a.id, entry)
	var guilt: float = float(rf.get("p_false", 0.0)) * (1.0 - float(rf.get("honest_share", 1.0)))
	x.npc_trust[a.id] = 0.7
	var before: float = 0.7
	Social._deliver(w, a, x, _item(a, entry, "proven"))
	var expect: float = minf(before - Tuning.Social.TRUST_ACCUSED_ME, before * (1.0 - Tuning.Social.TRUST_LIED_ABOUT_ME_SHARE * guilt))
	# The loss as caught_lying logs it (the share's own small bond comes after, in _deliver).
	var logged: Array = w.dlog.entries.filter(func(e): return e.get("type", "") == "npc_trust" and e.get("actor", "") == x.id and e.get("target", "") == a.id and e.get("data", {}).get("why", "") == "caught_lying")
	var to_v: float = float(logged[-1]["data"]["to"]) if not logged.is_empty() else -1.0
	check(absf(to_v - expect) < 0.011 and str(logged[-1]["data"].get("claim", "")) == "reading", "told it firsthand, its trust in the teller falls to %.2f (expected %.3f, guilt %.2f)" % [to_v, expect, guilt])
	var recs: Array = x.dialogue_memory.get("lied_about_me", []).filter(func(r): return r.liar == a.id)
	check(recs.size() == 1 and str(recs[0].get("kind", "")) == "reading", "remembered once, as a reading's lie (%s)" % [recs])
	# Hearsay of a proven-false reading: the old rule (an evil-asserting reading naming it alone), so nothing new.
	var b = w.npcs.filter(func(m): return m.alive and m != x and m != a and m != c2)[0]
	var held: int = x.dialogue_memory.get("lied_about_me", []).size()
	var hear_entry: Dictionary = entry.duplicate(true)
	hear_entry["day"] = 1
	Social._deliver(w, b, x, {"kind": "reading", "entry": hear_entry, "about": "", "from": a.id, "key": "reading:1:archivist:hear", "relay": true, "src": a.id})
	check(x.dialogue_memory.get("lied_about_me", []).size() == held, "hearsay of it isn't a lie told to it")
	# It tells a friend its distrust, never an alibi.
	var friend = w.npcs.filter(func(m): return m.alive and m != x and m != a and not m.is_evil())[0]
	x.npc_trust[friend.id] = 0.95
	x.traits.discretion = 0.0
	x.traits["confidence"] = 1.0
	var kinds: Dictionary = {}
	for i in 300:
		x.told_to = {}
		var it = Social._pick_item(w, x, friend)
		if it is Dictionary and str(it.get("lied_about_me", "")) == a.id:
			kinds[str(it.get("kind", ""))] = true
	check(kinds.has("opinion") and not kinds.has("alibi"), "to a friend it tells its distrust, not an alibi (%s)" % [kinds.keys()])
	# An evil listener: nothing.
	var ev = w.npcs.filter(func(m): return m.alive and m.is_evil())[0]
	var ev_entry: Dictionary = {"day": 0, "phase": 3, "role": "archivist", "data": {"pair": [ev.id, found.y], "role": found.role}, "text": "test"}
	check(not Social.caught_lying(w, ev, a.id, "reading", {"entry": ev_entry}), "an evil listener isn't caught out by a reading about it")
