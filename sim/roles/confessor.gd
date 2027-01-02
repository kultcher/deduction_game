## Confessor role definition and simulation hooks.
##
## Shape: CONFESSOR. The rework (docs/design/confessor_rework.md; Michael, Nov 22 and 28): each
## night from Night 1 it summons one living person, chosen in the moment and never the same one
## two nights running, to a place: the summoned's workplace or one of its two haunts, a third
## each (Tuning.Roles.CONFESSOR_SUMMON_WORKPLACE). Both walk there. A good soul is learnt as
## good; otherwise it forgets whose confession it heard, but knows where (Marked forgets at the
## usual chance). The summoned goes in a trance: it believes it stayed home, and says so. An evil
## soul summoned still does its own night action after. The reading: {target, good, loc} or
## {forgot, loc}. Resolves before the Demon's kill.
extends "res://sim/role_def.gd"

var request_refuse_line: String = ""


func _init() -> void:
	id = "confessor"
	display_name = "Confessor"
	align = "good"
	kind = "info"
	status = "experimental"   # Michael, Dec 26
	tags = ["ongoing_info", "evil_id", "night_walker"]
	min_gift_day = 1
	night_walk = true
	marked_registers = true
	desc = "Each night (not Night 0), summons one living person to confess at their workplace or one of their haunts. If the summoned person is good, the Confessor learns this. If they are evil, the Confessor forgets who they summoned. The summoned person is Entranced and does not remember being summoned."
	shape = "CONFESSOR"
	request_refuse_line = "The confessional is secret and inviolable; I can take no direction on whose door I visit."


func is_valid_gift_time(observed_at: Dictionary) -> bool:
	return int(observed_at.get("day", -1)) >= min_gift_day and str(observed_at.get("phase", "")) == "night"


func is_ongoing_info() -> bool:
	return true


func pick_targets(w, n, _mind):
	# Never the one summoned last night (Michael, Nov 28); again later is fine.
	var candidates: Array = w.living().filter(func(m): return m != n and m.id != n.confessor_last)
	if candidates.is_empty():
		return ""
	var visited: Array = n.confessor_visited
	var unvisited: Array = candidates.filter(func(m): return not (m.id in visited))
	var chosen = w.pick(unvisited) if not unvisited.is_empty() else w.pick(candidates)
	if chosen == null:
		return ""
	if not (chosen.id in visited):
		visited.append(chosen.id)
	n.confessor_last = chosen.id
	return chosen.id


## Where the summons meets (Michael, Nov 28): the summoned's workplace a third of the time
## (CONFESSOR_SUMMON_WORKPLACE), else one of its two haunts, evenly; whichever of them it has.
func summons_place(w, t) -> String:
	var C = content()
	var work: String = str(t.work) if C.LOCATIONS.has(str(t.work)) else ""
	var haunts: Array = t.haunts.filter(func(h): return C.LOCATIONS.has(str(h)))
	if work != "" and (haunts.is_empty() or w.rng.randf() < Tuning.Roles.CONFESSOR_SUMMON_WORKPLACE):
		return work
	if not haunts.is_empty():
		return str(w.pick(haunts))
	return ""


## Whether `n` saw nobody on `night`, since it forgot who came to it: "Confessor can get a night sighting even when they forget who they saw. We should
## probably disable Confessor night sightings for those nights" (Michael, Jan 1; playtest 79944). A real one is given no glimpse then
## (World._night_sightings). Evil that says it forgot keeps back what it saw that night and makes nothing up, so it doesn't stand out.
static func saw_nobody(n, night: int) -> bool:
	return n.info_log.any(func(e): return str(e.get("role", "")) == "confessor" and int(e.get("day", -1)) == night \
		and bool(e.get("data", {}).get("forgot", false)) and not e.get("disowned", false))


func score_gift_request(_w, _n, _targets: Array, _top: String, parts: Dictionary, _mind) -> void:
	parts["confessor_secret"] = -9999.0


