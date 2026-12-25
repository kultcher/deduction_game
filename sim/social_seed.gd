## Deliberate seeding (Michael, Nov 28; docs/design/reading_interpretation.md section 1.7).
##
## A good holder that hasn't claimed before the town may pass an unshared reading of its own to
## someone it trusts, so the town is pointed the right way without the holder exposing itself:
## at least Tuning.Social.SEED_TRUST_MIN trust, SEED_CHANCE of the time, x SEED_DEMON_BOOST when
## the reading points at the one it most suspects of being the Demon. One roll per reading and
## listener, at most one seed per conversation.
##
## The person seeded passes the reading on SEED_RELAY_CHANCE of the time, once per other person
## it talks with, as an ordinary relay: the source hidden while it lives (Social.relay_hides_source).
## Every roll is seeded from the deal, the day and who's talking, and logged as a decision.
extends RefCounted

const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const Gifts = preload("res://sim/gifts.gd")
const Burdens = preload("res://sim/burdens.gd")

static var _social_script

static func _social():
	if _social_script == null:
		_social_script = load("res://sim/social.gd")
	return _social_script

static func _roll(w, parts: Array) -> float:
	var r := RandomNumberGenerator.new()
	r.seed = hash([w.seed_value] + parts)
	return r.randf()

## The one `n` most suspects of being the Demon: its belief model's Demon chances when staged
## (as the Seer ranks them, #549), else its top suspect. "" if no one.
static func suspected_demon(w, n) -> String:
	var chances: Dictionary = load("res://workshop/demon_candidates.gd").demon_chances_of_npc(n)
	var best: String = ""
	var best_p: float = 0.0
	for pid in chances:
		if pid != n.id and w.by_id.has(pid) and w.by_id[pid].alive and float(chances[pid]) > best_p:
			best = pid
			best_p = float(chances[pid])
	if best != "":
		return best
	var ranked: Array = _social().Mind.ranked_suspects(w, n)
	return ranked[0].id if not ranked.is_empty() else ""

## `s` may seed one of its own unshared readings with `l`. Returns whether it did.
static func maybe_seed(w, s, l) -> bool:
	if s.is_evil() or s.claim_public or not s.alive or not l.alive:
		return false
	if load("res://sim/scripted_case.gd").holds_readings(w, s):
		return false  # the tutorial's held readings stay held, seeded or not
	var trust: float = float(s.npc_trust.get(l.id, 0.5))
	if trust < Tuning.Social.SEED_TRUST_MIN:
		return false
	var Soc = _social()
	var demon: String = ""
	for e in s.info_log:
		var key: String = Gifts.telling_key(e)
		if e.get("shared", false) or e.get("fake", false) or Gifts.withdrawn(e) or Soc._told(s, l, key) or Soc._told(s, l, "seed:" + key) or not Gifts.follows_on(s, l, e):
			continue
		if C.has_role_def(str(e.get("role", ""))) and not C.role_def(str(e.get("role", ""))).may_share_reading(w, s, e):
			continue
		if Burdens.withholds_for_beloved(w, s, e):
			continue
		Soc._mark(s, l, "seed:" + key)  # one roll per reading and listener
		if demon == "":
			demon = suspected_demon(w, s)
		var at_demon: bool = demon != "" and demon in Gifts.implicated(e)
		var p: float = Tuning.Social.SEED_CHANCE * (Tuning.Social.SEED_DEMON_BOOST if at_demon else 1.0)
		var draw: float = _roll(w, [w.day, s.id, l.id, key, "seed"])
		w.dlog.decision(s.id, "seed_reading", "seed", draw < p, {"p": p, "draw": draw, "to": l.id, "day": int(e["day"]), "role": str(e["role"]), "at_demon": at_demon, "trust": trust})
		if draw >= p:
			continue
		Soc._deliver(w, s, l, {"kind": "reading", "entry": e, "about": "", "from": s.id, "key": key})
		for i in range(l.hearsay.size() - 1, -1, -1):
			var h: Dictionary = l.hearsay[i]
			if str(h.get("kind", "")) == "reading" and str(h.get("from", "")) == s.id and h.get("entry") == e:
				h["seed"] = true
				break
		w.dlog.think(s.id, "seed_reading", "Seeds a reading with %s, to pass on without naming them." % l.name, {"to": l.id, "day": int(e["day"]), "role": str(e["role"])})
		return true
	return false

## `l`, seeded, may pass a seeded reading on to `m`. Returns whether it did.
static func maybe_pass_seed(w, l, m) -> bool:
	if l.is_evil() or not l.alive or not m.alive:
		return false
	var Soc = _social()
	for h in l.hearsay:
		if not h.get("seed", false) or Gifts.withdrawn(h.get("entry", {})) or str(h.get("from", "")) == m.id:
			continue
		var rkey: String = "relay:" + str(h["key"])
		if Soc._told(l, m, rkey) or Soc._told(l, m, "seedpass:" + str(h["key"])):
			continue
		# Under the spell, a seeded reading against its beloved stays with it, unmarked, so it may
		# pass once the spell breaks (Codex on #654).
		if Burdens.gossip_against_beloved(w, l, {"kind": "reading", "relay": true, "from": str(h.get("from", "")), "entry": h.get("entry", {}), "about": str(h.get("about", ""))}):
			continue
		Soc._mark(l, m, "seedpass:" + str(h["key"]))
		var draw: float = _roll(w, [w.day, l.id, m.id, str(h["key"]), "seed_relay"])
		var p: float = Tuning.Social.SEED_RELAY_CHANCE
		w.dlog.decision(l.id, "seed_relay", "pass on", draw < p, {"p": p, "draw": draw, "to": m.id, "from": str(h.get("from", ""))})
		if draw >= p:
			continue
		var r: Dictionary = h.duplicate()
		r["key"] = rkey
		r["relay"] = true
		r.erase("seed")
		Soc._deliver(w, l, m, r)
		return true
	return false
