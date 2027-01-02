## Contesting a relayed dead reading (Michael, Dec 21; sim/relay_contest.gd, MindMeeting._answer_relay).
## Checks:
##   - good: a living good soul the dead told a different reading answers the late relay before the
##     town, with no lie logged; it doubts the teller; the answer is logged with how the town sided;
##   - a listener the dead told nothing sides with the teller it trusts more;
##   - evil: an evil soul that talked with the dead may answer a true relay that points at evil, one
##     draw per soul, dead soul and night, remembered; the lie is logged with its reason, and the good
##     teller, told otherwise, doubts it;
##   - both answers read alike: the same line and the same card fields.
##   godot --headless --path . --script res://tools/test_relay_contest.gd
extends SceneTree

const Evil = preload("res://sim/evil.gd")
const C = preload("res://sim/content.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const Mind = preload("res://sim/mind.gd")
const Social = preload("res://sim/social.gd")
const RelayContest = preload("res://sim/relay_contest.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0
var contest_draw := 0.0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	var good_card: Dictionary = _good_contest()
	_evil_contest(good_card)
	print("Contesting a relayed dead reading: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _override(w) -> void:
	# The scoped decision draws (#1016): the invention's, the late relay's decision to speak, and
	# evil's draw to answer.
	w.decision_draw_override = func(_day, _phase, _who, topic, _target, _event, draw, _size):
		if topic in ["dead_invention", "late_relay"]:
			return 0.0
		if topic == "relay_contest":
			return contest_draw
		return draw


## The day-3 cast of test_dead_invention: a living evil soul, a dead good claimant with readings
## (its last one not told the town, nor to the evil soul), and at least two living good souls (the deal
## test_dead_invention finds). The
## evil soul's talk with the dead on its last day is injected in _good_contest, as there.
func _find_invention() -> Dictionary:
	return FixtureSeeds.search(3, func(g):
		var w = g.w
		for n in w.living().filter(func(x): return x.is_evil()):
			for dd in w.npcs:
				if dd.alive or dd.is_evil() or dd.claim_public or int(dd.death_day) < 1 or Evil.told_evil_of_gift(n, dd.id):
					continue
				if not (str(dd.role) in Evil.fitting_dead_gifts(w, n)) or w.living_good().filter(func(x): return x != n).size() < 2:
					continue
				# Setup only: the gift evil would say the dead confided is the dead's own, so a soul the
				# dead really told can answer (the contest's good side). The talk is injected as in _good_contest.
				var key: String = "%s:%s" % [n.id, dd.id]
				var saved = n.talked_with.get(dd.id, null)
				n.talked_with[dd.id] = int(dd.death_day)
				var had: bool = w.evil_plan.get("dead_inventions", {}).has(key)
				if not had:
					Evil.dead_invention(w, n)
				var rec: Dictionary = w.evil_plan.get("dead_inventions", {}).get(key, {})
				if not had:
					w.evil_plan.get("dead_inventions", {}).erase(key)
				if saved == null:
					n.talked_with.erase(dd.id)
				else:
					n.talked_with[dd.id] = saved
				if rec.is_empty() or str(rec["entry"].get("role", "")) != str(dd.role):
					continue
				var night: int = int(rec["entry"].get("day", -1))
				if dd.info_log.any(func(x): return x is Dictionary and str(x.get("role", "")) == str(dd.role) and int(x.get("day", -1)) == night and not RelayContest.same_data(x, rec["entry"])):
					return {"ok": true, "evil": n.id, "dead": dd.id, "rec": rec}
		return {}, 7, FixtureSeeds.SEEDS_FROM, 60)


## Good answers evil's invented relay. Returns the answer's card.
func _good_contest() -> Dictionary:
	var found: Dictionary = _find_invention()
	if found.is_empty():
		check(false, "a day-3 game where evil would say an unclaimed dead soul confided a reading in its own gift, which differs from the real one")
		return {}
	var w = found["g"].w
	_override(w)
	var n = w.by_id[found["evil"]]
	var dd = w.by_id[found["dead"]]
	# Injected: the two talked on the dead's last day. Play produces it (the Dec 21 cohort: 3 times in 20
	# seven-soul games) but too rarely for a bounded search (test_dead_invention).
	n.talked_with[dd.id] = int(dd.death_day)  # as the search found it
	# The very reading the search checked against the real one (drawn again, it may match it), with its draw coming up.
	found["rec"]["on"] = true
	w.evil_plan["dead_inventions"] = {"%s:%s" % [n.id, dd.id]: found["rec"]}
	var rec: Dictionary = Evil.dead_invention(w, n)
	if rec.is_empty() or str(rec.get("dead", "")) != dd.id:
		check(false, "an invention for the dead to tell (none fit: %s)" % str(rec))
		return {}
	var e: Dictionary = rec["entry"]
	var night: int = int(e.get("day", -1))
	var goods: Array = w.living_good().filter(func(x): return x != n)
	var knows = goods[0]
	var fresh = goods[1]
	# The dead's real reading that night, which differs from the invention (the search's condition).
	var real: Dictionary = {}
	for x in dd.info_log:
		if x is Dictionary and str(x.get("role", "")) == str(e.get("role", "")) and int(x.get("day", -1)) == night and not RelayContest.same_data(x, e):
			real = x.duplicate(true)
	# Injected: the dead telling it privately before dying, through the gossip delivery itself (play
	# produces private tellings; the search can't also require one to this listener).
	Social._deliver(w, dd, knows, {"kind": "reading", "entry": real, "about": "", "from": dd.id, "key": "reading:%d:%s" % [night, str(real["role"])]})
	# Nor has the fresh listener heard of that night already (reset for the test): in some deals the dead had told it too.
	for k in RelayContest.held_versions(fresh, dd.id, night, str(e.get("role", ""))):
		fresh.ledger.erase(k)
	# The fresh listener trusts the teller more than the answer (set for the test: the siding rule).
	fresh.npc_trust[n.id] = 0.9
	fresh.npc_trust[knows.id] = 0.3
	knows.npc_trust[n.id] = 0.5   # set for the test: in some deals it has none left to lose
	var trust_before: float = float(knows.npc_trust.get(n.id, 0.5))
	n.told_to.erase("town|late:%s:%d:%s" % [dd.id, night, str(e.get("role", ""))])
	n.silenced = false
	knows.silenced = false
	var lines: Array = []
	var facts: Array = []
	var mark: int = w.dlog.entries.size()
	MindMeeting._late_relay(w, n, lines, facts)
	check(lines.size() == 2, "the relay and an answer: %d lines" % lines.size())
	if lines.size() < 2 or facts.size() < 2:
		return {}
	check(dd.name in str(lines[1].get("text", "")) and "told me" in str(lines[1].get("text", "")), "the good listener answers: %s" % str(lines[1].get("text", "")))
	var f: Dictionary = facts[1]
	check(str(f.get("via", "")) == knows.id and str(f.get("contests", "")) == n.id and bool(f.get("public", false)), "the answer's card: its via the answerer, contesting the teller, before the town")
	var log: Array = w.dlog.entries.slice(mark)
	check(not log.any(func(x): return x.get("type", "") == "think" and x.get("actor", "") == knows.id and bool(x.get("data", {}).get("lie", false))), "no lie logged for the good answer")
	var rc: Array = log.filter(func(x): return x.get("type", "") == "relay_contest")
	check(rc.size() == 1 and not bool(rc[0].data.contester_evil) and not bool(rc[0].data.relay_true), "logged: a good answer to a false relay")
	check(float(knows.npc_trust.get(n.id, 0.5)) < trust_before, "the answerer doubts the teller (%.2f -> %.2f)" % [trust_before, float(knows.npc_trust.get(n.id, 0.5))])
	if rc.size() == 1:
		check(int(rc[0].data.sided.teller) >= 1, "a listener that trusts the teller more sides with the teller: %s" % str(rc[0].data.sided))
	# The relay just landed on every listener, so the fresh one already holds a version: it keeps it.
	var held_now: Array = RelayContest.held_versions(fresh, dd.id, night, str(e.get("role", "")))
	check(RelayContest.version_key(dd.id, e) in held_now, "the fresh listener holds the teller's version (it trusted the teller more)")
	fresh.npc_trust[n.id] = 0.3
	fresh.npc_trust[knows.id] = 0.9
	check(RelayContest.weigh(w, fresh, n, knows, dd, e, real) == "teller", "having taken the teller's version, it keeps it even trusting the answerer more now: first impressions stick (Lantern)")
	check(RelayContest.held_versions(fresh, dd.id, night, str(e.get("role", ""))).size() == 1, "and it holds one version, never both")
	# Forgotten (reset for the test), it weighs the two by trust alone.
	for k in held_now:
		fresh.ledger.erase(k)
	check(RelayContest.weigh(w, fresh, n, knows, dd, e, real) == "contester", "holding neither, trusting the answerer more, it sides with the answer")
	for k in RelayContest.held_versions(fresh, dd.id, night, str(e.get("role", ""))):
		fresh.ledger.erase(k)
	fresh.npc_trust[knows.id] = 0.3
	check(RelayContest.weigh(w, fresh, n, knows, dd, e, real) == "neither", "trusting both alike, it takes neither")
	fresh.npc_trust[n.id] = 0.9
	check(RelayContest.weigh(w, fresh, n, knows, dd, e, real) == "teller", "trusting the teller more, it sides with the teller")
	check(RelayContest.weigh(w, knows, n, w.living().filter(func(x): return x != knows and x != n)[0], dd, e, real) == "contester", "told that night's reading itself, it takes the version that matches")
	# A listener that heard the teller's version privately before keeps it, and now counts it as said
	# before the town (Codex on #1234). Injected: the private hearing, as gossip would deliver it.
	# The fresh listener again, its earlier checks done: it forgets both versions (reset for the test).
	if true:
		var p = fresh
		for k in RelayContest.held_versions(p, dd.id, night, str(e.get("role", ""))):
			p.ledger.erase(k)
		Mind.apply_info(w, p, dd, e, 0.5, n.id, false, false)
		var ke: String = RelayContest.version_key(dd.id, e)
		var before_pub: bool = _heard_public(p, ke)
		var wgt: float = float(p.ledger[ke].get("weight", 0.0)) if p.ledger.has(ke) else -1.0
		check(RelayContest.weigh(w, p, n, knows, dd, e, real) == "teller" and not before_pub and _heard_public(p, ke), "a version heard privately before is kept, and now marked as heard in public")
		check(absf(float(p.ledger[ke].get("weight", 0.0)) - wgt) < 0.0001, "with no weight added")
	return f


static func _heard_public(p, eid: String) -> bool:
	return p.ledger.has(eid) and p.ledger[eid].meta.get("workshop_receipts", {}).values().any(func(r): return bool(r.get("heard_in_public", false)))


## A cast for evil's answer: a dead good soul whose own reading for a night (in its info log, not
## told the town) pointed at evil, a living evil soul, and a living good soul to tell it. The evil soul's
## talk with the dead on or after that night is injected in _evil_contest.
func _find_true_relay() -> Dictionary:
	return FixtureSeeds.search(3, func(g):
		var w = g.w
		var evil: Array = w.living().filter(func(x): return x.is_evil())
		if evil.is_empty() or w.living_good().size() < 2:
			return {}
		# The teller (_evil_contest) still has some trust in the evil soul to lose.
		if float(w.living_good()[0].npc_trust.get(evil[0].id, 0.5)) < 0.2:
			return {}
		for dd in w.npcs:
			# Its own gift (claimed or not: it tells the teller privately, below).
			if dd.alive or dd.is_evil() or not C.has_readings(str(dd.role)):
				continue
			for e in dd.info_log:
				if str(e.get("role", "")) != str(dd.role) or not Evil.info_implicates(w, e):
					continue
				# A night it could have told someone of by its last day (Evil.invention_night).
				var nt: int = int(e.get("day", -1))
				if nt > Evil.invention_night(dd, int(dd.death_day), str(e.get("role", ""))):
					continue
				# Evil has something to say instead, by its own rules (setup only; whether it then says it is the draw's). Not in a gift that picks
				# its own date, like the Dowser's, nor while everyone it would accuse is one it's holding back from, nor clearing its Demon frame.
				var alt: Dictionary = RelayContest._evil_version(w, evil[0], dd, str(dd.role), nt)
				if alt.is_empty() or RelayContest.same_data(alt["entry"], e):
					continue
				return {"ok": true, "evil": evil[0].id, "dead": dd.id, "night": nt, "alt": alt}
		return {}, 7, FixtureSeeds.SEEDS_FROM, 40)


func _evil_contest(good_card: Dictionary) -> void:
	var found: Dictionary = _find_true_relay()
	if found.is_empty():
		check(false, "a day-3 game with a dead claimant's reading against evil and an evil soul that talked with it")
		return
	var w = found["g"].w
	_override(w)
	var m = w.by_id[found["evil"]]
	var dd = w.by_id[found["dead"]]
	var night: int = int(found["night"])
	var e: Dictionary = dd.info_log.filter(func(x): return int(x.get("day", -1)) == night and str(x.get("role", "")) == str(dd.role))[0]
	var teller = w.living_good()[0]
	# Injected: that reading untold to the town (its told mark cleared). Evil may only answer for a
	# night before its last talk with the dead (Codex on #1234), and a dead soul nearly always told
	# the town those earlier readings while alive: in the first 12 seven-soul deals on day 3, 0 of 8
	# such readings against evil were still untold, too few for a bounded search.
	if w.evil_plan.has("told_town"):
		w.evil_plan["told_town"].erase("%s:%d:%s" % [dd.id, night, str(e.get("role", ""))])
	# A talk on that night's own day comes before the reading: evil can't claim the dead told it
	# (Codex on #1234; Evil.invention_night).
	if w.evil_plan.has("relay_contests"):
		w.evil_plan.erase("relay_contests")
	m.talked_with[dd.id] = night
	m.silenced = false
	contest_draw = 0.0
	var early: Dictionary = RelayContest.find(w, w.living_good()[0], dd, e, true)
	check(early.is_empty() or str(early.get("who", "")) != m.id, "a talk on the reading's own day, before its night, gives evil nothing to answer with")
	if w.evil_plan.has("relay_contests"):
		w.evil_plan.erase("relay_contests")
	# Injected: the evil soul talked with the dead on its last day (as _good_contest).
	m.talked_with[dd.id] = int(dd.death_day)
	# Injected: the dead telling the teller its true reading privately before dying (the gossip delivery).
	Social._deliver(w, dd, teller, {"kind": "reading", "entry": e, "about": "", "from": dd.id, "key": "reading:%d:%s" % [night, str(e["role"])]})
	# No good soul the dead told otherwise, so good doesn't answer first (cleared for the test).
	for l in w.living():
		if l != teller and not l.is_evil():
			l.hearsay = l.hearsay.filter(func(h): return not (str(h.get("from", "")) == dd.id and str(h.get("via", "")) == dd.id))
	if w.evil_plan.has("relay_contests"):
		w.evil_plan.erase("relay_contests")
	m.silenced = false
	# The very answer the search found it has, as one it has settled on: drawn afresh, it finds nothing that fits about one time in four.
	w.evil_plan["dead_inventions"] = {"%s:%s" % [m.id, dd.id]: {"on": true, "night": night, "entry": found["alt"]["entry"], "why": str(found["alt"]["why"])}}
	contest_draw = 0.99
	var c0: Dictionary = RelayContest.find(w, teller, dd, e, true)
	check(c0.is_empty() or str(c0.get("who", "")) != m.id, "the draw says no: evil doesn't answer")
	check(w.evil_plan.get("relay_contests", {}).keys().any(func(k): return str(k).begins_with("%s:%s:" % [m.id, dd.id])), "the 'no' is remembered")
	contest_draw = 0.0
	c0 = RelayContest.find(w, teller, dd, e, true)
	check(c0.is_empty() or str(c0.get("who", "")) != m.id, "never drawn again for that soul and night")
	w.evil_plan.erase("relay_contests")
	var trust_before: float = float(teller.npc_trust.get(m.id, 0.5))
	var lines: Array = []
	var facts: Array = []
	var mark: int = w.dlog.entries.size()
	teller.told_to.erase("town|late:%s:%d:%s" % [dd.id, night, str(e.get("role", ""))])
	var told: bool = MindMeeting._offer_late(w, teller, dd, e, lines, facts)
	check(told and lines.size() == 2, "the true relay, and evil's answer: %d lines" % lines.size())
	if lines.size() < 2 or facts.size() < 2:
		return
	check(dd.name in str(lines[1].get("text", "")) and "told me" in str(lines[1].get("text", "")), "evil answers in good's words: %s" % str(lines[1].get("text", "")))
	var f: Dictionary = facts[1]
	check(str(f.get("via", "")) == m.id and str(f.get("contests", "")) == teller.id, "the answer's card names the evil answerer as its via")
	if not good_card.is_empty():
		var ka: Array = good_card.keys()
		var kb: Array = f.keys()
		# A gift that reads by day puts the time of day on its card, whoever passes it on: compared for the gift evil named (good's may be another).
		ka.erase("phase")
		if C.ROLES[str(f.role)].get("day", false):
			ka.append("phase")
		ka.sort()
		kb.sort()
		check(ka == kb, "good's and evil's answer cards carry the same fields: %s vs %s" % [str(ka), str(kb)])
	check(not f.has("fake") and not f.has("lie"), "nothing on the card marks the lie")
	var log: Array = w.dlog.entries.slice(mark)
	check(log.any(func(x): return x.get("type", "") == "think" and x.get("actor", "") == m.id and x.get("data", {}).get("use", "") == "relay_contest" and str(x.get("reason", "")).contains(dd.name)), "the lie is logged, with its reason")
	var rc: Array = log.filter(func(x): return x.get("type", "") == "relay_contest")
	check(rc.size() == 1 and bool(rc[0].data.contester_evil) and bool(rc[0].data.relay_true), "logged: an evil answer to a true relay")
	check(float(teller.npc_trust.get(m.id, 0.5)) < trust_before, "the teller, told otherwise by the dead, doubts the answer (%.2f -> %.2f)" % [trust_before, float(teller.npc_trust.get(m.id, 0.5))])
