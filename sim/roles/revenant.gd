## Revenant role definition and simulation hooks.
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "revenant"
	display_name = "Revenant"
	align = "evil"
	kind = "evil"
	tags = ["execution", "bell_stopped"]
	minion = true
	day = true
	desc = "Hides a totem somewhere each day it has none in play. If hanged while a totem is hidden, a good soul who voted for it turns evil until the totem is found (not while the Sexton's bell suppresses minions)."
	shape = "NONE"


## Whether the Revenant hides its totem here and now (it will by evening).
func place_totem_now(w, rv) -> bool:
	return w.decision_roll(rv, "place_totem_now", Tuning.Roles.REVENANT.place_totem_probs[w.phase])


func run_day_gift(w, rv, _mind, _evil) -> void:
	var C = content()
	# Nor on a day one was burned, hidden that same day or before it: "once a totem is burned, it can't hide another that day" (Michael, Jan 1).
	if not rv.is_evil() or not w.totem.is_empty() or w.totem_at_dawn or w.totem_burned_day == w.day or not C.LOCATIONS.has(rv.loc) or w.is_minion_suppressed():
		return
	if place_totem_now(w, rv):
		w.totem = {"loc": rv.loc, "day": w.day, "owner": rv.id, "material": rv.home_block}
		w.dlog.add("totem", rv.id, "", w.totem, "%s hides a totem at %s." % [rv.name, C.loc_name(rv.loc)])


func on_executed(w, rv, res: Dictionary, _mind) -> void:
	if w.totem.is_empty():
		w.dlog.add("curse_fizzles", rv.id, "", {}, "The Revenant hangs with no totem in play: no curse.")
		return
	if rv.gift_broken():
		w.dlog.add("curse_fizzles", rv.id, "", {}, "The Revenant was poisoned: the curse fails.")
		return
	if w.is_minion_suppressed():
		w.dlog.add("curse_suppressed", rv.id, "", {}, "The church bell suppresses the Revenant's curse.")
		return
	trigger_curse(w, rv, res, _mind)


func trigger_curse(w, rv, res: Dictionary, mind) -> void:
	var cands: Array = res.get("yes", []).map(func(i): return w.by_id[i]).filter(func(m): return m.alive and not m.is_evil())
	if cands.is_empty():
		w.dlog.add("curse_fizzles", rv.id, "", {}, "No good soul voted to hang the Revenant: the curse finds nobody.")
		return
	var v = curse_target(w, rv, cands)
	load("res://sim/ability_log.gd").note(w, rv, [v.id])
	w.turn_evil(v, "the Revenant's curse")
	w.curse = {"victim": v.id, "day": w.day, "totem": w.totem.duplicate()}
	# Someone who voted to hang it has turned: each good yes-voter is a little suspect to the rest.
	var voters: Array = res.get("yes", []).filter(func(i): return w.by_id[i].alive)
	for l in w.living_good():
		if voters.any(func(i): return i != l.id):
			mind.ledger_hear(w, l, "curse:%d" % w.day, [], 1.0, [], {"kind": "event"})
	w.public_event("curse", [rv.id], rv.id)
	w.meeting["curse"] = true
	for real in w.living():
		var minds: Array = [real]
		if real.shadow != null:
			minds.append(real.shadow)
		for m in minds:
			for eid in m.ledger.keys():
				if str(eid).begins_with("claim:%s:" % rv.id):
					m.ledger[eid]["weight"] = 0.0
			m.believed_roles[rv.id] = "revenant"
		# No refresh or direct suspicion bump here: the execution and its vote aren't on the
		# public record yet, and the next ordinary shared refresh pins the executed Revenant
		# directly from the chronology.


func should_evil_vote_to_hang(w, nom_n, v) -> bool:
	if not nom_n.is_evil() or w.totem.is_empty() or nom_n.gift_broken() or w.living().size() < 5:
		return false
	if not w.evil_plan.has("revenant_hang_plan"):
		w.evil_plan["revenant_hang_plan"] = {}
	var plan_map: Dictionary = w.evil_plan["revenant_hang_plan"]
	var ballot_key: String = "%d:%s:%d" % [w.day, nom_n.id, w.meeting.get("results", []).size()]
	if not plan_map.has(ballot_key):
		var good_backing: bool = w.stances.keys().any(func(aid): return w.by_id.has(aid) and not w.by_id[aid].is_evil() and w.stances[aid].get("target", "") == nom_n.id and int(w.stances[aid].get("day", -1)) == w.day)
		var nom_by: String = str(w.meeting.get("pending", {}).get("by", ""))
		if nom_by == "player" or (w.by_id.has(nom_by) and not w.by_id[nom_by].is_evil()):
			good_backing = true
		plan_map[ballot_key] = good_backing and w.decision_roll(v, "vote_revenant_curse", Tuning.Roles.REVENANT.evil_vote_hang_prob, {"good_backing": good_backing}, nom_n.id)
	return bool(plan_map[ballot_key])


## Whom the curse takes, among the good who voted yes: the Storyteller's (batch 5; Michael, Dec 7,
## an evil ability). Leaning evil, the voter the Demon would most like gone (its hunting
## priorities: a public info claim, what it has learnt), unless the town strongly distrusts them
## (its top three suspects), who'd only be hanged. Off: the world's own pick, as before.
func curse_target(w, rv, cands: Array):
	var st = w.storyteller
	if st == null:
		return w.pick(cands)
	var Evil = load("res://sim/evil.gd")
	var rank: Array = st.town_rank(w)
	var dm = w.demon()
	return st.choose(w, "revenant_curse", cands, func(m):
		if st.is_suspected(rank, m.id):
			return -1.0
		return Evil.claim_threat(w, m) + (Evil.intel_threat(dm, m.id) if dm != null else 0.0),
		{"for": rv.id}, false, true)
