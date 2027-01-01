## Taking a public claim back (sim/take_back.gd; docs/design/good_lies.md, section 4; Michael, Dec 24):
##   - with "Good townsfolk may lie" off nobody does;
##   - evil seen out while claiming a gift that stays home changes to a spare that explains the night, once a game, never while
##     nominated, and stands firm with no such spare;
##   - it also does when the real holder has claimed and is believed, but not over a double claim it chose;
##   - the old readings fall, for whoever they named too, and the old gift is no longer claimed by anyone;
##   - nobody cites, whispers or passes on a reading taken back, not even in the same turn; one from the dead that it relayed stands;
##   - it may take the Lamplighter, knowing of a Night Watch or not (Michael, Dec 28);
##   - a reading that told a listener nothing new is marked so on the card they get, by what they thought when they first heard it (Michael, Dec 29);
##   - whoever hears it trusts the teller less, the more so if they had acted on the lie, and holds the judge's card.
## Real deals found by their cast and evil's own pool of bluffs. The claims, the sighting and the draws are made here, and say so.
##   godot --headless --path . --script res://tools/test_take_back.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
const TakeBack = preload("res://sim/take_back.gd")
const Mind = preload("res://sim/mind.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const Tuning = preload("res://sim/tuning.gd")
const Social = preload("res://sim/social.gd")
const Gifts = preload("res://sim/gifts.gd")
const OwnGiftDoubt = preload("res://workshop/own_gift_doubt.gd")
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
		var walks: Array = w.bluffs.filter(func(r): return r in ["nightwatch", "confessor"])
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
	w.bluffs = pool.filter(func(r): return not r in ["nightwatch", "confessor", "medium", "warden", "lamplighter"])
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
	_proven_false(f.seed)
	_not_repeated(f.seed)
	_lamplighter(f.seed)
	_told_nothing_new(f.seed)

## With no spare: a guess once most of the town has claimed, and a double claim on its rare roll (Michael, Dec 25).
func _guess(w, m) -> void:
	# Injected: the living good come out with their real gifts, all but those who walk, until most have.
	var was: Dictionary = {}
	var walkers: Array = ["nightwatch", "confessor", "medium", "warden", "lamplighter"]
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

## Its own reading, told to the town, spoke against someone since proven good. Injected: a Seer claim in place of the deal's
## bluff, the reading, and the proof.
func _proven_false(seed_v: int) -> void:
	var f: Dictionary = _deal(seed_v)
	var w = f.g.w
	var m = f.m
	var x = w.living_good()[0]
	m.claimed_role = "seer"
	m.info_log.append(_yes("seer", x.id, w.living_good()[1].id, 1, true))
	check(TakeBack.cornered(w, m).is_empty(), "a reading against someone doesn't corner it while they may be evil")
	var y = w.living_good()[1]
	for n in [x, y]:
		w.public_event("ward_announced", [n.id], n.id, {"night": 1})   # the Demonologist's ward, told to the town, proves them
	check(str(TakeBack.cornered(w, m).get("cause", "")) == "proven_false", "once they're proven good it does")

## A made-up reading in `role` against `a`, as a Seer's "yes" is: the pool's gifts differ in whom they can name, so the shape is a Seer's.
func _yes(role: String, a: String, b: String, night: int, shared: bool) -> Dictionary:
	return {"role": role, "day": night, "data": {"pair": [a, b], "yes": true}, "text": "test", "fake": true, "true": false, "shared": shared, "why": "evil fabrication: test"}

## Injected: a made-up Seer claim in place of the deal's bluff, one reading told and one kept, one told in private to a good person, and a
## dead person's reading it had passed on.
func _not_repeated(seed_v: int) -> void:
	var f: Dictionary = _deal(seed_v)
	var w = f.g.w
	var m = f.m
	# Nobody evil frames: the story it makes up for its new gift may point at a frame, which isn't what this is about.
	var goods: Array = w.living_good().filter(func(n): return not n.id in [str(w.evil_plan.scapegoat), str(w.evil_plan.demon_frame)])
	var x = goods[0]
	var friend = goods[1]
	var other = goods[2]
	m.claimed_role = "seer"
	w.evil_plan.bluffs[m.id] = "seer"
	w.public_claims = [{"day": 1, "who": m.id, "role": "seer"}]
	var told: Dictionary = _yes("seer", x.id, other.id, 0, true)
	var kept: Dictionary = _yes("seer", x.id, other.id, 1, false)
	m.info_log = [told, kept]
	w.dlog.add("fake_info", m.id, "", kept, "prepares")
	Social._deliver(w, m, friend, {"kind": "reading", "entry": kept, "about": "", "from": m.id, "key": "reading:1:seer"})
	w.public_event("reading", [x.id], m.id, {"reading": Gifts.identity("nobody", told), "relayed": true})
	w.public_event("reading", [x.id], m.id, {"reading": Gifts.identity(m.id, told)})
	check(Evil.OWN_READING_REASON in Evil._bluff_reason_options(w, m, x) and not MindMeeting._unshared_fake_on(m, x.id).is_empty(), "before, it can cite its readings")
	check(friend.known_claims.has(m.id) and friend.hearsay.any(func(h): return h.kind == "reading" and h.from == m.id), "and the one it told has them to pass on")
	m.npc_trust[other.id] = 0.95   # injected: close enough to confide
	m.traits["privacy"] = 0.0
	check(_passes(w, m, other, "seer") > 0, "and it would whisper the one it kept")
	TakeBack.take_back(w, m, f.spare, "test", [], [])
	check(not Evil.OWN_READING_REASON in Evil._bluff_reason_options(w, m, x) and MindMeeting._unshared_fake_on(m, x.id).is_empty(), "after, it cites neither")
	var mate = w.evil_team().filter(func(e): return e != m)[0]
	check(not Evil._bluff_reason_options(w, mate, x).any(func(o): return m.name in str(o)), "nor does a teammate")
	check(_passes(w, m, other, "seer") == 0, "it doesn't whisper them")
	check(str(friend.known_claims.get(m.id, {}).get("role", "")) != "seer", "whoever it told forgets the claim")
	check(_passes(w, friend, other, "seer") == 0 and not Social._gossip_items(w, friend).any(func(it): return it[0] == "hearsay" and str(friend.hearsay[it[1]].get("from", "")) == m.id), "and passes nothing on, to anyone or to the player")
	var own: Array = w.public_log.filter(func(e): return e.kind == "reading" and e.by == m.id and x.id in e.subjects)
	check(own.any(func(e): return e.data.get("relayed", false) and not e.get("withdrawn", false)) and own.any(func(e): return e.get("withdrawn", false)), "a dead person's reading it passed on still stands")
	check(w.dlog.entries.any(func(e): return e.type == "fake_info" and e.actor == m.id and int(e.data.get("day", -1)) == 1 and str(e.data.get("role", "")) == "seer"), "one it told somebody stays on the end-of-case list")
	# Freed from the curse, someone gets their old memory back: the claim was taken back meanwhile. Injected.
	friend.known_claims[m.id] = {"role": "seer", "readings": [kept.duplicate(true)]}
	TakeBack.forget(w, friend, w.claims_withdrawn[0])
	check(not friend.known_claims.has(m.id), "an old memory of the claim goes too")

## How often, over many tries, `s` would pass `l` a reading in that gift.
func _passes(w, s, l, role: String) -> int:
	var n := 0
	for i in range(150):
		var it = Social._pick_item(w, s, l)
		if it is Dictionary and str(it.get("kind", "")) == "reading" and str(it.get("entry", {}).get("role", "")) == role:
			n += 1
	return n

func _lamplighter(seed_v: int) -> void:
	var f: Dictionary = _deal(seed_v)
	var w = f.g.w
	var m = f.m
	# Injected: caught out on night 1, the Lamplighter as its one spare, and later a good Night Watch's claim.
	_seen_out(w, m, "docks")
	w.bluffs = ["lamplighter"]
	check(TakeBack._fits(w, m, "lamplighter"), "it can take the Lamplighter")
	var g = w.living_good()[0]
	FixtureSeeds.inject_claim(g, "nightwatch", true, "a Night Watch evil knows of")
	w.public_claims.append({"day": 1, "who": g.id, "role": "nightwatch"})
	check(TakeBack._fits(w, m, "lamplighter"), "knowing of a Night Watch too (Michael, Dec 28)")

## Injected: a made-up Clerk claim in place of the deal's bluff, with a harmless reading and one that spoke against someone, and what each listener
## thought of those it cleared.
func _told_nothing_new(seed_v: int) -> void:
	var f: Dictionary = _deal(seed_v)
	var w = f.g.w
	var m = f.m
	var goods: Array = w.living_good()
	var a = goods[0]
	var b = goods[1]
	var mate = w.evil_team().filter(func(e): return e != m)[0]
	m.claimed_role = "clerk"
	w.evil_plan.bluffs[m.id] = "clerk"
	w.public_claims = [{"day": 1, "who": m.id, "role": "clerk"}]
	var clerk := func(pair: Array, night: int) -> Dictionary:
		return {"role": "clerk", "day": night, "phase": 3, "data": {"pair": pair, "role": "martyr"}, "text": "test", "fake": true, "true": false, "shared": false, "why": "evil fabrication: test"}
	var kind: Dictionary = clerk.call([mate.id, b.id], 0)
	var other: Dictionary = clerk.call([mate.id, a.id], 1)
	other.data.role = "sexton"
	m.info_log = [kind, other]
	check(mate.id in Gifts.clears(kind) and Gifts.implicated(kind).is_empty(), "a Clerk's reading speaks for those it names")
	var believer = goods[2]
	var doubter = goods[3]
	var late = goods[4] if goods.size() > 4 else a
	var thinks := func(l, chance: float) -> void:   # injected: the chance of evil its last judgement gave them
		l.set_meta(OwnGiftDoubt.META, {"posterior": {mate.id: chance, a.id: 0.1, b.id: 0.1}, "result": {}, "delusion": {"own": -1.0, "of": {}}, "demon": {}})
	for l in [believer, doubter, late]:
		for id in [mate.id, a.id, b.id]:
			l.suspicion[id] = 0.0   # what votes go by runs far lower, and says nothing here
	thinks.call(believer, 0.1)
	thinks.call(late, 0.1)
	thinks.call(doubter, 0.16)
	var tell := func(l, e: Dictionary, via: String, unnamed: bool) -> void: Mind.apply_info(w, l, m, e, 0.8, via, unnamed, false, "private" if unnamed else "")
	tell.call(believer, kind, "", false)
	thinks.call(believer, 0.4)   # they've thought again since
	tell.call(believer, kind, "", false)
	tell.call(believer, other, "", false)
	tell.call(doubter, kind, "", false)
	thinks.call(doubter, 0.05)
	tell.call(doubter, kind, "", false)
	tell.call(late, kind, b.id, true)   # unnamed at first
	thinks.call(late, 0.4)
	tell.call(late, kind, a.id, true)   # unnamed again, from someone else, before it has a name (Codex on #1686)
	tell.call(late, kind, "", false)
	TakeBack.take_back(w, m, f.spare, "test", [], [])
	var marked := func(l) -> Array: return l.ledger["withdrawn:" + m.id].meta.workshop_card.content.get("repeated", [])
	var ids := func(l, e: Dictionary) -> Array: return l.ledger.values().map(func(x): return x.meta.get("workshop_receipts", {}).values()).reduce(func(x, y): return x + y, []) \
		.filter(func(r): return r.source == m.id and str(r.content.data.get("role", "")) == str(e.data.role)).map(func(r): return r.id)
	check(marked.call(believer) == ids.call(believer, kind) and not marked.call(believer).is_empty(), "someone who already believed in both was told nothing new, by what they thought when they first heard it; a later one, once they doubted, was news")
	check(marked.call(doubter).is_empty(), "someone with any doubt of the teammate was, though they've come round since: evil clears nobody for free")
	check(marked.call(late) == ids.call(late, kind) and not marked.call(late).is_empty(), "heard unnamed first, what they thought then is what counts")
	check(not TakeBack.already_held(believer, m.id, {"role": "seer", "data": {"pair": [mate.id, a.id], "yes": true}}), "a reading that points at someone always tells them something")
