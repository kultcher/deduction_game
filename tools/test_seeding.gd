## Deliberate seeding (reading_interpretation.md §1.7). Exercise actual decisions on a
## setup-only fixture and a separate fixed rate cohort. #799 and #913 changed which readings reached the boosted sample.
## Never choose a deal by the outcome, or infer the boost from a handful of successes.
## #913 moved the sample. Exact probability, draw and outcome checks cover the rule.
## Four fault probes verified boost, trust equality, retry and source stripping (PR #1013).
extends SceneTree

const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const DEAL_LIMIT = 12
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
var boost_only := 0
var excluded := 0


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL: " + label)


func _init() -> void:
	var sc = ScriptDef.default_script()
	sc.forced = READERS.duplicate()
	sc.secrets.erase("unrequited")
	if not sc.ok(7):
		_check(false, "invalid seeding script: %s" % sc.check(7).errors)
		quit(1)
		return
	_scenarios(sc)
	# Michael, Dec 13 (#1020). Fixed cohort only for rates. All 16 seven-person
	# deals 9500–9515, all fresh good pairs, then eligible second listeners.
	# No replacements. Each bucket needs n > 0 and both outcomes. Expected
	# plain .35, boosted .525, relay .40 at current tuning. The two-sided
	# Hoeffding tolerance is sqrt(log(2000)/(2*n)) per bucket (alpha .001).
	for sd in range(9500, 9516):
		var g = Game.new()
		g.new_case(sd, 7, sc)
		_sample(g.w)
	_rate("plain", Rules.SEED_CHANCE)
	_rate("boost", Rules.SEED_CHANCE * Rules.SEED_DEMON_BOOST)
	_rate("relay", Rules.SEED_RELAY_CHANCE)
	_check(boost_only > 0, "exercise a roll that succeeds only with the Demon boost")
	print("Cohort excluded pairs: ", excluded)
	print("Seeding: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _fresh(s, l, key: String) -> bool:
	return not Social._told(s, l, key) and not Social._told(s, l, "seed:" + key)


# Only inspect the opening state. Reserve separate listeners for the trust
# boundary, ordinary relay, already-told and public-holder checks.
func _cast(g) -> Dictionary:
	var w = g.w
	var s = w.living_with_role("clerk")
	if s == null or s.claim_public or s.info_log.size() != 1:
		return {}
	var e: Dictionary = s.info_log[0]
	if e.role != s.role or e.get("shared", false) or e.get("fake", false):
		return {}
	var key := "reading:%d:%s" % [e.day, e.role]
	var listeners := []
	for n in w.living_good():
		if n == s or not _fresh(s, n, key) or n.known_claims.has(s.id):
			continue
		if n.ledger.has(Mind.info_eid(s.id, e)) or n.ledger.has(Mind.anon_reading_eid(e)):
			continue
		if n.hearsay.any(func(h): return h.get("seed", false)):
			continue
		listeners.append(n)
	if listeners.size() < 4 or not _fresh(s, w.demon(), key):
		return {}
	var via = listeners[1]
	for recipient in listeners.slice(2):
		if Social._told(via, recipient, "relay:" + key) or Social._told(via, recipient, "seedpass:" + key):
			return {}
	return {"holder": s, "listeners": listeners, "entry": e, "key": key}


func _scenarios(sc) -> void:
	var deal := FixtureSeeds.search_deal(_cast, 7, FixtureSeeds.SEEDS_FROM, DEAL_LIMIT, sc)
	if deal.is_empty():
		_check(false, "no private Clerk and four fresh listeners in %d deals" % DEAL_LIMIT)
		return
	print("Seeding scenario deal ", deal.seed)
	var w = deal.g.w
	w.defer_beliefs = true
	var s = deal.holder
	var l = deal.listeners[0]
	var via = deal.listeners[1]
	var to = deal.listeners[2]
	var next_listener = deal.listeners[3]
	var evil = w.demon()
	var e: Dictionary = deal.entry
	evil.npc_trust[l.id] = 1.0
	_blocked(w, evil, l, "evil holder")
	s.npc_trust[l.id] = Rules.SEED_TRUST_MIN - 0.001
	_blocked(w, s, l, "below trust")
	s.npc_trust[l.id] = Rules.SEED_TRUST_MIN
	_seed(w, s, l, e, [], false)
	# #622. Hand the relay a marked copy of a real reading. Its ordinary
	# delivery must strip that marker regardless of the first listener's draw.
	var item := {"kind": "reading", "entry": e, "about": "", "from": s.id, "key": deal.key}
	Social._deliver(w, s, via, item)
	if via.hearsay.is_empty() or via.hearsay.back().get("entry") != e:
		_check(false, "expected a direct reading before relay")
		return
	var marked: Dictionary = via.hearsay.back()
	marked.seed = true
	s.npc_trust[via.id] = 1.0
	_blocked(w, s, via, "already told")
	_relay(w, s, via, next_listener, marked, false)
	var copy: Dictionary = marked.duplicate()
	copy.relay = true
	copy.key = "relay:" + deal.key
	var before: int = to.hearsay.size()
	Social._deliver(w, via, to, copy)
	_check(to.hearsay.size() == before + 1 and not to.hearsay.back().get("seed", false)
		and to.ledger.has(Mind.anon_reading_eid(e)) and not to.ledger.has(Mind.info_eid(s.id, e))
		and not to.known_claims.has(s.id), "ordinary relay strips marker and hides source (#622)")
	s.npc_trust[evil.id] = 1.0
	e.shared = true
	_blocked(w, s, evil, "already shared")
	e.shared = false
	Meeting._go_public(w, s, [], [], false)
	_check(s.claim_public and not e.shared and _fresh(s, evil, deal.key), "public claim with a fresh listener")
	_blocked(w, s, evil, "public holder")


func _sample(w) -> void:
	# Keep the opening belief snapshot. Delivery still uses the real ledger.
	w.defer_beliefs = true
	var good: Array = w.living_good()
	for role in READERS:
		var s = w.living_with_role(role)
		if s == null or s.info_log.size() != 1 or s.claim_public:
			excluded += good.size() - 1
			continue
		var e: Dictionary = s.info_log[0]
		var key := "reading:%d:%s" % [e.day, e.role]
		for l in good:
			if l == s:
				continue
			# Opening conversations can consume a pair (#913). Never refill it.
			if e.get("shared", false) or e.get("fake", false) or not _fresh(s, l, key):
				excluded += 1
				continue
			s.npc_trust[l.id] = 1.0
			_seed(w, s, l, e, good, true)


func _decisions(w, kind: String) -> Array:
	return w.dlog.trace_events().filter(func(ev): return ev.type == "decision" and ev.data.kind == kind)


func _blocked(w, s, l, reason: String) -> void:
	w.dlog.configure_trace(true)
	var did := Seed.maybe_seed(w, s, l)
	_check(not did and _decisions(w, "seed_reading").is_empty(),
		"%d %s to %s: rolled despite %s" % [w.seed_value, s.id, l.id, reason])


func _seed(w, s, l, e: Dictionary, good: Array, sample: bool) -> void:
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
	_record("boost" if boosted else "plain", p, d, did, label, sample)
	if sample and boosted and d.draw >= Rules.SEED_CHANCE and did:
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


func _relay(w, s, l, m, h: Dictionary, sample := true) -> void:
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
	_record("relay", Rules.SEED_RELAY_CHANCE, rolls[0].data.details, did, label, sample)
	if not did:
		_check(m.hearsay.size() == before, label + ": failed roll delivered nothing")
		if not sample:
			return
		# Preserve #1013's cohort protocol. An ordinary telling after a miss
		# gives the recipient the reading, excluding later duplicate trials.
		var copy := h.duplicate()
		copy.key = "relay:" + str(h.key)
		copy.relay = true
		Social._deliver(w, l, m, copy)
	_check(m.hearsay.size() == before + 1 and not m.hearsay.back().get("seed", false),
		label + ": second-hand recipient was not seeded")
	_check(m.ledger.has(Mind.anon_reading_eid(e)) and not m.ledger.has(Mind.info_eid(s.id, e))
		and m.known_claims.has(s.id) == knew, label + ": exact reading kept without naming its holder")


func _record(bucket: String, p: float, d: Dictionary, did: bool, label: String, sample := true) -> void:
	_check(is_equal_approx(d.p, p) and did == (d.draw < p),
		"%s: expected chance %.3f, got %s" % [label, p, d])
	if not sample:
		return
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