func counter_gift_request(_w, _n, _targets: Array, _top: String) -> String:
	return request_refuse_line


func short_text(d: Dictionary, _src: String, nm: Callable) -> String:
	if bool(d.get("forgot", false)):
		return "Forgot who came"   # (Michael, Dec 30)
	return "%s: good" % nm.call(str(d.get("target", "")))


## The reading in the speaker's voice (Herald's keys `confessor_reading_remembered` and
## `_forgotten`, slots `name` and `place`), or the plain wording where its voice has no line yet,
## or the reading names no place.
func _spoken_text(d: Dictionary, nm: Callable, speaker: String = "") -> String:
	var loc: String = str(d.get("loc", ""))
	var place: String = content().loc_name(loc) if loc != "" else ""
	var at: String = (" at %s" % place) if place != "" else ""
	var Dialogue = load("res://sim/dialogue.gd")
	if bool(d.get("forgot", false)):
		var plain_f: String = "I heard a confession%s in the dark hours, but I cannot remember who came to me." % at
		return Dialogue.voice_line(speaker, "confessor_reading_forgotten", plain_f, {"place": place}) if speaker != "" and place != "" else plain_f
	var who: String = nm.call(str(d.get("target", "")))
	var plain: String = "I heard %s's confession%s: their heart was pure and their spirit good." % [who, at]
	return Dialogue.voice_line(speaker, "confessor_reading_remembered", plain, {"name": who, "place": place}) if speaker != "" and place != "" else plain


## The reading without its own "in the night", for a sentence that has already said which night: "Last night, I heard a confession at
## the mill in the night" (Michael, Jan 1; playtest 79944, Nisha).
static func without_night(body: String) -> String:
	for said in [", in the night", " in the night", " in the dark hours", " during the night"]:
		body = body.replace(said, "")
	return body


## Passed on, only what was read, never the reader's own flourish: gossip had "Disappointingly pure,
## as it happens" (playtest 84166, note 2), and a relay "…in the night. they don't remember who"
## (playtest 38229, note 3).
func retold_text(w, e: Dictionary) -> String:
	var d: Dictionary = e.get("data", {})
	if not bool(d.get("forgot", false)) and str(d.get("target", "")) == "":
		return super(w, e)
	return _spoken_text(d, func(id: String) -> String: return w.by_id[id].name if w.by_id.has(id) else id)


func generate_reading(w, n, ctx: Dictionary, _mind) -> Dictionary:
	if w.day < min_gift_day:
		return {}
	var target_id: String = ctx.get("confessor_t", "")
	if target_id == "" or not w.by_id.has(target_id):
		return {}
	var target = w.by_id[target_id]
	var broken: bool = n.gift_broken()
	var is_evil: bool = target.is_evil()
	var reg_evil: bool = is_evil
	var marked_triggered: bool = false

	# One roll, as everywhere else: the Storyteller's per-lean Marked rate (batch 5), or the world's
	# own MARKED_EVIL_CHANCE with it off.
	var st = w.storyteller
	if target.secret_mod == "marked" and not is_evil and (st.registers_evil(w, n, target) if st != null else w.registers_evil(target)):
		reg_evil = true
		marked_triggered = true

	var forgot: bool = reg_evil
	var why: String = ""

	if broken:
		why = "poisoned" if n.poisoned else "delusional"
		if not is_evil:
			forgot = true
		elif st != null and st.is_active():
			# Leaning evil (batch 5; Michael, Dec 7: "basically invert the readings"), an evil soul
			# is always remembered as good; otherwise 60% of the time, whether or not they've claimed a gift
			# (Michael, Dec 25: it always forgot one who hadn't, which made the reading right).
			forgot = not st.choose_chance(w, "confessor_broken", 0.6, true, {"for": n.id, "subject": target.id}, false, true, 1.0)
		else:
			forgot = not w.chance(0.6)
		if st != null and forgot != is_evil:
			st.note_reading(w, st.broken_cause(n), n, [target.id], "forgot" if forgot else "good", "forgot" if is_evil else "good")
	elif marked_triggered:
		why = "a Marked soul reads as evil"
		if st != null:
			st.note_reading(w, "marked", n, [target.id], "forgot", "good")

	var data: Dictionary = {}
	if forgot:
		data = {"forgot": true}
	else:
		data = {"target": target.id, "good": true}
	var loc: String = str(ctx.get("confessor_loc", ""))
	if loc != "":
		data["loc"] = loc

	var nm = func(id: String) -> String:
		return w.by_id[id].name if w.by_id.has(id) else id
	# Measured against the truth: a Marked soul read as evil (no memory) is a false reading.
	var is_true: bool = (forgot == is_evil)
	var entry: Dictionary = {
		"data": data,
		"true": is_true,
		"text": _spoken_text(data, nm, n.id),
	}
	if why != "":
		entry["why"] = why
	return entry


