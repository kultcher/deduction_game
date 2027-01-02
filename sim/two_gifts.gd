## "That isn't what you told me" (docs/design/private_and_public_claims.md, "The smallest useful fix"; Michael, Jan 1: "Yes to the small fix"). Someone told
## one gift in private, who then hears the same person claim another before the town, says so at the meeting, once. Only with "Good townsfolk may lie" on.
##   - A friend keeps it to themselves when it looks like hiding: a gift the Demon wants, behind a modest one. So does someone who loves the claimant in secret.
##   - Evil told in private says nothing, and goes by what it was told (Evil.known_role; Michael, Dec 24).
##   - Everyone else weighs the two of them, as they do two tellings of a dead soul's reading (RelayContest): they side with the one they trust more, or
##     neither. Siding with whoever was told, they hold the private claim too, second-hand and dated when it was made (Lantern, Jan 2). It costs neither any trust.
## What they make of the two claims is the judge's (workshop/withdrawn_claims.gd, confide). Until evil can make this up, it's always true.
extends RefCounted

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")

static func _mind(): return load("res://sim/mind.gd")

## The gift `s` told `n` in private before claiming another before the town, as {role, card}, or {}. Their own word for it, never somebody else's.
static func told_first(w, n, s) -> Dictionary:
	var known: Dictionary = n.known_claims.get(s.id, {})
	var role: String = str(known.get("role", ""))
	if not w.good_lies or n.is_evil() or not s.claim_public or role in ["", str(s.claimed_role)] or str(known.get("via", "")) != s.id:
		return {}
	var card: Dictionary = n.ledger.get(_mind().claim_eid(s.id, role), {}).get("meta", {}).get("workshop_card", {})
	var public: Array = w.public_claims.filter(func(pc): return pc.who == s.id and pc.role == s.claimed_role)
	if card.is_empty() or public.is_empty() or int(card.get("observed_at", {}).get("day", 99)) > int(public[-1].day):
		return {}   # told only afterwards, in confidence: nothing to call them out for
	return {"role": role, "card": card}

## Whether `n` would say so before the town, and hasn't yet.
static func would_say(w, n, s) -> bool:
	if n == s or not n.alive or n.silenced or not s.alive or n.dialogue_memory.get("two_gifts_said", {}).has(s.id):
		return false
	var told: Dictionary = told_first(w, n, s)
	if told.is_empty() or (str(n.secret_mod) == "unrequited" and str(n.beloved) == s.id):
		return false
	return not (looks_like_hiding(told.role, str(s.claimed_role)) and float(n.npc_trust.get(s.id, 0.5)) >= Tuning.Meeting.VOUCH_MIN_TRUST)

## The judge's own test (WithdrawnClaims.confide).
static func looks_like_hiding(was: String, said: String) -> bool:
	return load("res://sim/safety_lie.gd").worth_hiding(was) and load("res://workshop/good_liars.gd").safe(said)

## On `n`'s turn: says it of one person, and the town weighs it.
static func say(w, n, lines: Array, facts: Array) -> void:
	for id in n.known_claims.keys():
		var s = w.by_id.get(str(id))
		if s == null or not would_say(w, n, s):
			continue
		var told: Dictionary = told_first(w, n, s)
		n.dialogue_memory.get_or_add("two_gifts_said", {})[s.id] = w.day
		var old: String = C.role_name(told.role)
		var new: String = C.role_name(str(s.claimed_role))
		lines.append(_mind().say_voiced(n, "two_gifts_told", "That isn't what you told me, %s. You told me you were the %s." % [s.name, old], {"claimant": s.name, "old": old, "new": new}))
		facts.append({"kind": "claim", "subject": [s.id], "role": told.role, "source": s.id, "via": n.id, "public": true, "passed_on": true, "observed_at": told.card.observed_at.duplicate(),
			"text": "Via %s: %s told them in private they were the %s." % [n.name, s.name, old]})
		var sides := {"told": [], "claimant": [], "neither": [], "knew": []}
		for l in w.living():
			if l != n and l != s:
				sides[_weigh(w, l, n, s, told)].append(l.id)
		w.dlog.add("two_gifts", n.id, s.id, {"told": told.role, "said": str(s.claimed_role), "sides": sides, "claimant_evil": s.is_evil()},
			"%s tells the town that %s, who claims the %s, told them in private they were the %s; %d side with %s, %d with %s." % [n.name, s.name, new, old, sides.told.size(), n.name, sides.claimant.size(), s.name])
		return

## Whom `l` sides with: "told", "claimant" or "neither"; "knew" if they'd heard it from the claimant too.
static func _weigh(w, l, n, s, told: Dictionary) -> String:
	if l.is_evil() and not s.is_evil():
		# It knows a good person's true word when it hears one (Evil.known_role goes by the private claim). Its good cover weighs the two like anyone.
		load("res://sim/evil.gd").note_heard(w, l, s, {"kind": "role_claim", "from": s.id, "role": told.role})
	if str(l.known_claims.get(s.id, {}).get("via", "")) == s.id:
		return "knew"   # they keep what they were told themselves, at full strength
	var with_told: float = float(l.npc_trust.get(n.id, 0.5))
	var with_claimant: float = float(l.npc_trust.get(s.id, 0.5))
	if with_told == with_claimant:
		return "neither"
	if with_told < with_claimant:
		return "claimant"
	_mind().hear_claim(w, l, s.id, told.role, C.RELAY_WEIGHT * _mind().heard_weight(l, n), "passed_on", told.card)
	# What they'd go by from now on, as the one who was told does (Lantern, Jan 2).
	l.known_claims[s.id] = {"role": told.role, "readings": l.known_claims.get(s.id, {}).get("readings", []) if str(l.known_claims.get(s.id, {}).get("role", "")) == told.role else [],
		"via": n.id, "first_claimed_day": int(told.card.observed_at.day)}
	return "told"
