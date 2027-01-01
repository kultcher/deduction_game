## Psychologist role definition and simulation hooks.
##
## Reworked for Chunk 4: Each night from Night 1 (`min_gift_day = 1`), evaluates the
## eligible statements (gift readings, night sightings, and night home alibis; never
## bare role claims or opinions) that the Psychologist heard directly that day in
## public or private conversation:
##   - fewer than 2 eligible statements heard -> produces no reading (`{}`), whether the gift is working, broken or a bluff:
##     silence on one statement would say it was false (Michael, Dec 30; docs/roles/psychologist.md).
##   - >= 2 eligible statements heard and 0 lies/misreads -> reports `mode == "none_false"`
##     ("none of the statements I heard on day D were a lie or misread"), linkable in the
##     Workshop to bolster Day-D evidence and challengeable if contradicted.
##   - >= 1 lie/misread and >= 2 eligible statements heard -> reports `mode == "pair"`
##     naming two statements heard that day, at least one of which was a lie or misread. The Storyteller picks the other (_beside).
## Legacy `{"subject", "trusts", "suspects"}` payloads remain supported in `short_text`
## and `LiveAssessment` so existing fixture tests stay backward-compatible.
extends "res://sim/role_def.gd"

const Evidence = preload("res://workshop/live_evidence.gd")
const STATEMENTS_NEEDED := 2   # to read at all: what a pair takes, not a tuned value


static func _c():
	return load("res://sim/content.gd")


func _init() -> void:
	id = "psychologist"
	display_name = "Psychologist"
	align = "good"
	kind = "info"
	min_gift_day = 1
	tags = ["ongoing_info", "evil_id"]
	desc = "Each night (not the night before you arrived), learns either two statements they heard directly that day (at least one of which was a lie or misreading), or that none of the eligible statements they heard that day were false."
	shape = "PSYCH_STATEMENTS"
	conversation_nudge = Tuning.Roles.PSYCHOLOGIST.conversation_nudge


func short_text(d: Dictionary, _src: String, nm: Callable) -> String:
	if d.has("subject"):
		return "%s trusts %s, suspects %s" % [nm.call(d.get("subject", "")), nm.call(d.get("trusts", "")), nm.call(d.get("suspects", ""))]
	var mode: String = str(d.get("mode", ""))
	var dh: int = int(d.get("day_heard", 1))
	if mode == "none_false":
		return "Day %d: nothing false heard" % dh
	if mode == "pair":
		var stmts: Array = d.get("statements", [])
		if stmts.size() == 2:
			return "Day %d: %s / %s said something false" % [dh, nm.call(str(stmts[0].get("source", ""))), nm.call(str(stmts[1].get("source", "")))]
	return "Psychologist reading"


static func build_statement_record(w, speaker_id: String, raw_fact: Dictionary, is_false: bool, false_why: String = "", summary_clause: String = "") -> Dictionary:
	var norm: Dictionary = Evidence.normalize_card(raw_fact)
	var kind_s: String = str(raw_fact.get("kind", ""))
	var obs_day: int = int(raw_fact.get("day", w.day))
	var obs_phase: int = int(raw_fact.get("phase", 3 if kind_s == "info" else -1))
	var clause: String = summary_clause
	if clause == "":
		clause = _default_summary(w, speaker_id, raw_fact)
	var pub_stmt: Dictionary = {
		"fact_id": str(norm.get("id", "")),
		"kind": kind_s,
		"source": speaker_id,
		"subject": raw_fact.get("subject", []).duplicate(),
		"day": obs_day,
		"phase": obs_phase,
		"role": str(raw_fact.get("role", "")),
		"data": raw_fact.get("data", {}).duplicate(true) if raw_fact.get("data") is Dictionary else {},
		"block": str(raw_fact.get("block", "")),
		"home": bool(raw_fact.get("home", false)),
		"summary": clause,
		"text": str(raw_fact.get("text", "")),
	}
	return {
		"day_heard": w.day,
		"fact_id": pub_stmt["fact_id"],
		"is_false": is_false,
		"false_why": false_why,
		"public_stmt": pub_stmt,
		"card_fact": raw_fact.duplicate(true),
	}