## A remembered confession speaks for the confessed: their spirit is good.
func clears(d: Dictionary) -> Array:
	if bool(d.get("forgot", false)) or str(d.get("target", "")) == "":
		return []
	return [str(d.get("target", ""))]


func uses_night_duty_alibi(_w, n, _nd: int, was_out: bool) -> bool:
	return (n.claim_public or n.max_tier >= 3) and ((n.role == "confessor" and was_out) or n.is_evil())


func night_duty_alibi(_w, n, nd: int, was_out: bool, block: String, mind, block_name_fn: Callable) -> Dictionary:
	if not uses_night_duty_alibi(_w, n, nd, was_out):
		return {}
	return {
		"handled": true,
		"line": mind.say_voiced(n, "duty_confessor", "I was abroad hearing a confession on %s." % block_name_fn.call(block), {"block": block_name_fn.call(block)}),
		"fact": {
			"kind": "alibi",
			"subject": [n.id],
			"home": false,
			"day": nd,
			"phase": 3,
			"source": n.id,
			"duty": "confession",
			"block": block,
			"text": "%s says they were abroad hearing a confession on %s on night %d." % [n.name, block_name_fn.call(block), nd],
		},
		"vantage": block,
		"how": "street",
	}


func pressed_night_line(_w, _n, fact: Dictionary, _night: int, when: String, alternate: bool, block_name_fn: Callable) -> String:
	var bname: String = block_name_fn.call(fact.get("block", ""))
	return ("I was abroad hearing a confession on %s %s; my account stands." if alternate else "I was abroad hearing a confession on %s %s.") % [bname, when]


func pressed_night_slots(_w, _n, fact: Dictionary, _night: int, when: String, block_name_fn: Callable) -> Dictionary:
	return {"block": block_name_fn.call(fact.get("block", "")), "when": when}


