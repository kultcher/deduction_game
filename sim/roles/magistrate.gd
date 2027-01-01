## Magistrate role definition and simulation hooks.
##
## Each night (from night 1), learns whether the first non-player, non-Magistrate
## nominator that day shared an alignment with the person they nominated. If no such
## nomination happened that day, no reading is produced.
extends "res://sim/role_def.gd"


func _init() -> void:
	id = "magistrate"
	display_name = "Magistrate"
	align = "good"
	kind = "info"
	tags = ["ongoing_info", "evil_id"]
	desc = "Each night, learns whether the first townsperson (other than you or the Magistrate) to nominate that day shared an alignment with their nominee."
	shape = "MAGISTRATE_NOM"
	marked_registers = true
	min_gift_day = 1


func gift_live_tonight(w, n) -> bool:
	if w.day < min_gift_day:
		return false
	return not first_eligible_nomination(w, w.day, n.id).is_empty()


func implicated(d: Dictionary) -> Array:
	if not bool(d.get("same", true)):
		var out: Array = []
		for k in ["nominator", "nominee"]:
			var v: String = str(d.get(k, ""))
			if v != "" and v not in out:
				out.append(v)
		return out
	return []


func short_text(d: Dictionary, _src: String, nm: Callable) -> String:
	var a: String = nm.call(str(d.get("nominator", "")))
	var b: String = nm.call(str(d.get("nominee", "")))
	return "%s → %s: %s" % [a, b, "same side" if bool(d.get("same", false)) else "opposite sides"]


func _spoken_text(w, nominator: String, nominee: String, same: bool) -> String:
	var a_name: String = w.by_id[nominator].name if w.by_id.has(nominator) else nominator
	var b_name: String = w.by_id[nominee].name if w.by_id.has(nominee) else nominee
	if same:
		return "I weighed the first town nomination and learned that %s and %s shared an alignment" % [a_name, b_name]
	return "I weighed the first town nomination and learned that %s and %s did not share an alignment" % [a_name, b_name]


static func first_eligible_nomination(w, day_num: int, magistrate_id: String) -> Dictionary:
	for ev in w.public_log:
		if int(ev.get("day", -1)) != day_num or str(ev.get("kind", "")) != "nomination":
			continue
		var by: String = str(ev.get("by", ""))
		var subs: Array = ev.get("subjects", [])
		var nominee: String = str(subs[0]) if not subs.is_empty() else ""
		if by == "" or by == "player" or by == magistrate_id or nominee == "" or nominee == by:
			continue
		if w.by_id.has(by) and w.by_id.has(nominee):
			return {"nominator": by, "nominee": nominee}
	return {}


## Whether evil soul `n`, about to nominate `nominee`, would sooner let someone else go first: a sharp one, once a good Magistrate has claimed, since the
## answer on the day's first nomination would set the two apart (Michael, Dec 29; docs/roles/magistrate.md, Part 3). Not when it nominates a teammate, nor
## to get one off the block. A dull one doesn't think of it.
static func lets_another_go_first(w, n, nominee: String) -> bool:
	if float(n.traits.get("insight", 0.5)) < Tuning.Roles.SEER.sharp_insight_threshold or w.by_id[nominee].is_evil():
		return false
	var block: String = str(w.meeting.get("block", ""))
	if w.by_id.has(block) and w.by_id[block].is_evil():
		return false
	return load("res://sim/evil.gd").known_claimants(w, n, "magistrate").any(func(id): return w.by_id[id].alive and first_eligible_nomination(w, w.day, id).is_empty())


## Alignment at the time the nomination was made during today's meeting (before any
## end-of-meeting execution or Revenant curse activation on today's ballot).
func _evil_at_nomination(w, m) -> bool:
	if not m.is_evil():
		return false
	if m.turned and int(m.turned_day) >= w.day:
		return false
	return true


## Batch 3 (Michael, Dec 6): a Marked soul registers at the Storyteller's per-lean rate
## (MARKED_EVIL_CHANCE with it off, as before).
func _registers_evil_at_nomination(w, m, reader = null) -> bool:
	if _evil_at_nomination(w, m):
		return true
	if m.secret_mod != "marked":
		return false
	if reader != null and w.storyteller != null:
		return w.storyteller.marked_check(w, reader, m, "evil", Tuning.Setup.MARKED_EVIL_CHANCE)
	return w.chance(Tuning.Setup.MARKED_EVIL_CHANCE)


## A broken Magistrate's answer leaning evil (Michael, Dec 7), by the town's view of the pair
## (Storyteller.town_rank): a trusted good soul and an evil one, either way round, "share an
## alignment"; a trusted good soul nominating another good soul, "do not"; a highly suspected good
## soul nominating a trusted good soul or an evil one, "do not". Otherwise null (wrong as under
## neutral).
func _evil_answer(w, a, b):
	var ST = load("res://sim/storyteller.gd")
	var rank: Array = ST.town_rank(w)
	var a_ev: bool = _evil_at_nomination(w, a)
	var b_ev: bool = _evil_at_nomination(w, b)
	var a_trusted_good: bool = not a_ev and ST.is_trusted(rank, a.id)
	var b_trusted_good: bool = not b_ev and ST.is_trusted(rank, b.id)
	if (a_trusted_good and b_ev) or (a_ev and b_trusted_good):
		return true
	if a_trusted_good and not b_ev:
		return false
	if not a_ev and ST.is_suspected(rank, a.id) and (b_trusted_good or b_ev):
		return false
	return null