static func _default_summary(w, speaker_id: String, raw_fact: Dictionary) -> String:
	var C = _c()
	var spk_name: String = w.by_id[speaker_id].name if w.by_id.has(speaker_id) else speaker_id
	var k: String = str(raw_fact.get("kind", ""))
	if k == "info":
		var role_id: String = str(raw_fact.get("role", ""))
		var rn: String = C.role_name(role_id) if role_id != "" else "gift"
		var rdef = C.role_def(role_id) if role_id != "" else null
		var period: String = "day" if (rdef != null and rdef.day) else "night"
		return "%s's %s reading (%s %d)" % [spk_name, rn, period, int(raw_fact.get("day", 0))]
	if k == "sighting":
		var who_id: String = str(raw_fact.get("subject", [""])[0])
		var who_nm: String = w.by_id[who_id].name if w.by_id.has(who_id) else who_id
		return "%s saying they saw %s on %s (night %d)" % [spk_name, who_nm, C.block_name(str(raw_fact.get("block", ""))), int(raw_fact.get("day", 1))]
	if k == "alibi":
		return "%s saying they stayed home on %s (night %d)" % [spk_name, C.block_name(str(raw_fact.get("block", ""))), int(raw_fact.get("day", 1))]
	return "%s's statement" % spk_name


static func record_heard(w, listener, speaker_id: String, raw_fact: Dictionary, is_false: bool, false_why: String = "", summary_clause: String = "") -> void:
	var C = _c()
	if listener == null or speaker_id == "" or speaker_id == listener.id:
		return
	var k: String = str(raw_fact.get("kind", ""))
	if k not in ["info", "sighting", "alibi"]:
		return
	if k == "info":
		var rname: String = str(raw_fact.get("role", ""))
		if rname == "" or (rname == "medium" and raw_fact.get("data", {}).get("item", {}).get("type", "") == "suspicion"):
			return
		if raw_fact.get("data", {}).has("subject") and rname == "psychologist":
			return
	elif k == "sighting":
		if int(raw_fact.get("phase", -1)) != C.NIGHT:
			return
	elif k == "alibi":
		if not bool(raw_fact.get("home", false)) or int(raw_fact.get("phase", -1)) != C.NIGHT:
			return
	var rec: Dictionary = build_statement_record(w, speaker_id, raw_fact, is_false, false_why, summary_clause)
	var fid: String = str(rec.get("fact_id", ""))
	if fid == "":
		return
	for prev in listener.heard_statements:
		if int(prev.get("day_heard", -1)) == w.day and str(prev.get("fact_id", "")) == fid:
			return
	listener.heard_statements.append(rec)


static func companion_facts(w, psych_npc, entry: Dictionary, via_override: String = "") -> Array:
	var out: Array = []
	# A Night Watch's own face goes with the report that tells of it (Michael, Dec 28). Before the town, OwnFace.tell_now adds it.
	var face: Dictionary = load("res://sim/own_face.gd").of_reading(w, psych_npc, entry) if not entry.get("shared", false) else {}
	if not face.is_empty():
		if via_override != "":
			face["via"] = via_override
		return [face]
	if str(entry.get("role", "")) != "psychologist":
		return out
	var d: Dictionary = entry.get("data", {})
	if str(d.get("mode", "")) != "pair":
		return out
	var via_id: String = via_override if via_override != "" else psych_npc.id
	var via_nm: String = w.by_id[via_id].name if w.by_id.has(via_id) else via_id
	for st in d.get("statements", []):
		if not (st is Dictionary):
			continue
		var k: String = str(st.get("kind", ""))
		var src_id: String = str(st.get("source", ""))
		if k not in ["info", "sighting", "alibi"] or not w.by_id.has(src_id):
			continue
		var f: Dictionary = {
			"kind": k,
			"source": src_id,
			"subject": st.get("subject", []).duplicate(),
			"day": int(st.get("day", 1)),
			"via": via_id,
			"text": str(st.get("text", "")),
		}
		if int(st.get("phase", -1)) >= 0:
			f["phase"] = int(st.get("phase", -1))
		if k == "info":
			f["role"] = str(st.get("role", ""))
			f["data"] = st.get("data", {}).duplicate(true)
		elif k == "sighting":
			f["block"] = str(st.get("block", ""))
		elif k == "alibi":
			f["block"] = str(st.get("block", ""))
			f["home"] = true
		if f["text"] == "":
			f["text"] = _default_summary(w, src_id, f)
		if not str(f["text"]).begins_with("Via "):
			f["text"] = "Via %s: %s" % [via_nm, str(f["text"])]
		out.append(f)
	return out


static func _pair_reading_dict(day_heard: int, a: Dictionary, b: Dictionary, is_true: bool, why_false: String = "") -> Dictionary:
	var pa: Dictionary = a["public_stmt"].duplicate(true)
	var pb: Dictionary = b["public_stmt"].duplicate(true)
	var out: Dictionary = {
		"data": {
			"mode": "pair",
			"day_heard": day_heard,
			"statements": [pa, pb],
		},
		"true": is_true,
		"text": "I learned that at least one of these two statements from day %d was a lie or misreading: %s; or %s" % [day_heard, str(pa.get("summary", "")), str(pb.get("summary", ""))],
	}
	if not is_true and why_false != "":
		out["why"] = why_false
	return out