func generate_bluff_reading(w, n, _plan: Dictionary, s: String, mate, _asked: Array) -> Dictionary:
	if w.day < min_gift_day:
		return {}
	var nm = func(id: String) -> String:
		return w.by_id[id].name if w.by_id.has(id) else id
	var data: Dictionary = {}
	var why: String = ""
	# Michael, Nov 18: a Minion tries to vouch for its Demon; a Demon or Scion tilts toward
	# blending in, by vouching for a good soul the town already trusts. A Minion blends in now and
	# then too, about one time in three (Michael, Dec 24): when its first reading always cleared the
	# Demon, a doubtful Confessor's first name gave the Demon away.
	# Each soul once: the same name night after night would give it away.
	var Evil = load("res://sim/evil.gd")
	var vouched: Array = []
	for e in n.info_log:
		if e.get("fake", false) and e.get("role", "") == "confessor" and e.get("data", {}).has("target"):
			vouched.append(str(e["data"]["target"]))
	var demon = w.by_id.get(w.demon_id)
	var trusted = Evil.most_trusted_good(w, [n.id, s] + vouched)
	var leans: bool = Evil.blends_in(w, n)
	if trusted != null and w.chance(1.0 - Tuning.Evil.BLUFF_BLEND_PROB if leans else Tuning.Evil.BLUFF_BLEND_PROB):
		data = {"target": trusted.id, "good": true}
		why = "vouched for %s, a good soul the town trusts, to pass as an honest Confessor" % trusted.id
	elif not leans and demon != null and demon != n and demon.alive and not (demon.id in vouched):
		data = {"target": demon.id, "good": true}
		why = "cleared %s, its Demon, as good" % demon.id
	elif mate != null and mate != n and mate.alive and not (mate.id in vouched):
		data = {"target": mate.id, "good": true}
		why = "cleared %s, a fellow evil, as good" % mate.id
	elif w.chance(0.5):
		data = {"forgot": true}
		why = "claimed to have forgotten whom they visited"
	else:
		var goods: Array = w.living_good().filter(func(m): return m.id != s and m != n and not (m.id in vouched))
		var tgt = w.pick(goods) if not goods.is_empty() else null
		if tgt != null:
			data = {"target": tgt.id, "good": true}
			why = "vouched for %s, to seem like any other Confessor" % tgt.id
		else:
			data = {"forgot": true}
			why = "claimed to have forgotten whom they visited"
	# The place, as a real summons names one (the rework): a vouch names one of the vouched
	# soul's own places; a forgotten confession names one of the scapegoat's, which narrows the
	# town's eye to those who use it.
	var placed = w.by_id.get(str(data.get("target", ""))) if data.has("target") else w.by_id.get(s)
	var loc: String = summons_place(w, placed) if placed != null else ""
	if loc != "":
		data["loc"] = loc
		if not data.has("target") and placed != null:
			why += ", at %s, a place of %s's" % [content().loc_name(loc), placed.id]
	var entry: Dictionary = {
		"data": data,
		"text": _spoken_text(data, nm, n.id),
	}
	return {"entry": entry, "why": why}


## Someone good who works or idles on that block, so the summons puts it there.
func bluff_reading_at(w, n, block: String) -> Dictionary:
	var C = content()
	# Each soul once, as for its nightly ones.
	var named: Array = n.info_log.filter(func(e): return str(e.get("role", "")) == "confessor").map(func(e): return str(e.get("data", {}).get("target", "")))
	for t in w.shuffled(w.living_good().filter(func(m): return m != n and not (m.id in named))):
		for l in [t.work] + t.haunts:
			if C.LOCATIONS.has(str(l)) and str(C.LOCATIONS[str(l)].get("block", "")) == block:
				var data: Dictionary = {"target": t.id, "good": true, "loc": str(l)}
				return {"entry": {"data": data, "text": _spoken_text(data, func(id): return w.by_id[id].name, n.id)}, "why": "vouched for %s, whose place is where it was seen" % t.id}
	return {}


func fake_medium_reading(w, _n, dd, _s: String, _sg, d, _goods: Array, _other: Callable, e: Dictionary, demon_implicated: bool) -> Dictionary:
	var nm = func(id: String) -> String:
		return w.by_id[id].name if w.by_id.has(id) else id
	var data: Dictionary = {}
	var why: String = ""
	if d != null and d.alive and demon_implicated and w.chance(0.6):
		data = {"target": d.id, "good": true}
		why = "made up a reading from the late Confessor %s that cleared %s, the Demon" % [dd.id, d.id]
	else:
		data = {"forgot": true}
		why = "made up a reading from the late Confessor %s that couldn't remember their last visit" % dd.id
	# A place, as the late Confessor's real readings named one: one of the cleared soul's, or
	# else one of the scapegoat's (as a living bluffer's).
	var placed = d if data.has("target") else _sg
	var loc: String = summons_place(w, placed) if placed != null and placed is Object else ""
	if loc != "":
		data["loc"] = loc
	e["data"] = data
	e["text"] = _spoken_text(data, nm, dd.id)
	return {"entry": e, "why": why, "frames": false}
