## Deliberate seeding (reading_interpretation.md §1.7). Exercise actual decisions on a
## fixed cohort. #799 and #913 changed which readings reached the boosted sample.
## Never choose a deal by the outcome, or infer the boost from a handful of successes.
## #913 moved the sample. Exact probability, draw and outcome checks cover the rule.
## Four fault probes verified boost, trust equality, retry and source stripping (PR #1013).
extends SceneTree

const Game = preload("res://game/game.gd")
const Gifts = preload("res://sim/gifts.gd")
const Mind = preload("res://sim/mind.gd")
const Meeting = preload("res://sim/mind_meeting.gd")
const Social = preload("res://sim/social.gd")
const Seed = preload("res://sim/social_seed.gd")
const Rules = preload("res://sim/tuning.gd").Social
const ScriptDef = preload("res://sim/script_def.gd")
const READERS = ["clerk", "seer", "archivist"]

var checks := 0
var fails := 0
var attempts := {"plain": 0, "boost": 0, "relay": 0}
var hits := {"plain": 0, "boost": 0, "relay": 0}
var ordinary := 0
var boost_only := 0
var evil_cases := 0
var already_told := 0
var public_cases := 0


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL: " + label)


func _init() -> void:
	for sd in range(9500, 9516):
		_deal(sd)
	_rate("plain", Rules.SEED_CHANCE)
	_rate("boost", Rules.SEED_CHANCE * Rules.SEED_DEMON_BOOST)
	_rate("relay", Rules.SEED_RELAY_CHANCE)
	_check(boost_only > 0, "exercise a roll that succeeds only with the Demon boost")
	_check(ordinary > 0, "exercise the ordinary hearsay route (#622)")
	_check(evil_cases > 0 and public_cases > 0, "exercise both holder exclusions")
	print("Already shared or attempted: ", already_told, ", public: ", public_cases, ", evil: ", evil_cases)
	print("Seeding: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _deal(sd: int) -> void:
	var sc = ScriptDef.default_script()
	sc.forced = READERS.duplicate()
	# The Beloved veto has its own tests. Here every fresh pair should reach the roll.
	sc.secrets.erase("unrequited")
	if not sc.ok(7):
		_check(false, "invalid seeding script: %s" % sc.check(7).errors)
		return
	var g = Game.new()
	g.new_case(sd, 7, sc)
	var w = g.w
	# Judge at deal time, then keep that belief snapshot across these isolated decisions.
	# Delivery still uses the real ledger. No later verdict is under test here.
	w.defer_beliefs = true
	var good: Array = w.living_good()
	var evil = w.evil_team()[0]
	var target = good[0]
	evil.npc_trust[target.id] = 1.0
	_blocked(w, evil, target, "evil holder")
	evil_cases += 1
	for role in READERS:
		var s = w.living_with_role(role)
		if s == null or s.info_log.size() != 1:
			_check(false, "seed %d: expected one private %s reading" % [sd, role])
			continue
		var e: Dictionary = s.info_log[0]
		# Day one can open with an actual conversation. A shared reading or a prior
		# attempt is a blocked case, never a fresh trial (#913, see also seed 9513).
		var key := "reading:%d:%s" % [e.day, e.role]
		for l in good:
			if l == s:
				continue
			if s.claim_public or e.get("shared", false) or Social._told(s, l, key) or Social._told(s, l, "seed:" + key):
				s.npc_trust[l.id] = 1.0
				_blocked(w, s, l, "already shared or tried")
				already_told += 1
				continue
			# Only trust is set directly, to probe the boundary for the same pair.
			s.npc_trust[l.id] = Rules.SEED_TRUST_MIN - 0.001
			_blocked(w, s, l, "below trust")
			s.npc_trust[l.id] = Rules.SEED_TRUST_MIN if l == good[0] or l == good[1] else 1.0
			_seed(w, s, l, e, good)
		# Reserve a fresh listener so the one-roll guard cannot hide a broken public gate.
		if e.get("shared", false) or Social._told(s, evil, key) or Social._told(s, evil, "seed:" + key):
			continue
		Meeting._go_public(w, s, [], [], false)
		_check(s.claim_public and not e.get("shared", false), "public claim without reading: " + role)
		s.npc_trust[evil.id] = 1.0
		_blocked(w, s, evil, "public holder")
		public_cases += 1


func _decisions(w, kind: String) -> Array:
	return w.dlog.trace_events().filter(func(ev): return ev.type == "decision" and ev.data.kind == kind)


func _blocked(w, s, l, reason: String) -> void:
	w.dlog.configure_trace(true)
	var did := Seed.maybe_seed(w, s, l)
	_check(not did and _decisions(w, "seed_reading").is_empty(),
		"%d %s to %s: rolled despite %s" % [w.seed_value, s.id, l.id, reason])


func _seed(w, s, l, e: Dictionary, good: Array) -> void:
	var label := "%d %s to %s (%s)" % [w.seed_value, s.id, l.id, e.role]
	var suspect := Seed.suspected_demon(w, s)
	var boosted := suspect != "" and suspect in Gifts.implicated(e)
	var p: float = Rules.SEED_CHANCE * (Rules.SEED_DEMON_BOOST if boosted else 1.0)
	w.dlog.configure_trace(true)
	var did := Seed.maybe_seed(w, s, l)
	var again := Seed.maybe_seed(w, s, l)
	var rolls := _decisions(w, "seed_reading")
	_check(not again and rolls.size() == 1, label + ": exactly one attempt, including on a miss")
	if rolls.size() != 1:
		return
	var d: Dictionary = rolls[0].data.details
	_check(d.at_demon == boosted and d.to == l.id, label + ": correct listener and suspect")
	_record("boost" if boosted else "plain", p, d, did, label)
	if boosted and d.draw >= Rules.SEED_CHANCE and did:
		boost_only += 1
	var marked: Array = l.hearsay.filter(func(h): return h.get("seed", false))
	var received: Array = marked.filter(func(h): return h.get("from") == s.id and h.get("entry") == e)
	_check(received.size() == int(did), label + ": only the seeded reading is marked")
	if not did or received.size() != 1 or marked.size() != 1:
		return
	# One seed in hand, so a second reading cannot account for a successful retry.
	for m in good:
		if m != s and m != l and not m.ledger.has(Mind.info_eid(s.id, e)) and not m.ledger.has(Mind.anon_reading_eid(e)):
			_relay(w, s, l, m, received[0])


func _relay(w, s, l, m, h: Dictionary) -> void:
	var label := "%d %s via %s to %s" % [w.seed_value, s.id, l.id, m.id]
	var e: Dictionary = h.entry
	var before: int = m.hearsay.size()
	var knew: bool = m.known_claims.has(s.id)
	w.dlog.configure_trace(true)
	var did := Seed.maybe_pass_seed(w, l, m)
	var again := Seed.maybe_pass_seed(w, l, m)
	var rolls := _decisions(w, "seed_relay")
	_check(not again and rolls.size() == 1, label + ": one pass attempt per recipient")
	if rolls.size() != 1:
		return
	_record("relay", Rules.SEED_RELAY_CHANCE, rolls[0].data.details, did, label)
	if not did:
		_check(m.hearsay.size() == before, label + ": failed roll delivered nothing")
		# An ordinary relay of the same marked item must strip its flag too (#622).
		var copy := h.duplicate()
		copy.key = "relay:" + str(h.key)
		copy.relay = true
		Social._deliver(w, l, m, copy)
		ordinary += 1
	_check(m.hearsay.size() == before + 1 and not m.hearsay.back().get("seed", false),
		label + ": second-hand recipient was not seeded")
	_check(m.ledger.has(Mind.anon_reading_eid(e)) and not m.ledger.has(Mind.info_eid(s.id, e))
		and m.known_claims.has(s.id) == knew, label + ": exact reading kept without naming its holder")


func _record(bucket: String, p: float, d: Dictionary, did: bool, label: String) -> void:
	_check(is_equal_approx(d.p, p) and did == (d.draw < p),
		"%s: expected chance %.3f, got %s" % [label, p, d])
	attempts[bucket] += 1
	hits[bucket] += int(did)


func _rate(bucket: String, p: float) -> void:
	var n: int = attempts[bucket]
	print("%s: %d/%d, expected %.3f" % [bucket, hits[bucket], n, p])
	# Secondary smoke check on distinct keyed draws, not an estimate of town balance.
	# Two-sided Hoeffding margin at 0.001 per bucket. Exact checks above catch tuning errors.
	_check(n > 0 and hits[bucket] > 0 and hits[bucket] < n and
		absf(float(hits[bucket]) / n - p) <= sqrt(log(2000.0) / (2.0 * n)),
		bucket + ": expected both outcomes and a plausible rate")