static func _none_false_dict(day_heard: int, is_true: bool, why_false: String = "") -> Dictionary:
	var out: Dictionary = {
		"data": {
			"mode": "none_false",
			"day_heard": day_heard,
		},
		"true": is_true,
		"text": "I learned that none of the information I heard on day %d was a lie or misread" % day_heard,
	}
	if not is_true and why_false != "":
		out["why"] = why_false
	return out


func generate_reading(w, n, _ctx: Dictionary, _mind) -> Dictionary:
	if w.day < 1:
		return {}
	var todays: Array = n.heard_statements.filter(func(x): return int(x.get("day_heard", -1)) == w.day)
	if todays.size() < STATEMENTS_NEEDED:
		return {}
	var falses: Array = todays.filter(func(x): return bool(x.get("is_false", false)))
	var trues: Array = todays.filter(func(x): return not bool(x.get("is_false", false)))
	var broken: bool = n.gift_broken()
	if not broken:
		if falses.is_empty():
			return _none_false_dict(w.day, true)
		var chosen_f: Dictionary = w.pick(falses)
		var chosen_other: Dictionary = _beside(w, n, chosen_f, todays)
		var pair_arr: Array = w.shuffled([chosen_f, chosen_other])
		return _pair_reading_dict(w.day, pair_arr[0], pair_arr[1], true)
	# Broken (Poisoned or Delusional): can report two true statements, two lies, or a false "none_false".
	var b_why: String = "poisoned" if n.poisoned else "delusional"
	var st = w.storyteller
	if st != null and st.is_active() and trues.size() >= 2:
		# Leaning evil (batch 5; Michael, Dec 7): two true statements, the weightiest, so the doubt
		# falls on honest words that matter. Otherwise this half the time, else as before.
		var opt = st.choose_mistaken(w, "psychologist_broken", ["two_true"], ["as_before"], {"for": n.id})
		if str(opt) == "two_true":
			var pair: Array = weightiest(w, trues, st)
			st.note_reading(w, st.broken_cause(n), n, pair.map(func(x): return str(x.get("public_stmt", {}).get("source", ""))), "pair", "both true")
			return _pair_reading_dict(w.day, pair[0], pair[1], false, b_why)
	if not falses.is_empty() and w.chance(0.4):
		return _none_false_dict(w.day, false, b_why)
	if trues.size() >= 2 and (falses.is_empty() or w.chance(0.65)):
		var sh_t: Array = w.shuffled(trues)
		return _pair_reading_dict(w.day, sh_t[0], sh_t[1], false, b_why)
	var sh_all: Array = w.shuffled(todays)
	var has_f: bool = bool(sh_all[0].get("is_false", false)) or bool(sh_all[1].get("is_false", false))
	return _pair_reading_dict(w.day, sh_all[0], sh_all[1], has_f, "" if has_f else b_why)


## What goes beside the false statement `f` in a working one's pair, of `todays` (Michael, Dec 30; docs/roles/psychologist.md): something true that
## the town can check, so that the lie can be found. Leaning evil, something true that nobody can back up, from whoever the town trusts most
## nearly as much as the one who said `f`, so that either could be the lie; never the same person, who would be caught. Any other if nothing fits.
static func _beside(w, n, f: Dictionary, todays: Array) -> Dictionary:
	var others: Array = todays.filter(func(x): return str(x.fact_id) != str(f.fact_id))
	var st = w.storyteller
	if st == null or not st.is_active():
		return w.pick(others)
	var fits: Array = others.filter(func(x): return not x.is_false)
	if st.lean == st.EVIL:
		var liar: String = str(f.public_stmt.source)
		var elsewhere: Array = others.filter(func(x): return str(x.public_stmt.source) != liar)
		if not elsewhere.is_empty():
			others = elsewhere   # with nothing that fits, too (Codex on #1730)
		fits = elsewhere.filter(func(x): return not x.is_false and not can_check(w, x))
		var rank: Array = st.town_rank(w)
		var apart: Callable = func(x): return absi(rank.find(str(x.public_stmt.source)) - rank.find(liar))
		var nearest: int = fits.map(apart).min() if not fits.is_empty() else 0
		fits = fits.filter(func(x): return apart.call(x) == nearest)
	else:
		fits = fits.filter(func(x): return can_check(w, x))
	return st.choose(w, "psychologist_pair", fits if not fits.is_empty() else others, Callable(), {"for": n.id})


