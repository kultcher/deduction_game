## Smarter evil 3.3, A reading invented for the dead (Michael, Dec 20; docs/design/smarter_evil.md;
## Evil.dead_invention, MindMeeting._late_relay, Social.dead_reading_swap). Checks:
##   - an evil soul that talked with a dead good claimant after its last reading may invent one in
##     the claimed gift: one draw per pair, remembered ("no" is never drawn again);
##   - not for a night whose reading the dead told the town;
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
	print("A reading invented for the dead: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


static func _last_night(dd) -> int:
	return Evil.last_reading_night(dd)


## A passive 7-soul game at its day-3 meeting with the cast: a living evil soul, a dead good soul that
## publicly claimed a gift with readings (and didn't tell its last reading to the town), and two other
## living good souls. Whether the evil soul talked with the dead on its last day isn't searched for:
## see _run.
func _find() -> Dictionary:
	return FixtureSeeds.search(3, func(g):
		var w = g.w
		for n in w.living().filter(func(x): return x.is_evil()):
			for dd in w.npcs:
				if dd.alive or dd.is_evil() or not dd.claim_public or not C.has_readings(str(dd.claimed_role)):
					continue
				var night: int = _last_night(dd)
				if night < 0 or Evil.told_town(w, dd.id, night, str(dd.claimed_role)):
					continue
				if Evil.heard_from(n, dd.id, str(dd.claimed_role), night):
					continue
				if not dd.info_log.any(func(e): return str(e.get("role", "")) == str(dd.claimed_role) and int(e.get("day", -1)) == night):
					continue  # it had no reading that night (killed before its first), so nothing to replace
				if w.living_good().size() >= 2:
					return {"ok": true, "evil": n.id, "dead": dd.id}
		return {}, 7, FixtureSeeds.SEEDS_FROM, 40)


func _run() -> void:
	var found: Dictionary = _find()
	if found.is_empty():
		check(false, "a day-3 game with a living evil soul and a dead good claimant with readings")
		return
	var w = found["g"].w
	var n = w.by_id[found["evil"]]
	var dd = w.by_id[found["dead"]]
	var key: String = "%s:%s" % [n.id, dd.id]
	# Injected: the two talked on the dead's last day. Play produces it (the Dec 21 cohort: 3 times in
	# 20 seven-soul games) but too rarely for a bounded search to find (none in seeds 100000-100029 at
	# day 3, after main's Dec 21 merges).
	var last: int = _last_night(dd)
	if int(n.talked_with.get(dd.id, -1)) < last or int(n.talked_with.get(dd.id, -1)) > int(dd.death_day):
		n.talked_with[dd.id] = last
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
	# The town heard that night's reading: no invention can contradict it.
	var night: int = _last_night(dd)
	var told_key: String = "%s:%d:%s" % [dd.id, night, str(dd.claimed_role)]
	var had: bool = w.evil_plan.get("told_town", {}).has(told_key)
	Evil.note_told_town(w, dd.id, {"role": str(dd.claimed_role), "day": night})  # injected: as if the dead had told the town that night's reading
	rec = Evil.dead_invention(w, n)
	check(rec.is_empty() or str(rec.get("dead", "")) != dd.id, "a night whose reading the dead told the town: not invented")
	if not had:
		w.evil_plan["told_town"].erase(told_key)
	w.evil_plan["dead_inventions"].erase(key)

	# The dead told this evil soul that night's reading itself: evil keeps it as heard_reading intel,
	# not in known_claims (Codex on #1209). Heard through note_heard, as Social._deliver files it;
	# the hearing is removed again for the checks below (reset for the test).
	var told_n: Dictionary = {"role": str(dd.claimed_role), "day": night, "data": {"test": true}, "text": "a reading told to evil"}
	var before_keys: Array = n.intel.keys()
	Evil.note_heard(w, n, dd, {"kind": "reading", "entry": told_n, "from": dd.id})
	rec = Evil.dead_invention(w, n)
	check(rec.is_empty() or str(rec.get("dead", "")) != dd.id, "a night whose reading the dead told this evil soul itself: not invented")
	for k in n.intel.keys():
		if not (k in before_keys):
			n.intel.erase(k)
	w.evil_plan["dead_inventions"].erase(key)
	# The last reading of a soul the town hanged is the night before (that day's night came after).
	var hanged_like = {"claimed_role": "seer", "death_day": 3, "death_cause": "executed"}
	check(Evil.last_reading_night(hanged_like) == 2, "hanged on day 3: its last reading is the second night's, not the third's")
	var killed_like = {"claimed_role": "seer", "death_day": 3, "death_cause": "demon"}
	check(Evil.last_reading_night(killed_like) == 3, "taken by the Demon with death day 3: its last reading is the third night's, taken before the kill")

	rec = Evil.dead_invention(w, n)
	if rec.is_empty() or str(rec.get("dead", "")) != dd.id:
		check(false, "drawn yes: an invention for the dead (none fit: %s)" % str(rec))
		return
	var e: Dictionary = rec["entry"]
	check(str(e.get("role", "")) == str(dd.claimed_role) and int(e.get("day", -1)) == night, "drawn yes: a reading in the dead's claimed gift, for its last night: %s" % str(e.get("text", "")))

	# Two good listeners: one the dead told its own reading of that night (a different one), before it
	# died; one it told nothing.
	var goods: Array = w.living_good().filter(func(x): return x != n)
	var knows = goods[0]
	var fresh = goods[1]
	var real: Dictionary = e.duplicate(true)
	real.erase("fake")
	real["data"] = {"told_by_the_dead": true}  # any data other than the invention's
	real["text"] = "a reading of its own"
	# Injected: the dead telling it privately before dying, through the gossip delivery itself.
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
