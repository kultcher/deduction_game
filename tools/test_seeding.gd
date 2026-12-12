## Deliberate seeding (Michael, Nov 28; reading_interpretation.md section 1.7):
##   - a good holder, unclaimed before the town, seeds an unshared reading with someone it trusts
##     at least SEED_TRUST_MIN, about SEED_CHANCE of the time, x SEED_DEMON_BOOST when the reading
##     points at the one it most suspects of being the Demon; one roll per reading and listener;
##   - never below that trust, never once claimed publicly, never for an evil holder;
##   - the one seeded passes it on about SEED_RELAY_CHANCE of the time, its source hidden.
##   godot --headless --path . --script res://tools/test_seeding.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const Gifts = preload("res://sim/gifts.gd")
const Mind = preload("res://sim/mind.gd")
const SocialSeed = preload("res://sim/social_seed.gd")
const Tuning = preload("res://sim/tuning.gd")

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

## Good holders with an unshared reading of their own, and the others.
func _holders(w) -> Array:
	var out: Array = []
	for n in w.living_good():
		if n.info_log.any(func(e): return not e.get("shared", false) and not e.get("fake", false)):
			out.append(n)
	return out

func _init() -> void:
	_rates()
	_gates()
	_pass_on()
	print("Seeding: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _rates() -> void:
	var plain := [0, 0]
	var at_demon := [0, 0]
	var once := true
	# Until the suspected-Demon bucket holds 40 (Quill, Dec 7: at 120 fixed seeds it held 13, and
	# a deal change after #799 put 10 of them over the line: 0.77 against 0.525, while 600 seeds
	# read 0.60. Its one-standard-deviation band at 13 was 0.14, too wide for the 0.2 check).
	# 80 in each (Dec 12): at 40 the suspected-Demon bucket's one-standard-deviation band was 0.077
	# around a true rate near 0.60 (600 seeds), so a 0.2 band from 0.525 failed on a deal shift (#913:
	# 29 of 40, 0.725). At 80 the band is 0.055.
	for sd in range(9500, 11500):
		if plain[0] >= 80 and at_demon[0] >= 80:
			break
		var w = _world(sd)
		var hs: Array = _holders(w)
		if hs.is_empty():
			continue
		var s = hs[0]
		s.claim_public = false
		var others: Array = w.living().filter(func(m): return m != s)
		var l = others[sd % others.size()]
		s.npc_trust[l.id] = 0.8
		var demon: String = SocialSeed.suspected_demon(w, s)
		var e: Dictionary = s.info_log.filter(func(x): return not x.get("shared", false) and not x.get("fake", false))[0]
		var hit: bool = demon != "" and demon in Gifts.implicated(e)
		var did: bool = SocialSeed.maybe_seed(w, s, l)
		var bucket: Array = at_demon if hit else plain
		bucket[0] += 1
		bucket[1] += 1 if did else 0
		# Asked again, the same reading and listener are never rolled twice.
		if not did:
			var again: bool = SocialSeed.maybe_seed(w, s, l)
			once = once and (not again or s.info_log.filter(func(x): return not x.get("shared", false) and not x.get("fake", false)).size() > 1)
	var pp: float = float(plain[1]) / maxf(1.0, float(plain[0]))
	print("seeding: %d of %d plain (%.2f); %d of %d at the suspected Demon" % [plain[1], plain[0], pp, at_demon[1], at_demon[0]])
	_check(plain[0] >= 80 and absf(pp - Tuning.Social.SEED_CHANCE) < 0.15, "a trusted listener is seeded about SEED_CHANCE of the time")
	_check(at_demon[0] >= 80, "enough readings point at the holder's suspected Demon to measure (%d)" % at_demon[0])
	if at_demon[0] >= 10:
		var pd: float = float(at_demon[1]) / float(at_demon[0])
		_check(absf(pd - Tuning.Social.SEED_CHANCE * Tuning.Social.SEED_DEMON_BOOST) < 0.2, "more often when the reading points at its suspected Demon (%.2f)" % pd)
	_check(once, "one roll per reading and listener")

func _gates() -> void:
	var cases := 0
	var low_never := true
	var claimed_never := true
	var evil_never := true
	for sd in range(9700, 9760):
		var w = _world(sd)
		var hs: Array = _holders(w)
		if hs.is_empty():
			continue
		cases += 1
		var s = hs[0]
		var others: Array = w.living().filter(func(m): return m != s)
		var l = others[0]
		s.claim_public = false
		s.npc_trust[l.id] = Tuning.Social.SEED_TRUST_MIN - 0.05
		low_never = low_never and not SocialSeed.maybe_seed(w, s, l)
		var l2 = others[1]
		s.npc_trust[l2.id] = 1.0
		s.claim_public = true
		claimed_never = claimed_never and not SocialSeed.maybe_seed(w, s, l2)
		var ev: Array = w.living().filter(func(m): return m.is_evil())
		if not ev.is_empty():
			var x = ev[0]
			x.npc_trust[l2.id] = 1.0
			evil_never = evil_never and not SocialSeed.maybe_seed(w, x, l2)
	_check(cases >= 20 and low_never, "never to someone trusted below SEED_TRUST_MIN")
	_check(claimed_never, "never once the holder has claimed before the town")
	_check(evil_never, "never by an evil holder")

func _pass_on() -> void:
	var tries := 0
	var passed := 0
	var hidden := true
	var marked := true
	var second_hand_plain := true
	for sd in range(9800, 9980):
		var w = _world(sd)
		var hs: Array = _holders(w)
		if hs.is_empty():
			continue
		var s = hs[0]
		s.claim_public = false
		var goods: Array = w.living_good().filter(func(m): return m != s)
		if goods.size() < 2:
			continue
		var l = goods[0]
		var m = goods[1]
		s.npc_trust[l.id] = 1.0
		# Force the seed by retrying the roll on other readings is not possible; take the seeded cases.
		if not SocialSeed.maybe_seed(w, s, l):
			continue
		marked = marked and l.hearsay.any(func(h): return h.get("seed", false) and str(h.get("from", "")) == s.id)
		l.npc_trust[m.id] = 0.6
		m.npc_trust[l.id] = 0.6
		tries += 1
		var e: Dictionary = l.hearsay.filter(func(h): return h.get("seed", false))[0]["entry"]
		var before_claim: bool = m.known_claims.has(s.id)
		var before_named: bool = m.ledger.has(Mind.info_eid(s.id, e))
		# An ordinary relay of the seeded reading carries no seed mark either (Codex on #622).
		var copy: Dictionary = l.hearsay.filter(func(h): return h.get("seed", false))[0].duplicate()
		copy["key"] = "relay:" + str(copy["key"])
		copy["relay"] = true
		var third = goods[2] if goods.size() > 2 else null
		var seeds_in = func(x) -> int: return x.hearsay.filter(func(h): return h.get("seed", false)).size()
		if third != null:
			var t0: int = seeds_in.call(third)
			load("res://sim/social.gd")._deliver(w, l, third, copy)
			second_hand_plain = second_hand_plain and seeds_in.call(third) == t0
		var m0: int = seeds_in.call(m)
		if SocialSeed.maybe_pass_seed(w, l, m):
			passed += 1
			second_hand_plain = second_hand_plain and seeds_in.call(m) == m0
			# One who already held the reading by name merges it there (as #613 intends); the rest
			# hear it unnamed.
			# The listener may hold more than one seeded reading, and passes on one of them: the
			# check is on whichever that was (Dec 6).
			if not before_named:
				var seeded: Array = l.hearsay.filter(func(h): return h.get("seed", false)).map(func(h): return h["entry"])
				var kept_unnamed: bool = seeded.any(func(x): return m.ledger.has(Mind.anon_reading_eid(x)) and not m.ledger.has(Mind.info_eid(s.id, x)))
				hidden = hidden and (before_claim or not m.known_claims.has(s.id)) and kept_unnamed
	var p: float = float(passed) / maxf(1.0, float(tries))
	print("passed on: %d of %d (%.2f)" % [passed, tries, p])
	_check(marked, "the one seeded remembers the reading as seeded")
	_check(second_hand_plain, "one who hears it passed on, by either route, isn't seeded in turn")
	_check(tries >= 30 and absf(p - Tuning.Social.SEED_RELAY_CHANCE) < 0.17, "and passes it on about SEED_RELAY_CHANCE of the time")
	_check(passed >= 8 and hidden, "passed on, the holder stays unnamed: no claim recorded, kept without its id")
