## Evil's 25% surfacing, with the access check (Michael, Nov 28; Beadle's proposal):
##   - an evil NPC keeps what it was told of a gift (a reading, a claim) in its intel, with who
##     told it, who first said it and who heard it (Evil.note_heard), pooled with its team;
##   - asked about the gift, it passes such a thing on (EVIL_RELAY_SURFACE of the time) only if
##     it could have heard it: it heard it itself, or it has since talked with the teammate who
##     heard it, the teller, or the one who first said it (Evil.plausibly_heard);
##   - never a reading pointing at its Demon (test_hidden_sources).
##   godot --headless --path . --script res://tools/test_evil_access.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const Social = preload("res://sim/social.gd")
const Evil = preload("res://sim/evil.gd")
const Gifts = preload("res://sim/gifts.gd")
const Mind = preload("res://sim/mind.gd")
const Tuning = preload("res://sim/tuning.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

func _world(sd: int):
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(sd, 10)
	g.w.day = 2
	return g.w

## A day on which `n`'s seeded 25% roll for `role` passes (heard_about_role's own draw).
func _passing_day(w, n, role: String) -> int:
	for d in range(2, 40):
		var r := RandomNumberGenerator.new()
		r.seed = hash([w.seed_value, d, n.id, "evil_relay_surface", role])
		if r.randf() < Tuning.Social.EVIL_RELAY_SURFACE:
			return d
	return -1

func _item(src, e: Dictionary) -> Dictionary:
	return {"kind": "reading", "entry": e, "about": "", "from": src.id, "key": "reading:%d:%s" % [int(e["day"]), str(e["role"])]}

## Whether `n`, asked about `role`, would pass on this very reading of `src`'s.
func _surfaces(w, n, role: String, src = null, e: Dictionary = {}) -> bool:
	var h: Dictionary = Social.heard_about_role(w, n, role)
	if src == null:
		return not (h["living"].is_empty() and h["dead"].is_empty())
	return h["keys"].has("player|heard_reading:%s" % Mind.info_eid(src.id, e))

func _init() -> void:
	_access()
	_claims()
	_named_later()
	_converted()
	print("Evil access: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _access() -> void:
	var cases := 0
	var hearer_ok := true
	var pooled_kept := true
	var talked_ok := true
	for sd in range(9900, 9960):
		var w = _world(sd)
		var team: Array = w.living().filter(func(x): return x.is_evil())
		if team.size() < 2:
			continue
		var m = team[0]
		var mate = team[1]
		var goods: Array = w.living_good().filter(func(x): return not x.claim_public)
		var src = null
		var e: Dictionary = {}
		for gd in goods:
			var es: Array = gd.info_log.filter(func(x): return not x.get("shared", false) and not x.get("fake", false) and not str(w.demon_id) in Gifts.implicated(x))
			if not es.is_empty():
				src = gd
				e = es[0]
				break
		if src == null:
			continue
		var role: String = str(e["role"])
		var day: int = _passing_day(w, m, role)
		var mday: int = _passing_day(w, mate, role)
		if day < 0 or mday < 0:
			continue
		cases += 1
		m.npc_trust[src.id] = 0.8
		w.day = 2
		Social._deliver(w, src, m, _item(src, e))
		# The one who heard it can pass it on.
		w.day = day
		hearer_ok = hearer_ok and _surfaces(w, m, role, src, e)
		# Pooled to a teammate who hasn't talked with the hearer, the teller or the reader since: kept.
		# (Unless the teammate heard that reading itself, earlier in the deal: then it's its own.)
		var own: bool = mate.intel.values().any(func(it): return str(it.get("kind", "")) == "heard_reading" and str(it.get("about", "")) == src.id and str(it.get("hearer", "")) == mate.id)
		w.day = 2
		Evil.share_intel(w, m, mate, "test")
		mate.talked_with.erase(m.id)
		mate.talked_with.erase(src.id)
		w.day = mday
		pooled_kept = pooled_kept and (own or not _surfaces(w, mate, role, src, e))
		# Once it has talked with the hearer since, it could have heard: passed on.
		mate.talked_with[m.id] = 2
		talked_ok = talked_ok and _surfaces(w, mate, role, src, e)
	print("access cases: %d" % cases)
	_check(cases >= 8 and hearer_ok, "the evil NPC who heard a reading may pass it on")
	_check(pooled_kept, "a teammate who only pooled it, and hasn't talked with whoever heard, told or read it since, keeps it to itself")
	_check(talked_ok, "once it has talked with the teammate who heard it, it may pass it on")

func _claims() -> void:
	var cases := 0
	var ok := true
	for sd in range(9960, 10000):
		var w = _world(sd)
		var team: Array = w.living().filter(func(x): return x.is_evil())
		var goods: Array = w.living_good().filter(func(x): return not x.claim_public and C_good(x.role))
		if team.is_empty() or goods.is_empty():
			continue
		var m = team[0]
		var s = goods[0]
		var day: int = _passing_day(w, m, s.role)
		if day < 0:
			continue
		cases += 1
		Social._deliver(w, s, m, {"kind": "role_claim", "role": s.role, "about": s.id, "from": s.id, "key": "claim:%s" % s.id})
		w.day = day
		var h: Dictionary = Social.heard_about_role(w, m, s.role)
		ok = ok and h["living"].any(func(item): return item["who"] == s)
	_check(cases >= 8 and ok, "a claim made to an evil NPC is one it may pass on")

func C_good(role: String) -> bool:
	return str(preload("res://sim/content.gd").ROLES.get(role, {}).get("align", "")) == "good"

## Heard unnamed through a relay, then from the reader itself: it now holds it by name (Codex on #632).
func _named_later() -> void:
	var cases := 0
	var ok := true
	for sd in range(9900, 9940):
		var w = _world(sd)
		var team: Array = w.living().filter(func(x): return x.is_evil())
		var goods: Array = w.living_good()
		if team.is_empty() or goods.size() < 2:
			continue
		var m = team[0]
		var src = null
		var e: Dictionary = {}
		for gd in goods:
			var es: Array = gd.info_log.filter(func(x): return not x.get("shared", false) and not x.get("fake", false))
			if not es.is_empty():
				src = gd
				e = es[0]
				break
		if src == null:
			continue
		var relayer = goods.filter(func(x): return x != src)[0]
		m.npc_trust[src.id] = 0.8
		m.npc_trust[relayer.id] = 0.8
		var it: Dictionary = _item(src, e)
		var relayed: Dictionary = it.duplicate(true)
		relayed["relay"] = true
		relayed["key"] = "relay:" + str(it["key"])
		Social._deliver(w, relayer, m, relayed)
		var recs: Array = m.intel.values().filter(func(r): return str(r.get("kind", "")) == "heard_reading" and str(r.get("about", "")) == src.id)
		if recs.is_empty() or not recs[0].get("anon", false):
			continue
		cases += 1
		Social._deliver(w, src, m, it)
		recs = m.intel.values().filter(func(r): return str(r.get("kind", "")) == "heard_reading" and str(r.get("about", "")) == src.id)
		ok = ok and recs.size() == 1 and not recs[0].get("anon", true) and str(recs[0].get("teller", "")) == src.id and str(recs[0].get("hearer", "")) == m.id
	print("named later: %d cases" % cases)
	_check(cases >= 5 and ok, "heard unnamed, then from the reader itself: it holds the reading by name")

## Heard while good, then turned evil (a Revenant's convert): it heard that reading itself, so it
## may pass it on (Codex on #632).
func _converted() -> void:
	var cases := 0
	var ok := true
	for sd in range(9940, 9990):
		var w = _world(sd)
		var goods: Array = w.living_good()
		if goods.size() < 3:
			continue
		var src = null
		var e: Dictionary = {}
		for gd in goods:
			var es: Array = gd.info_log.filter(func(x): return not x.get("shared", false) and not x.get("fake", false) and not str(w.demon_id) in Gifts.implicated(x))
			if not es.is_empty():
				src = gd
				e = es[0]
				break
		if src == null:
			continue
		var c = goods.filter(func(x): return x != src)[0]
		var role: String = str(e["role"])
		var day: int = _passing_day(w, c, role)
		if day < 0:
			continue
		c.npc_trust[src.id] = 0.8
		Social._deliver(w, src, c, _item(src, e))
		w.turn_evil(c, "test: Revenant curse")
		if not c.is_evil():
			continue
		cases += 1
		w.day = day
		ok = ok and _surfaces(w, c, role, src, e)
	print("converted: %d cases" % cases)
	_check(cases >= 5 and ok, "heard while good, then turned evil: it may still pass the reading on")
	# Steward A6: night-1 evil conference and tavern whispers populate talked_with for both participants.
	# The deal is found, not named (Codex on #826): any with at least two evil teammates.
	var w6 = null
	for sd in range(FixtureSeeds.SEEDS_FROM, FixtureSeeds.SEEDS_FROM + FixtureSeeds.SEEDS_COUNT):
		var cand = _world(sd)
		if cand.evil_team().size() >= 2:
			w6 = cand
			break
	if w6 == null:
		_check(false, "a deal with at least two evil teammates")
		return
	var team6: Array = w6.evil_team()
	w6.day = 0
	for p in team6:
		p.talked_with.clear()
	Evil.gather_night_intel(w6)
	var conf_ok: bool = (int(team6[0].talked_with.get(team6[1].id, -1)) == 0 and int(team6[1].talked_with.get(team6[0].id, -1)) == 0)
	_check(conf_ok, "first-night evil conference sets talked_with for teammates")
	w6.day = 2
	for p in w6.living():
		p.loc = "tavern"
		p.busy_with = ""
		p.silenced = false
	for p in team6:
		p.talked_with.clear()
		p.intel.clear()
	for k in range(2, team6.size()):
		team6[k].silenced = true
	Evil.add_intel(w6, team6[0], "walker", w6.living_good()[0].id, 0.5, "test whisper")
	var whispered: bool = false
	for _try in range(25):
		Social.tavern_whispers(w6)
		if int(team6[0].talked_with.get(team6[1].id, -1)) == 2 and int(team6[1].talked_with.get(team6[0].id, -1)) == 2:
			whispered = true
			break
	_check(whispered, "tavern_whispers updates talked_with for both evil speakers when they whisper")

