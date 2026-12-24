## Smarter evil 3.3, A reading invented for the dead (Michael, Dec 20; docs/design/smarter_evil.md;
## Evil.dead_invention, MindMeeting._late_relay, Social.dead_reading_swap). Checks:
##   - an evil soul that talked with a dead good soul who never claimed publicly may say it confided a
##     gift that fits and a reading in it (Michael, Dec 21): one draw per pair, remembered;
##   - not for a dead soul that claimed publicly;
##   - for a gift the dead told evil of, itself or through a teammate: only in that gift, never for a night evil has heard
##     of, more rarely, and likelier from a Minion who isn't the Scion (Michael, Dec 23);
##   - for a teammate the town hanged: in the gift it claimed or was to bluff, never against what it told, nor once the town
##     has a reading against it (Michael, Dec 23);
##   - told at the meeting, it reads exactly as a good soul's late relay (the line, the card's via,
##     no trace of the lie on the card), and the lie is logged with its reason;
##   - a listener the dead told otherwise notices the swap, doesn't take it, and trusts the teller
##     less; a listener the dead told nothing takes it as any late relay.
##   godot --headless --path . --script res://tools/test_dead_invention.gd
extends SceneTree

const Evil = preload("res://sim/evil.gd")
const C = preload("res://sim/content.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const Social = preload("res://sim/social.gd")
const Tuning = preload("res://sim/tuning.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0
var draw_yes := true


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_run()
	_known()
	_mate()
	print("A reading invented for the dead: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## A passive 7-soul game at its day-3 meeting with the cast (Michael's scope, Dec 21): a living evil
## soul, a dead good soul that never claimed publicly and told the evil soul nothing of its gift, a gift
## that fits (good, with readings, on the script, unclaimed, not evil's bluff), and two other living
## good souls. Whether the evil soul talked with the dead isn't searched for: see _run.
func _find() -> Dictionary:
	return FixtureSeeds.search(3, func(g):
		var w = g.w
		for n in w.living().filter(func(x): return x.is_evil()):
			if Evil.fitting_dead_gifts(w, n).is_empty():
				continue
			for dd in w.npcs:
				if dd.alive or dd.is_evil() or dd.claim_public or int(dd.death_day) < 1 or Evil.told_evil_of_gift(n, dd.id):
					continue
				if w.living_good().size() >= 2:
					return {"ok": true, "evil": n.id, "dead": dd.id}
		return {}, 7, FixtureSeeds.SEEDS_FROM, 40)


func _run() -> void:
	var found: Dictionary = _find()
	if found.is_empty():
		check(false, "a day-3 game with a living evil soul, a dead good soul that never claimed, and a gift that fits")
		return
	var w = found["g"].w
	var n = w.by_id[found["evil"]]
	var dd = w.by_id[found["dead"]]
	var key: String = "%s:%s" % [n.id, dd.id]
	# Injected: the two talked on the dead's last day. Play produces talks with the dead (the Dec 21
	# cohort), but too rarely for a bounded search to find one on its last day.
	n.talked_with[dd.id] = int(dd.death_day)
	# The draws come out as each check needs (the scoped decision draws, #1016): the invention's,
	# and the late relay's decision to speak.
	w.decision_draw_override = func(_day, _phase, _who, topic, _target, _event, draw, _size):
		if topic == "dead_invention":
			return 0.0 if draw_yes else 0.99
		if topic == "late_relay":
			return 0.0
		return draw
	# Play may already have drawn for this pair; the checks draw afresh (reset for the test).
	if w.evil_plan.has("dead_inventions"):
		w.evil_plan["dead_inventions"].erase(key)

	draw_yes = false
	var rec: Dictionary = Evil.dead_invention(w, n)
	check(rec.is_empty() or str(rec.get("dead", "")) != dd.id, "the draw says no: nothing to tell")
	check(w.evil_plan["dead_inventions"].has(key) and not bool(w.evil_plan["dead_inventions"][key]["on"]), "the 'no' is remembered")
	draw_yes = true
	rec = Evil.dead_invention(w, n)
	check(rec.is_empty() or str(rec.get("dead", "")) != dd.id, "never drawn again for that pair")
	w.evil_plan["dead_inventions"].erase(key)

	# A dead soul that claimed publicly: the town heard its gift and readings, so nothing (Michael, Dec 21).
	dd.claim_public = true  # set for the check, then restored
	rec = Evil.dead_invention(w, n)
	check(rec.is_empty() or str(rec.get("dead", "")) != dd.id, "a dead soul that claimed publicly: nothing invented")
	dd.claim_public = false
	w.evil_plan["dead_inventions"].erase(key)

	# The dead told this evil soul a reading itself, so evil knows its gift: nothing (evil keeps what it
	# hears as heard_reading intel; Codex on #1209). Heard through note_heard, as Social._deliver files
	# it; removed again for the checks below (reset for the test).
	var told_n: Dictionary = {"role": str(dd.role), "day": 0, "data": {"test": true}, "text": "a reading told to evil"}
	var before_keys: Array = n.intel.keys()
	Evil.note_heard(w, n, dd, {"kind": "reading", "entry": told_n, "from": dd.id})
	rec = Evil.dead_invention(w, n)
	check(rec.is_empty() or str(rec.get("dead", "")) != dd.id or (str(rec.entry.role) == str(dd.role) and int(rec.night) != 0),
		"the dead told this evil soul of its gift itself: nothing in another gift, nor for the night it told of")
	for k in n.intel.keys():
		if not (k in before_keys):
			n.intel.erase(k)
	w.evil_plan["dead_inventions"].erase(key)
	# The last reading of a soul the town hanged is the night before (that day's night came after).
	var hanged_like = {"claimed_role": "seer", "death_day": 3, "death_cause": "executed"}
	check(Evil.last_reading_night(hanged_like) == 2, "hanged on day 3: its last reading is the second night's, not the third's")
	var killed_like = {"claimed_role": "seer", "death_day": 3, "death_cause": "demon"}
	check(Evil.last_reading_night(killed_like) == 3, "taken by the Demon with death day 3: its last reading is the third night's, taken before the kill")
	check(Evil.invention_night(killed_like, 3) == 2, "a talk on its last day comes before that night's reading: it could tell only the second night's (Codex on #1209)")
	check(Evil.invention_night(killed_like, 1) == 0 and Evil.invention_night(killed_like, 0) == -1, "a talk on day 1 could tell the first night's; on day 0, nothing")
	check(Evil.invention_night(killed_like, 4) == -1, "no talk after its death")

	# None of them clears the Demon frame, as no evil plant does (Michael, Dec 12). Drawn afresh many times,
	# beside what the gifts alone would have offered. The frame is set directly, to a living good soul.
	var frame_was: String = str(w.evil_plan.get("demon_frame", ""))
	w.evil_plan["demon_frame"] = w.living_good()[0].id
	# For the check, the town has heard a reading that names the Demon, so half the offers clear the Demon
	# beside a good soul, who may be the frame, and the script holds only gifts that do so (restored below).
	# Nobody has claimed those gifts yet.
	var log_was: Array = w.public_log.duplicate()
	var claims_was: Array = w.public_claims
	w.public_claims = []
	w.public_event("reading", [w.demon_id], w.living_good()[1].id)
	var town_was: Array = w.case_script.town
	w.case_script.town = ["seer", "dowser", "surveyor"].filter(func(r): return not (r in w.bluffs))
	var offered: int = 0
	var cleared: int = 0
	for i in range(60):
		for role in Evil.fitting_dead_gifts(w, n):
			var at: int = Evil.invention_night(dd, int(dd.death_day), role)
			var aim: String = preload("res://sim/evil_frames.gd").bluff_target(w, role, false, n.id)
			if at < 0 or aim == "":
				continue
			var raw: Dictionary = Evil._fake_dead_reading(w, n, dd, role, aim, at, true)
			if not raw.is_empty() and preload("res://sim/evil_frames.gd").clears_demon_frame(w, raw["entry"]):
				offered += 1
		w.evil_plan["dead_inventions"].erase(key)
		var again: Dictionary = Evil.dead_invention(w, n)
		if not again.is_empty() and preload("res://sim/evil_frames.gd").clears_demon_frame(w, again["entry"]):
			cleared += 1
	check(offered > 0 and cleared == 0, "no invention clears the Demon frame (%d of 60 did; the gifts offered %d that would)" % [cleared, offered])
	# One made before the frame moved to someone it clears is kept quiet while that lasts, in talk, at the
	# meeting, and as the answer to a true relay (the stand-in review of #1291). The frame is moved directly.
	var RC = preload("res://sim/relay_contest.gd")
	var held: Dictionary = {}
	for i in range(60):
		w.evil_plan["demon_frame"] = ""
		w.evil_plan["dead_inventions"].erase(key)
		held = Evil.dead_invention(w, n)
		if not held.is_empty() and str(held["dead"]) == dd.id and held["entry"]["data"].get("yes", true) == false:
			break
		held = {}
	check(not held.is_empty(), "an invented Seer 'no', made while there was no Demon frame")
	if not held.is_empty():
		var pair: Array = held["entry"]["data"]["pair"].filter(func(x): return not w.by_id[x].is_evil())
		w.evil_plan["demon_frame"] = pair[0]
		var later: Dictionary = Evil.dead_invention(w, n)
		check(later.is_empty() or str(later.get("dead", "")) != dd.id, "the frame moved to someone it clears: it isn't told")
		var h_night: int = int(held["night"])
		check(RC._evil_version(w, n, dd, "seer", h_night).is_empty(), "nor used to answer a true relay")
		w.evil_plan["demon_frame"] = w.living_good().filter(func(x): return not (x.id in pair))[0].id
		check(str(Evil.dead_invention(w, n).get("dead", "")) == dd.id, "the frame moved off them again: it can be told")
		# With nothing committed, a fresh answer is checked too.
		w.evil_plan["dead_inventions"].erase(key)
		var bad: int = 0
		for i in range(200):
			w.evil_plan["demon_frame"] = w.living_good()[i % w.living_good().size()].id
			var v: Dictionary = RC._evil_version(w, n, dd, "seer", h_night)
			if not v.is_empty() and preload("res://sim/evil_frames.gd").clears_demon_frame(w, v["entry"]):
				bad += 1
		check(bad == 0, "none of 200 fresh answers to a true relay clears the frame (%d did)" % bad)
	w.case_script.town = town_was
	w.public_log = log_was
	w.public_claims = claims_was
	w.evil_plan["demon_frame"] = frame_was
	w.evil_plan["dead_inventions"].erase(key)

	rec = Evil.dead_invention(w, n)
	if rec.is_empty() or str(rec.get("dead", "")) != dd.id:
		check(false, "drawn yes: an invention for the dead (none fit: %s)" % str(rec))
		return
	var e: Dictionary = rec["entry"]
	var night: int = int(e.get("day", -1))
	var fits: Array = Evil.fitting_dead_gifts(w, n)
	check(not ("gravedigger" in fits) and not ("executor" in fits), "no gift whose reading is about a hanging or a death, which may postdate the talk (Codex on #1209)")
	# Told by its route, the committed record is passed over, so later dead souls keep their chance
	# (Codex on #1209).
	var passed_over: Dictionary = Evil.dead_invention(w, n, func(r): return str(r.get("dead", "")) == dd.id)
	check(passed_over.is_empty() or str(passed_over.get("dead", "")) != dd.id, "once told by its route, the committed invention isn't offered again")
	# The same pair in the other order says the same (Codex on #1209).
	check(Social.reading_data_key({"pair": ["a", "b"], "yes": true}) == Social.reading_data_key({"pair": ["b", "a"], "yes": true}), "a pair named in either order is the same reading")
	check(Social.reading_data_key({"pair": ["a", "b"], "yes": true}) != Social.reading_data_key({"pair": ["a", "b"], "yes": false}), "a different result isn't")
	var e_def = C.role_def(str(e.get("role", "")))
	check(e_def != null and night >= int(e_def.min_gift_day), "the reading's night isn't before its gift begins (Codex on #1209)")
	check(str(e.get("role", "")) in fits and night == Evil.invention_night(dd, int(dd.death_day), str(e.get("role", ""))), "drawn yes: a reading in a gift that fits (%s, of %s), for a night the dead could have told: %s" % [str(e.get("role", "")), str(fits), str(e.get("text", ""))])

	# Two good listeners: one the dead told its own reading of that night (a different one), before it
	# died; one it told nothing.
	var goods: Array = w.living_good().filter(func(x): return x != n)
	var knows = goods[0]
	var fresh = goods[1]
	var real: Dictionary = e.duplicate(true)
	real.erase("fake")
	real["data"] = {"told_by_the_dead": true}  # any data other than the invention's
	real["text"] = "a reading of its own"
	# Injected: the dead telling it privately before dying, through the gossip delivery itself. In this
	# scope the dead would have to hold the gift evil names for that to happen; the check is of the swap
	# rule itself (the contest, test_relay_contest, answers it in play).
	Social._deliver(w, dd, knows, {"kind": "reading", "entry": real, "about": "", "from": dd.id, "key": "reading:%d:%s" % [night, str(real["role"])]})
	var trust_before: float = float(knows.npc_trust.get(n.id, 0.5))

	var lines: Array = []
	var facts: Array = []
	# Play may already have told it at an earlier meeting; this meeting tells it afresh (reset for the test).
	n.told_to.erase("town|late:%s:%d:%s" % [dd.id, int(e.get("day", -1)), str(e.get("role", ""))])
	n.silenced = false
	var mark: int = w.dlog.entries.size()
	MindMeeting._late_relay(w, n, lines, facts)
	# The listener the dead told otherwise answers before the town (test_relay_contest), so a second
	# line may follow the relay.
	check(lines.size() >= 1 and str(lines[0]).find("Before %s died, they told me they were the %s" % [dd.name, C.role_name(str(e["role"]))]) >= 0, "told at the meeting in good's own words: %s" % (str(lines[0]) if not lines.is_empty() else "(nothing)"))
	if not facts.is_empty():
		var f: Dictionary = facts[0]
		check(str(f.get("via", "")) == n.id and bool(f.get("public", false)), "the card names the teller as its via, before the town")
		check(not f.has("fake") and not f.has("lie") and not str(f.get("text", "")).contains("fake"), "nothing on the card marks the lie: %s" % str(f.keys()))
	else:
		check(false, "a card for the late relay")
	var lie_logged: bool = w.dlog.entries.slice(mark).any(func(x): return x.get("type", "") == "think" and x.get("actor", "") == n.id and x.get("data", {}).get("use", "") == "dead_invention" and str(x.get("reason", "")).contains(dd.name))
	check(lie_logged, "the lie is logged, with its reason")

	var caught: bool = w.dlog.entries.slice(mark).any(func(x): return x.get("type", "") == "npc_trust" and x.get("actor", "") == knows.id and x.get("data", {}).get("why", "") == "caught_dead_reading_swap")
	check(caught and float(knows.npc_trust.get(n.id, 0.5)) < trust_before, "the listener the dead told otherwise notices the swap and trusts the teller less (%.2f -> %.2f)" % [trust_before, float(knows.npc_trust.get(n.id, 0.5))])
	var fresh_caught: bool = w.dlog.entries.any(func(x): return x.get("type", "") == "npc_trust" and x.get("actor", "") == fresh.id and x.get("data", {}).get("why", "") == "caught_dead_reading_swap")
	check(not fresh_caught, "a listener the dead told nothing notices nothing")
	check(Social.dead_reading_swap(w, knows, n.id, dd, e), "told again, it still doesn't take it")
	check(not Social.dead_reading_swap(w, knows, n.id, dd, real), "the version the dead told it is no swap")


## The odds of an invention are read off the one draw: `p` just under and just over them.
func _drawn_at(w, n, key: String, p: float) -> Dictionary:
	w.evil_plan["dead_inventions"].erase(key)
	w.decision_draw_override = func(_day, _phase, _who, topic, _target, _event, draw, _size): return p if topic == "dead_invention" else draw
	return Evil.dead_invention(w, n)


## A day-3 game with a dead good soul that never claimed before the town, dead on day 2 or later, a living Minion who isn't
## the Scion, the Demon, and a gift read each night that nobody has claimed.
func _known() -> void:
	var found: Dictionary = FixtureSeeds.search(3, func(g):
		var w = g.w
		var mins: Array = w.evil_team().filter(func(m): return m.alive and m.id != w.demon_id and m.role != "scion")
		var dead: Array = w.npcs.filter(func(m): return not m.alive and not m.is_evil() and not m.claim_public and int(m.death_day) >= 2)
		if mins.is_empty() or not w.demon().alive or dead.is_empty():
			return {}
		var gifts: Array = ["seer", "nightwatch", "lamplighter"].filter(func(r): return r in w.case_script.town and not w.public_claims.any(func(pc): return str(pc.role) == r))
		return {"n": mins[0], "dd": dead[0], "gift": gifts[0]} if not gifts.is_empty() else {}, 7, FixtureSeeds.SEEDS_FROM, 40)
	check(not found.is_empty(), "a day-3 game with a dead good soul who never claimed, a Minion and the Demon")
	if found.is_empty():
		return
	var w = found["g"].w
	var n = found.n
	var dd = found.dd
	var d = w.demon()
	if not w.evil_plan.has("dead_inventions"):
		w.evil_plan["dead_inventions"] = {}
	# Injected: who talked with whom, what the dead told, and that nobody else is dead to speak for.
	for m in [n, d]:
		m.talked_with = {dd.id: int(dd.death_day)}
		m.known_claims.erase(dd.id)
		for k in m.intel.keys():
			if str(m.intel[k].get("about", "")) == dd.id:
				m.intel.erase(k)
	var last: int = Evil.invention_night(dd, int(dd.death_day), found.gift)
	var tell := func(night: int) -> void:
		Evil.note_heard(w, d, dd, {"kind": "reading", "entry": {"role": found.gift, "day": night, "data": {"test": true}, "text": "x"}, "from": dd.id})
	tell.call(last)
	var key: String = "%s:%s" % [n.id, dd.id]
	check(Evil.known_role(n, dd) == "", "told to the Demon alone, the Minion doesn't know it")
	Evil.share_intel(w, d, n, "test")
	check(Evil.known_role(n, dd) == found.gift, "until the two pool what they know")
	var rec: Dictionary = _drawn_at(w, n, key, 0.0)
	check(str(rec.get("dead", "")) == dd.id and str(rec.entry.role) == found.gift and int(rec.night) == last - 1, "then it invents in that gift, for the night before the one evil heard of")
	var minion_p: float = Tuning.Evil.DEAD_INVENTION_KNOWN_CHANCE * Tuning.Evil.DEAD_INVENTION_KNOWN_MINION
	check(not _drawn_at(w, n, key, minion_p - 0.01).is_empty() and _drawn_at(w, n, key, minion_p + 0.01).is_empty(), "a Minion does it %d%% of the time" % roundi(minion_p * 100))
	var dkey: String = "%s:%s" % [d.id, dd.id]
	check(not _drawn_at(w, d, dkey, Tuning.Evil.DEAD_INVENTION_KNOWN_CHANCE - 0.01).is_empty() and _drawn_at(w, d, dkey, Tuning.Evil.DEAD_INVENTION_KNOWN_CHANCE + 0.01).is_empty(), "the Demon more rarely")
	for night in range(last):
		tell.call(night)
	check(_drawn_at(w, d, dkey, 0.0).is_empty(), "with every night heard of, nothing is left to invent")
	w.decision_draw_override = Callable()


## The same kind of game with a Minion the town hangs, by the real hanging.
func _mate() -> void:
	var found: Dictionary = FixtureSeeds.search(2, func(g):
		var w = g.w
		var mins: Array = w.evil_team().filter(func(m): return m.alive and m.id != w.demon_id)
		for m in mins:
			var bluff: String = str(w.evil_plan.get("bluffs", {}).get(m.id, ""))
			if not m.claim_public and m.role != "revenant" and C.has_readings(bluff) and not bluff in C.START_ROLES + ["gravedigger", "executor", "confessor", "psychologist", "monitor"] \
					and not Evil._mate_told(w, m, bluff, 1) and not w.public_claims.any(func(pc): return str(pc.role) == bluff):
				return {"dd": m, "bluff": bluff}
		return {}, 7, FixtureSeeds.SEEDS_FROM, 40)
	check(not found.is_empty(), "a day-2 game with a Minion who has claimed no gift and told or hinted at nothing, whose bluff reads each night")
	if found.is_empty():
		return
	var w = found["g"].w
	var dd = found.dd
	var n = w.demon()
	if not w.evil_plan.has("dead_inventions"):
		w.evil_plan["dead_inventions"] = {}
	w.phase = C.EVENING
	w.execute(dd.id, {"by": "player"})
	n.talked_with = {dd.id: int(dd.death_day)}   # injected: only this one
	var key: String = "%s:%s" % [n.id, dd.id]
	var rec: Dictionary = _drawn_at(w, n, key, 0.0)
	check(str(rec.get("dead", "")) == dd.id and str(rec.entry.role) == str(found.bluff), "for a hanged teammate, a reading in the gift it was to bluff (%s)" % str(rec.get("entry", {}).get("text", "")))
	var night: int = int(rec.get("night", -1))
	check(not _drawn_at(w, n, key, Tuning.Evil.DEAD_INVENTION_CHANCE - 0.01).is_empty() and _drawn_at(w, n, key, Tuning.Evil.DEAD_INVENTION_CHANCE + 0.01).is_empty(), "at the ordinary chance")
	# Injected: what it told before it died, and what the town learned after.
	Evil.note_told_town(w, dd.id, {"role": found.bluff, "day": night})
	rec = _drawn_at(w, n, key, 0.0)
	check(rec.is_empty() or str(rec.entry.role) != str(found.bluff), "not for a night whose reading it told")
	w.evil_plan["told_town"].erase("%s:%d:%s" % [dd.id, night, found.bluff])
	w.public_event("reading", [dd.id], w.living_good()[0].id)
	check(_drawn_at(w, n, key, 0.0).is_empty(), "nor once the town has a reading against it")
	w.decision_draw_override = Callable()