func generate_reading(w, n, _ctx: Dictionary, _mind) -> Dictionary:
	if w.day < min_gift_day:
		return {}
	var nom: Dictionary = first_eligible_nomination(w, w.day, n.id)
	if nom.is_empty():
		return {}
	var a = w.by_id[nom["nominator"]]
	var b = w.by_id[nom["nominee"]]
	var reg_a: bool = _registers_evil_at_nomination(w, a, n)
	var reg_b: bool = _registers_evil_at_nomination(w, b, n)
	var same: bool = (reg_a == reg_b)
	var truth_same: bool = (_evil_at_nomination(w, a) == _evil_at_nomination(w, b))
	var mwhy: String = ""
	var st = w.storyteller
	if n.gift_broken() and st != null and st.is_active():
		same = st.broken_yes_no(w, "magistrate_broken", n, truth_same, _evil_answer(w, a, b), [a.id, b.id])
		# No broken reading clears evil's Demon frame (Michael, Dec 12): an answer that puts it on
		# the good side beside the other party is turned. The other party's side is read at the
		# nomination, as the answer is (Codex on #970: a Revenant's curse at that meeting's hanging).
		var df: String = load("res://sim/evil_frames.gd").frame(w, "demon")
		if df != "" and df in [a.id, b.id] and same != _evil_at_nomination(w, b if a.id == df else a):
			same = not same
			if same != truth_same:
				st.note_reading(w, st.broken_cause(n), n, [a.id, b.id], same, truth_same)
	elif n.gift_broken():
		same = not truth_same
	elif same != truth_same:
		mwhy = "a Marked soul reads as evil"
		if st != null:
			st.note_reading(w, "marked", n, [a.id, b.id], same, truth_same)
	return {
		"data": {"nominator": a.id, "nominee": b.id, "same": same},
		"true": same == truth_same,
		"why": mwhy,
		"text": _spoken_text(w, a.id, b.id, same),
	}


func generate_bluff_reading(w, n, _plan: Dictionary, s: String, _mate, _asked: Array) -> Dictionary:
	if w.day < min_gift_day:
		return {}
	var nom: Dictionary = first_eligible_nomination(w, w.day, n.id)
	if nom.is_empty():
		return {}
	var a = w.by_id[nom["nominator"]]
	var b = w.by_id[nom["nominee"]]
	var a_ev: bool = _evil_at_nomination(w, a)
	var b_ev: bool = _evil_at_nomination(w, b)
	var same: bool = true
	var why: String = ""
	if a_ev != b_ev:
		# One is evil and one is good: claiming 'same' hides the split (or ties evil to a good townsperson).
		same = true
		why = "hid that %s and %s were on different sides" % [a.id, b.id]
	elif not a_ev and not b_ev and (a.id == s or b.id == s):
		# Both good, one is the scapegoat: claiming 'different' casts one of the two as evil!
		same = false
		why = "claimed %s and %s were on different sides, to point at %s, evil's scapegoat" % [a.id, b.id, s]
	elif a_ev and b_ev:
		# "Did not share" tells the town one of them is evil, so it's only for when the town is nearly sure of one already: then it makes the other
		# look good (Michael, Dec 29; docs/roles/magistrate.md, Part 3).
		var lost: Array = [a, b].filter(func(m): return load("res://sim/invented_sightings.gd").nearly_sure(w, m.id))
		same = lost.size() != 1
		why = "claimed %s and %s, both evil, were on the same side" % [a.id, b.id] if same else "claimed %s and %s, both evil, were on different sides, the town being nearly sure of %s" % [a.id, b.id, lost[0].id]
	else:
		# Two good people and nobody to frame: push along a suspicion the town already has, or pass as honest (Michael, Dec 29).
		var rank: Array = load("res://sim/storyteller.gd").town_rank(w)
		var doubted: Array = [a.id, b.id].filter(func(id): return load("res://sim/storyteller.gd").is_suspected(rank, id))
		same = doubted.is_empty()
		why = "claimed %s and %s were on the same side, as an honest answer would be" % [a.id, b.id] if same else "claimed %s and %s were on different sides, the town already suspecting %s" % [a.id, b.id, doubted[0]]
	return {
		"entry": {"data": {"nominator": a.id, "nominee": b.id, "same": same}, "text": _spoken_text(w, a.id, b.id, same)},
		"why": why,
	}


func fake_medium_reading(w, _n, dd, s: String, _sg, _d, _goods: Array, _other: Callable, e: Dictionary, _demon_implicated: bool) -> Dictionary:
	var r_day: int = int(e.get("day", -1))
	if r_day < min_gift_day:
		return {}
	var nom: Dictionary = first_eligible_nomination(w, r_day, dd.id)
	if nom.is_empty():
		return {}
	var a_id: String = nom["nominator"]
	var b_id: String = nom["nominee"]
	var frames_sg: bool = (a_id == s or b_id == s)
	var same: bool = false if frames_sg else true
	e["data"] = {"nominator": a_id, "nominee": b_id, "same": same}
	e["text"] = _spoken_text(w, a_id, b_id, same)
	return {"entry": e, "why": "made up a reading from the late Magistrate %s that %s and %s %s an alignment" % [dd.id, a_id, b_id, "shared" if same else "did not share"], "frames": frames_sg}


## The other answer on the same nomination (FabricationCheck: a better lie; playtest 26532).
func bluff_alternatives(w, _n, _plan: Dictionary, _s: String, _mate, entry: Dictionary) -> Array:
	var d: Dictionary = entry.get("data", {})
	var a: String = str(d.get("nominator", ""))
	var b: String = str(d.get("nominee", ""))
	var same: bool = not bool(d.get("same", true))
	return [{"entry": {"data": {"nominator": a, "nominee": b, "same": same}, "text": _spoken_text(w, a, b, same)}, "why": "reports %s -> %s same=%s instead" % [a, b, str(same)]}]