## Whether `m` has said they were out that night: plainly, by confessing the errand (Codex on #1730), or by the duty that took them.
static func _owned_up(m, night: int) -> bool:
	var Podium = load("res://sim/mind_podium.gd")
	var said: Dictionary = m.dialogue_memory.get("night_accounts", {}).get(str(night), {})
	return Podium.admitted_before(m, night) or Podium.confessed_before(m, night) or (str(said.get("kind", "")) == "sighting" and m.id in said.get("subject", []))


## Whether anyone but its speaker already has good reason to believe a true statement (`x`, as record_heard keeps it), so that the town could bear
## it out: a sighting someone else had too, or that the person seen has owned up to; a night at home someone watched; a reading that agrees
## with another person's, or that names someone since shown good or evil.
static func can_check(w, x: Dictionary) -> bool:
	var ps: Dictionary = x.public_stmt
	var night: int = int(ps.day)
	var others: Array = w.living_good().filter(func(m): return m.id != str(ps.source))
	var holds: Callable = func(kind: String, who: String, block: String = "") -> bool:
		return others.any(func(m): return m.id != who and m.beliefs.any(func(b): return str(b.get("kind", "")) == kind and str(b.get("who", "")) == who \
			and int(b.get("day", -1)) == night and int(b.get("phase", -1)) == _c().NIGHT and not b.get("fake", false) and (block == "" or str(b.get("block", "")) == block)))
	var seen: Callable = func(who: String, block: String) -> bool:
		return holds.call("saw", who, block) or _owned_up(w.by_id[who], night)
	match str(ps.kind):
		"sighting":
			return seen.call(str(ps.subject[0]), str(ps.block))
		"alibi":
			return holds.call("stayed_in", str(ps.source))
	var Gifts = load("res://sim/gifts.gd")
	var e: Dictionary = {"role": ps.role, "data": ps.data, "day": night}
	var known: Callable = func(id): return load("res://sim/fabrication_check.gd").publicly_innocent(w, str(id)) or load("res://sim/taking_stock.gd").revealed_evil(w, str(id))
	if Gifts.seen_out(e).any(func(who): return seen.call(str(who), str(ps.data.get("block", "")))) or Gifts.subjects(e).any(known):
		return true
	var points: Array = Gifts.implicated(e)
	var frees: Array = Gifts.clears(e)
	return others.any(func(m): return m.info_log.any(func(o): return o.get("shared", false) and not o.get("disowned", false) \
		and (Gifts.implicated(o).any(func(id): return id in points) or Gifts.clears(o).any(func(id): return id in frees))))


## The two weightiest of `stmts` (batch 5): a gift's reading outweighs a sighting, a sighting
## an alibi, and words that point at an evil soul (a reading naming one, a sighting of one out)
## outweigh the rest. Ties are the Storyteller's draw.
static func weightiest(w, stmts: Array, st) -> Array:
	return by_weight(w, stmts, st).slice(0, 2)


## All of `stmts` in that order. `draws` has the stream the ties are drawn from: the Storyteller, or the world for evil's own choice.
static func by_weight(w, stmts: Array, draws) -> Array:
	var Gifts = load("res://sim/gifts.gd")
	var scored: Array = []
	for x in stmts:
		var ps: Dictionary = x.get("public_stmt", {})
		var k: String = str(ps.get("kind", ""))
		var sc: float = 2.0 if k == "info" else (1.0 if k == "sighting" else 0.0)
		var named: Array = []
		if k == "info":
			named = Gifts.implicated(x.get("card_fact", {}))
		elif k == "sighting":
			named = ps.get("subject", [])
		if named.any(func(id): return w.by_id.has(str(id)) and w.by_id[str(id)].is_evil()):
			sc += 2.0
		scored.append([sc, draws.rng.randf(), x])
	scored.sort_custom(func(a, b): return a[0] > b[0] if a[0] != b[0] else a[1] < b[1])
	return scored.map(func(s): return s[2])


