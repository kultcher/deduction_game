## Taking a public claim back (sim/take_back.gd; docs/design/good_lies.md, section 4; Michael, Dec 24):
##   - with "Good townsfolk may lie" off nobody does;
##   - evil seen out while claiming a gift that stays home changes to a spare that explains the night, once a game, never while
##     nominated, and stands firm with no such spare;
##   - it also does when the real holder has claimed and is believed, but not over a double claim it chose;
##   - the old readings fall, for whoever they named too, and the old gift is no longer claimed by anyone;
##   - whoever hears it trusts the teller less, the more so if they had acted on the lie, and holds the judge's card.
## Real deals found by their cast and evil's own pool of bluffs. The claims, the sighting and the draws are made here, and say so.
##   godot --headless --path . --script res://tools/test_take_back.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
const TakeBack = preload("res://sim/take_back.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const Tuning = preload("res://sim/tuning.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

## A Minion, and in evil's pool a gift that stays home and has readings, and one that walks. `at`: a seed already found.
func _deal(at: int = -1) -> Dictionary:
	var f: Dictionary = FixtureSeeds.search_deal(func(g):
		var w = g.w
		var stays: Array = w.bluffs.filter(func(r): return r in ["seer", "dowser", "archivist", "clerk", "augur", "surveyor", "magistrate"])
		var walks: Array = w.bluffs.filter(func(r): return r in ["nightwatch", "wakeman", "confessor"])
		var minions: Array = w.evil_team().filter(func(m): return m.id != w.demon_id)
		return {} if minions.is_empty() or stays.is_empty() or walks.is_empty() else {"m": minions[0], "was": stays[0], "spare": walks[0]}
		, 7, FixtureSeeds.SEEDS_FROM if at < 0 else at, 300 if at < 0 else 1)
	if f.is_empty():
		return f
	var w = f.g.w
	w.good_lies = true
	w.day = 2
	w.phase = C.EVENING
	w.meeting = {"nominated": [], "block": "", "accusations": []}
	w.decision_draw_override = func(_d, _p, _who, what, _a, _b, draw, _i): return 0.0 if what == "take_back_claim" else draw
	# Injected: which gifts of its pool evil planned to claim, so the walking one is spare.
	for id in w.evil_plan.bluffs:
		w.evil_plan.bluffs[id] = "martyr"
	w.evil_plan.bluffs[f.m.id] = f.was
	# Injected: a made-up reading for the first night, if the deal's own gave none, then its claim, before the town as any is.
	Evil.backfill_start_reading(w, f.m, f.was)
	MindMeeting._go_public(w, f.m, [], [], true, true, true)
	return f

## Injected: a neighbour tells the town they saw `m` out on night 1.
func _seen_out(w, m, block: String) -> void:
	var by = w.living_good().filter(func(n): return n.home_block != m.home_block)[0]
	by.told_to["town|sighting:%s:%s:%d:%d:%s" % [by.id, m.id, 1, C.NIGHT, block]] = true

## The town's talk about someone, evil's words included (Evil.public_heat leaves those out).
func _talk(w, n) -> float:
	return float(Evil.exposure(w, n).public_talk)

func _init() -> void:
	_run()
	print("Taking a claim back: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _run() -> void:
	var f: Dictionary = _deal()
	check(not f.is_empty(), "a Minion with a bluff that stays home, and a spare that walks (setup only)")
	if f.is_empty():
		return
	var w = f.g.w
	var m = f.m
	print("  seed %d: %s, the %s, claims the %s; the %s is spare" % [f.seed, m.name, m.role, f.was, f.spare])
	check(m.claim_public and m.claimed_role == f.was, "it has claimed its bluff")
	check(TakeBack.wants(w, m).is_empty(), "nothing has caught it: it keeps its claim")
	_seen_out(w, m, "docks")
	w.good_lies = false
	check(TakeBack.wants(w, m).is_empty(), "with the switch off, nobody takes a claim back")
	w.good_lies = true
	w.meeting.nominated = [m.id]
	check(TakeBack.wants(w, m).is_empty(), "nor just before a vote on them")
	w.meeting.nominated = []
	var pool: Array = w.bluffs.duplicate()
	w.bluffs = pool.filter(func(r): return not r in ["nightwatch", "wakeman", "confessor", "medium", "warden", "lamplighter"])
	check(TakeBack.wants(w, m).is_empty(), "nor with no spare gift that explains the night, while most of the town hasn't claimed: it stands firm")
	_guess(w, m)
	w.bluffs = pool

	# What the lie did: someone acted on a reading that spoke against another. Injected where the bluff's own named nobody.
	# Three its own reading didn't name, so what's undone here is only what's added here.
	var hearers: Array = w.living_good().filter(func(n): return not w.public_log.any(func(e): return e.by == m.id and n.id in e.subjects))
	var actor = hearers[0]
	var target = hearers[1]
	var calm = hearers[2]
	var clean: float = _talk(w, target)
	w.public_event("reading", [target.id], m.id, {"weights": {target.id: 1.0}})
	w.public_event("accusation", [target.id], actor.id)
	var hot: float = _talk(w, target)
	for l in [actor, calm]:
		l.npc_trust[m.id] = 0.5

	# Its turn at the meeting, by the real path.
	var st: Dictionary = MindMeeting.testimony_start(w)
	st.speakers = [m]
	var turn: Dictionary = MindMeeting.testimony_step(w, st)
	var kinds: Array = turn.facts.map(func(x): return str(x.kind))
	check(kinds.count("claim_withdrawn") == 1 and "claim" in kinds and kinds.find("claim_withdrawn") < kinds.find("claim"), "at its turn it takes the claim back, then makes the new one (%s)" % [kinds])
	print("  \"%s\"" % " ".join(PackedStringArray(turn.lines.map(func(l): return str(l.get("text", l)) if l is Dictionary else str(l)))))
	var now: String = m.claimed_role
	check(m.claim_public and now != f.was and TakeBack.would_cover(w, m, now, 1), "the new gift explains the night (%s)" % now)
	var rec: Dictionary = w.claims_withdrawn[0]
	check(rec.who == m.id and rec.was == f.was and rec.now == now and rec.day == 2 and rec.hearers.size() == w.living().size() - 1, "it's on record, with who heard")
	check(not w.standing_claims().any(func(pc): return pc.who == m.id and pc.role == f.was) and w.public_claims.any(func(pc): return pc.who == m.id and pc.role == f.was), "the old claim no longer stands, though it was made")
	check(m.info_log.filter(func(e): return str(e.role) == f.was).all(func(e): return e.get("disowned", false) and int(e.withdrawn_day) == 2), "every reading of the old gift is disowned")
	check(m.shadow == null or not m.shadow.info_log.any(func(e): return str(e.role) == f.was), "nor does its good self go on arguing from them")
	var watch: Array = m.info_log.filter(func(e): return str(e.role) == now and int(e.day) == 1)
	check(not watch.is_empty(), "it has the new gift's story for that night")
	check(_talk(w, target) < hot and _talk(w, target) > clean, "the one its reading spoke against is relieved of it, and not of what others said")
	check(calm.npc_trust[m.id] < 0.5 and actor.npc_trust[m.id] < calm.npc_trust[m.id], "it costs trust, most from someone who had acted on it (%.2f, %.2f)" % [calm.npc_trust[m.id], actor.npc_trust[m.id]])
	check(calm.ledger.has("withdrawn:" + m.id) and str(calm.ledger["withdrawn:" + m.id].meta.workshop_card.content.get("now", "")) == now, "and they hold the judge's card")
	check(TakeBack.wants(w, m).is_empty() and TakeBack.take_back(w, m, f.was, "again", [], []).is_empty(), "never a second time")

	_real_holder(f.seed)

## With no spare: a guess once most of the town has claimed, and a double claim on its rare roll (Michael, Dec 25).
func _guess(w, m) -> void:
	# Injected: the living good come out with their real gifts, all but those who walk, until most have.
	var was: Dictionary = {}
	var walkers: Array = ["nightwatch", "wakeman", "confessor", "medium", "warden", "lamplighter"]
	for g in w.living_good():
		was[g.id] = [g.claim_public, g.claimed_role]
	var claims: Array = w.public_claims.duplicate()
	for g in w.living_good():
		if not g.role in walkers:
			g.claim_public = true
			g.claimed_role = g.role
			w.public_claims.append({"day": 1, "who": g.id, "role": g.role})
	var hidden: Array = w.living_good().filter(func(g): return not g.claim_public)
	var next: Dictionary = TakeBack.next_gift(w, m)
	print("  %d of %d have claimed; it would take %s" % [w.living_good().size() - hidden.size(), w.living_good().size(), next])
	check(next.get("how", "") == "guess" and next.role in walkers and TakeBack.would_cover(w, m, next.role, 1) and not w.public_claims.any(func(pc): return pc.role == next.role), "with most of the town out, it guesses at a gift nobody has claimed")
	check(TakeBack.guess_gift(w, m) == next.role, "and keeps to the same guess")
	# Injected: a good person has told it in private that they hold that gift.
	m.known_claims["%s" % w.living_good()[0].id] = {"role": next.role}
	var g0 = w.living_good()[0]
	g0.claim_public = false
	g0.claimed_role = ""
	check(TakeBack.guess_gift(w, m) != next.role, "never one it's been told someone holds")
	m.known_claims.erase(g0.id)
	# Injected: someone good has claimed a gift that walks, and none is left to guess at. The rare roll is found by its own draw.
	w.public_claims.append({"day": 1, "who": g0.id, "role": "nightwatch"})
	g0.claim_public = true
	g0.claimed_role = "nightwatch"
	var town: Array = w.case_script.town
	w.case_script.town = town.filter(func(r): return not r in walkers)
	var kept_seed: int = w.seed_value
	while MindMeeting.double_claim_draw(w, m) < Tuning.Evil.MINION_DOUBLE_CLAIM_CHANCE:
		w.seed_value += 1
	check(TakeBack.next_gift(w, m).is_empty(), "with nothing left to guess at, nearly always it stands firm")
	while MindMeeting.double_claim_draw(w, m) >= Tuning.Evil.MINION_DOUBLE_CLAIM_CHANCE:
		w.seed_value += 1
	next = TakeBack.next_gift(w, m)
	check(next.get("how", "") == "double" and next.rival == g0.id and next.role == "nightwatch", "and now and then takes a gift someone good has claimed")
	var role: String = m.role
	m.role = "scion"
	check(TakeBack.next_gift(w, m).is_empty(), "but never a Scion")
	m.role = role
	w.seed_value = kept_seed
	w.case_script.town = town
	w.public_claims = claims
	for g in w.living_good():
		g.claim_public = was[g.id][0]
		g.claimed_role = was[g.id][1]

func _real_holder(seed_v: int) -> void:
	var f: Dictionary = _deal(seed_v)
	var w = f.g.w
	var m = f.m
	# Injected: someone good claims the same gift, and the town has turned on the Minion. Evil's bluffs are never dealt to anyone good, so
	# today only a chosen double claim meets a real holder. Once good people lie (step 2), one can claim evil's bluff too.
	var g = w.living_good()[0]
	w.public_claims.append({"day": 2, "who": g.id, "role": f.was})
	g.claim_public = true
	g.claimed_role = f.was
	check(TakeBack.cornered(w, m).is_empty(), "a rival claim alone doesn't corner it")
	w.public_event("accusation", [m.id], g.id)
	check(str(TakeBack.cornered(w, m).get("cause", "")) == "real_holder", "one the town believes does")
	m.dialogue_memory["double_claim"] = {"day": 2, "rival": g.id, "role": f.was}
	check(TakeBack.cornered(w, m).is_empty(), "but not over a double claim it chose")