## Evil's bluff, from what was really said that day: the first of these that fits (Michael, Dec 30 and 31; docs/roles/psychologist.md, "Evil's side"):
##   1. usually, bus a teammate hanged that day or given up on (given_up): something false they said, beside a good person's words;
##   2. its frame's words, beside those of whoever the town trusts most, so that the doubt falls on the frame;
##   3. now and then, that nothing was false; never when a teammate's lie was among what it heard, since a caught lie would undo it;
##   4. two good people's words: those that hurt evil first, and readings before sightings.
func generate_bluff_reading(w, n, _plan: Dictionary, s: String, _mate, _asked: Array) -> Dictionary:
	if w.day < 1:
		return {}
	var Evil = load("res://sim/evil.gd")
	var todays: Array = n.heard_statements.filter(func(x): return int(x.get("day_heard", -1)) == w.day and w.by_id.has(_speaker(x)))
	if todays.size() < STATEMENTS_NEEDED:
		return {}   # as a real one, or its reading would give it away (Michael, Dec 30)
	var T: Dictionary = Tuning.Roles.PSYCHOLOGIST
	var good: Array = todays.filter(func(x): return not w.by_id[_speaker(x)].is_evil())
	var team_lies: Array = todays.filter(func(x): return bool(x.get("is_false", false)) and _speaker(x) != n.id and w.by_id[_speaker(x)].is_evil())
	var spent: Array = team_lies.filter(func(x): return _speaker(x) == str(w.executed_today) or given_up(w, n, w.by_id[_speaker(x)]))
	if not spent.is_empty() and not good.is_empty() and w.decision_roll(n, "psychologist_bus", T.bluff_bus_chance, {"lies": spent.size()}):
		var lie: Dictionary = w.pick(spent)
		var bused = w.by_id[_speaker(lie)]
		var r: Dictionary = _bluff_pair(w, lie, w.pick(good), "named a lie told by %s, its own teammate, who was %s, to look like a real Psychologist" % [bused.id, "hanged that day" if bused.id == str(w.executed_today) else "past saving"])
		r.entry["bused"] = bused.id   # meant to be suspected: FabricationCheck.assess doesn't count it against the lie
		return r
	var framed: Array = todays.filter(func(x): return _speaker(x) == s)
	if s != "" and not framed.is_empty():
		var first: Dictionary = w.pick(framed)
		var beside: Array = good.filter(func(x): return _speaker(x) != s)
		if beside.is_empty():
			beside = todays.filter(func(x): return str(x.fact_id) != str(first.fact_id))
		# What evil can see of the town's trust: the least talk against the speaker.
		var heat: Callable = func(x): return Evil.public_heat(w, w.by_id[_speaker(x)])
		var least: float = beside.map(heat).min()
		return _bluff_pair(w, first, w.pick(beside.filter(func(x): return heat.call(x) == least)), "named the words of %s, evil's scapegoat, as a likely lie" % s)
	var clean: float = T.bluff_none_false_day1 if w.day == 1 else T.bluff_none_false_later
	if team_lies.is_empty() and (good.size() < 2 or w.decision_roll(n, "psychologist_none_false", clean, {"day": w.day})):
		var e: Dictionary = _none_false_dict(w.day, false)
		e.erase("true")
		return {"entry": e, "why": "swore nobody lied on %s" % content().spoken_day(w.day)}
	if good.size() < 2:
		return {}   # a teammate's lie is out, and there aren't two good people's words to doubt instead: it says it has no reading
	var ranked: Array = by_weight(w, good, w)
	var others: Array = ranked.filter(func(x): return _speaker(x) != _speaker(ranked[0]))
	return _bluff_pair(w, ranked[0], others[0] if not others.is_empty() else ranked[1], "cast doubt on two good people's words from %s" % content().spoken_day(w.day))


static func _speaker(x: Dictionary) -> String:
	return str(x.get("public_stmt", {}).get("source", ""))


## A living teammate evil has given up on saving: a Minion the town is nearly sure of, as the Magistrate's bluff judges it (Beadle, Dec 31). Never the
## Demon, nor a Scion, who may yet take its place.
static func given_up(w, n, m) -> bool:
	return m != n and m.alive and m.is_evil() and m.id != w.demon_id and m.role != "scion" and load("res://sim/invented_sightings.gd").nearly_sure(w, m.id)


static func _bluff_pair(w, a: Dictionary, b: Dictionary, why: String) -> Dictionary:
	var two: Array = w.shuffled([a, b])
	var e: Dictionary = _pair_reading_dict(w.day, two[0], two[1], false)
	e.erase("true")
	return {"entry": e, "why": why}


func fake_medium_reading(w, _n, dd, s: String, _sg, _d, _goods: Array, _other: Callable, e: Dictionary, _demon_implicated: bool) -> Dictionary:
	var dh: int = maxi(1, int(e.get("day", 1)))
	e["data"] = {"mode": "none_false", "day_heard": dh}
	e["text"] = "I learned that none of the information I heard on day %d was a lie or misread" % dh
	return {"entry": e, "why": "made up a reading from the late Psychologist %s that swore nobody lied on %s, to protect a fellow evil" % [dd.id, content().spoken_day(dh)], "frames": false}
