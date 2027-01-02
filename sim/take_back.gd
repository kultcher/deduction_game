## Taking a public claim back (docs/design/good_lies.md, section 4; Michael, Dec 24): "I said I was the Martyr. I lied. I'm the
## Seer." Once a game each, before the town, and only with "Good townsfolk may lie" on (World.good_lies). This is the act and
## its record; what a listener makes of it is the judge's (workshop/withdrawn_claims.gd, Lantern).
##   - the old gift's readings, told or not, are disowned: nobody goes on repeating or citing them, and what they did to the
##     town's view of anyone they named is undone;
##   - whoever hears it holds a "claim_withdrawn" card, and trusts the teller less, the more so if they had acted on the lie;
##   - the new gift is then claimed as any gift is, with its readings.
## Evil does it when it has been caught (cornered), and only for a gift that explains every night it's known to have been out.
## It tries, in order (Michael, Dec 25): its safe spare; a guess at a gift nobody has claimed, once most of the town has; and, as
## rarely as any double claim, a gift someone good has claimed. Otherwise it stands firm. Good people take back only a lie told to stay safe (sim/safety_lie.gd), and only for the truth.
extends RefCounted

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Gifts = preload("res://sim/gifts.gd")
const ValueTally = preload("res://sim/value_tally.gd")
const Evidence = preload("res://workshop/live_evidence.gd")
const OwnGiftDoubt = preload("res://workshop/own_gift_doubt.gd")
const KIND = "claim_withdrawn"

static func _evil(): return load("res://sim/evil.gd")
static func _mind(): return load("res://sim/mind.gd")
static func _meeting(): return load("res://sim/mind_meeting.gd")

static func done(w, id: String) -> bool:
	return w.claims_withdrawn.any(func(r): return str(r.who) == id)

## The gift `n` would change to at its turn, with why, or {}: {now, why, cause}.
static func wants(w, n) -> Dictionary:
	if w.good_lies and not n.is_evil():
		var clean: Dictionary = load("res://sim/safety_lie.gd").comes_clean(w, n)
		return {} if clean.is_empty() else {"now": str(n.role), "why": clean.why, "cause": clean.cause, "how": "truth", "rival": ""}
	if not w.good_lies or not n.is_evil() or n.turned or n.silenced or not n.claim_public or done(w, n.id):
		return {}  # a turned soul keeps its own gift as its cover, and it's true
	if n.id in w.meeting.get("nominated", []) or str(w.meeting.get("block", "")) == n.id:
		return {}  # just before a vote on them it looks like panic (Beadle; good_lies.md, section 4)
	var caught: Dictionary = cornered(w, n)
	if caught.is_empty():
		return {}
	var next: Dictionary = next_gift(w, n)
	if next.is_empty():
		_think_once(w, n, "Caught (%s), but no gift it could take explains it: stands by the %s." % [caught.why, C.role_name(n.claimed_role)], caught.cause)
		return {}
	# The sharper it is, the sooner it sees it must (good_lies.md: "a cunning evil does it early and a dull one late"): its Insight, a meeting.
	if n.dialogue_memory.get("take_back_weighed", -1) == w.day:
		return {}
	n.dialogue_memory["take_back_weighed"] = w.day
	if not w.decision_roll(n, "take_back_claim", clampf(float(n.traits.get("insight", 0.5)), 0.0, 1.0), {"cause": caught.cause, "to": next.role, "how": next.how}):
		return {}
	return {"now": next.role, "why": caught.why, "cause": caught.cause, "how": next.how, "rival": next.get("rival", "")}

## What has given `n`'s claimed gift the lie before the town, by what the town has been told: {cause, why}, or {}.
static func cornered(w, n) -> Dictionary:
	var role: String = str(n.claimed_role)
	for nd in seen_out(w, n):
		if not load("res://sim/mind_press.gd").bluff_duty_covers(w, n, role, nd):
			return {"cause": "seen_out", "why": "seen out on night %d, which the %s doesn't explain" % [nd, C.role_name(role)]}
	# The real holder has claimed, and the town trusts them more. Not a double claim it chose: there the rival is the point.
	if str(n.dialogue_memory.get("double_claim", {}).get("role", "")) != role:
		for id in standing(w).filter(func(pc): return str(pc.role) == role and str(pc.who) != n.id).map(func(pc): return str(pc.who)):
			var r = w.by_id[id]
			if r.alive and not r.is_evil() and _evil().public_heat(w, n) > _evil().public_heat(w, r):
				return {"cause": "real_holder", "why": "%s claims the %s too, and the town believes them" % [r.name, C.role_name(role)]}
	for e in n.info_log:
		var named: Array = Gifts.implicated(e) if e.get("shared", false) and not e.get("disowned", false) and str(e.get("role", "")) == role else []
		if not named.is_empty() and load("res://sim/social.gd")._asserts_evil(e) and named.all(func(id): return _evil().proven_innocent(w, id)):
			return {"cause": "proven_false", "why": "its reading spoke against %s, now proven good" % w._names(named)}
	return {}

## The nights before today the town has been told `n` was seen out, each with the block.
static func seen_out(w, n) -> Dictionary:
	var out: Dictionary = {}
	for p in w.npcs:
		for k in p.told_to:
			var parts: PackedStringArray = str(k).split(":")
			if str(k).begins_with("town|sighting:") and parts.size() >= 5 and parts[2] == n.id and int(parts[4]) == C.NIGHT and int(parts[3]) < w.day:
				out[int(parts[3])] = parts[5] if parts.size() > 5 else ""
	return out

## What it would claim instead: {role, how: "spare" | "guess" | "double", rival}, or {}.
static func next_gift(w, n) -> Dictionary:
	var bait: Dictionary = load("res://sim/bait.gd").excuse(w, n)
	if not bait.is_empty():
		return bait
	var role: String = spare_gift(w, n)
	if role != "":
		return {"role": role, "how": "spare"}
	role = guess_gift(w, n)
	if role != "":
		return {"role": role, "how": "guess"}
	return double_gift(w, n)

## Whether `role` would do: no teammate means to claim it, and it explains every night `n` has been seen out. Not one that would
## have had it away from a window it has told of seeing from.
static func _fits(w, n, role: String) -> bool:
	if role in w.evil_plan.get("bluffs", {}).values() + [str(n.claimed_role)] or C.ROLES.get(role, {}).get("align", "") != "good":
		return false
	if (role == "monitor" or C.ROLES[role].get("night_walk", false)) and _evil().has_shared_window_sighting(w, n):
		return false
	if not load("res://sim/martyr_declare.gd").may_bluff(w, role):
		return false
	return seen_out(w, n).keys().all(func(nd): return would_cover(w, n, role, nd))

## A gift from evil's pool, which nobody good was dealt, that nobody it knows of claims.
static func spare_gift(w, n) -> String:
	for role in w.bluffs:
		if _fits(w, n, role) and _meeting().rival_claimants(w, n, role).is_empty():
			return role
	return ""

## A gift on the script that nobody has claimed and it hasn't been told anyone holds: a guess, once more of the living good have
## claimed than haven't (Michael, Dec 25). It goes by what has been claimed, never by who really holds it: a real holder
## can speak up.
static func guess_gift(w, n) -> String:
	var others: Array = w.living_good()
	if w.case_script == null or others.filter(func(g): return _known(w, n, g) != "").size() * 2 <= others.size():
		return ""
	var taken: Array = w.public_claims.map(func(pc): return str(pc.role)) + w.npcs.filter(func(g): return g != n).map(func(g): return _known(w, n, g))
	var left: Array = w.case_script.town.filter(func(r): return not r in taken and not r in w.bluffs and _fits(w, n, str(r)))
	if left.is_empty():
		return ""
	# The same guess however often it's weighed, and off the world's own stream.
	var r := RandomNumberGenerator.new()
	r.seed = hash([w.seed_value, n.id, "take_back_guess"])
	return str(left[r.randi_range(0, left.size() - 1)])

## A gift someone good has claimed, taken on purpose when nothing else is left: a real Minion only, on the one roll it has for any
## double claim (Michael, Dec 25: "the same small chance it has in other situations"). How suspected it is doesn't stop it, as it does
## elsewhere, since it has just been caught.
static func double_gift(w, n) -> Dictionary:
	if not C.is_minion(n.role) or n.turned or n.id == w.demon_id or n.role == "scion" or _meeting().double_claim_draw(w, n) >= Tuning.Evil.MINION_DOUBLE_CLAIM_CHANCE:
		return {}
	for pc in standing(w):
		var g = w.by_id[pc.who]
		if g != n and g.alive and not _evil().is_teammate(w, n, g.id) and _fits(w, n, str(pc.role)):
			return {"role": str(pc.role), "how": "double", "rival": g.id}
	return {}

## The gift `n` knows `g` to claim, before the town or as it was told, or "".
static func _known(_w, n, g) -> String:
	var role: String = _evil().known_role(n, g)
	return role if not role in ["", "none"] else str(n.known_claims.get(g.id, {}).get("role", ""))

## Whether `role` would explain a night out, once its story for that night is made up (_new_cover): a Night Watch goes
## by its reports, which it hasn't got yet.
static func would_cover(w, n, role: String, nd: int) -> bool:
	if role == "nightwatch":
		return nd >= C.role_def(role).min_gift_day
	return load("res://sim/mind_press.gd").bluff_duty_covers(w, n, role, nd)

## `n` takes its public claim back before the town and claims `now` instead. Adds the lines and cards. `share`: it tells its readings with the new claim;
## `say_held`: keeping them, it says so.
static func take_back(w, n, now: String, why: String, lines: Array, facts: Array, how: String = "", rival: String = "", share: bool = true, say_held: bool = true) -> Dictionary:
	if not w.good_lies or not n.claim_public or done(w, n.id) or now == n.claimed_role or C.ROLES.get(now, {}).get("align", "") != "good" \
			or (not n.is_evil() and now != n.role):  # someone good comes back to the truth
		return {}
	var was: String = str(n.claimed_role)
	var baited: bool = how == "bait" or load("res://sim/bait.gd").baiting(n)
	var hearers: Array = w.living().filter(func(l): return l != n)
	var rec: Dictionary = {"who": n.id, "was": was, "now": now, "day": w.day, "phase": w.phase, "venue": "meeting", "hearers": hearers.map(func(l): return l.id), "why": why, "how": how}
	w.claims_withdrawn.append(rec)
	# What each hearer had known and done, before anything is undone.
	var acted: Array = hearers.filter(func(l): return _acted_on(w, l, n)).map(func(l): return l.id)
	_disown(w, n, was)
	if n.is_evil():
		_new_cover(w, n, was, now)
		if how == "double":
			n.dialogue_memory["double_claim"] = {"day": w.day, "rival": rival, "role": now}
	# Each voice has its own line, giving fear as the reason (Michael, Dec 25); this is only the fallback. A claim made as bait for the Demon, or that
	# evil says was, has one of its own. The claim line that follows names the new gift.
	if baited:
		lines.append(_mind().say_voiced(n, "take_back_bait", "I told you I was the %s. That was bait, for the Demon." % C.role_name(was), {"role": C.role_name(was)}))
	else:
		lines.append(_mind().say_voiced(n, "take_back_claim", "I told you I was the %s. That wasn't true. I was afraid." % C.role_name(was), {"role": C.role_name(was)}))
	facts.append(card_of(w, rec))
	for l in hearers:
		var known: Dictionary = l.known_claims.get(n.id, {})
		var knew: bool = str(known.get("role", "")) == now   # told the truth of it in private already
		forget(w, l, rec)
		hear(w, l, rec)
		if knew or l.is_evil():
			continue
		# It costs trust: a flat loss, and as much again from someone who had acted on it (Michael, Dec 25).
		var before: float = float(l.npc_trust.get(n.id, 0.5))
		ValueTally.set_npc(l, n.id, clampf(before - Tuning.Social.TRUST_ACCUSED_ME * (2.0 if l.id in acted else 1.0), 0.0, 1.0), "took back a claim")
		w.dlog.add("npc_trust", l.id, n.id, {"from": snappedf(before, 0.01), "to": snappedf(l.npc_trust[n.id], 0.01), "why": "claim_withdrawn", "acted": l.id in acted},
			"%s trusts %s less: they took back their claim to be the %s%s." % [l.name, n.name, C.role_name(was), ", which %s had acted on" % l.name if l.id in acted else ""])
	w.dlog.add(KIND, n.id, "", {"was": was, "now": now, "why": why, "how": how, "acted": acted, "lie": n.is_evil()}, "%s takes back the %s and claims the %s: %s." % [n.name, C.role_name(was), C.role_name(now), why])
	if n.is_evil():
		w.dlog.think(n.id, "lie", "Gives up the %s and claims the %s instead%s: %s." % [C.role_name(was), C.role_name(now), {"guess": ", guessing that nobody living holds it", "double": ", though %s has claimed it" % (w.by_id[rival].name if rival != "" else "someone")}.get(how, ""), why], {"lie": true, "why": why, "from": was, "to": now})
	n.claim_public = false
	n.claimed_role = ""
	_meeting()._go_public(w, n, lines, facts, share, say_held, share)
	return rec

## The card a take-back leaves, stamped with when it was said, whenever it's heard.
static func card_of(w, rec: Dictionary) -> Dictionary:
	return {"kind": KIND, "source": rec.who, "subject": [rec.who], "role": rec.was, "now": rec.now, "day": rec.day, "phase": rec.phase,
		"text": "%s takes back their claim to be the %s." % [w.by_id[rec.who].name, C.role_name(rec.was)]}

## What `l` had been told of the old gift in private: the claim is forgotten, and its readings aren't passed on (Bailiff on #1468).
static func forget(_w, l, rec: Dictionary) -> void:
	if str(l.known_claims.get(rec.who, {}).get("role", "")) == str(rec.was):
		l.known_claims.erase(rec.who)
	for h in l.hearsay:
		if str(h.get("kind", "")) == "reading" and str(h.get("from", "")) == str(rec.who) and h.get("entry") is Dictionary and str(h.entry.get("role", "")) == str(rec.was):
			h.entry["withdrawn_day"] = int(rec.day)

## Whether a reading tells `l` nothing new: it points at nobody, and they already believed everyone it clears to be good. Taking back a lie
## like that brings someone more scrutiny, not the full weight of one that hurt or cleared somebody (Michael, Dec 29: "It should result
## in increased scrutiny on that person, but not damn them"). It goes by what this listener thought, never by who is telling, so
## evil gets it only for a teammate they had no doubt of. One that names nobody needs none: it has no harm to count.
static func already_held(l, teller: String, e: Dictionary) -> bool:
	var cleared: Array = Gifts.clears(e).filter(func(x): return str(x) != teller)
	return not cleared.is_empty() and Gifts.implicated(e).all(func(x): return str(x) == teller) \
		and cleared.all(func(x): return str(x) == l.id or believes_good(l, str(x)))

## Whether `l` already believes `id` good, by the chance of evil its last judgement gave. Never for someone it hasn't judged.
static func believes_good(l, id: String) -> bool:
	return float(l.get_meta(OwnGiftDoubt.META, {}).get("posterior", {}).get(id, 1.0)) <= Tuning.Workshop.HOLDS_GOOD_BELOW

## The readings told under the old gift that told `l` nothing new, by their cards' ids.
static func no_news(l, rec: Dictionary) -> Array:
	var out: Array = []
	var mind = l.shadow if l.is_evil() and l.shadow != null else l
	for e in mind.ledger.values():
		for r in e.get("meta", {}).get("workshop_receipts", {}).values():
			if r.get("no_news", false) and str(r.get("source", "")) == str(rec.who) and str(r.get("content", {}).get("role", "")) == str(rec.was):
				out.append(str(r.id))
	out.sort()
	return out

## `l` hears of it: the judge's receipt, in the shape agreed with Lantern (#1452), with the readings that had told them nothing new.
static func hear(w, l, rec: Dictionary) -> void:
	var card: Dictionary = card_of(w, rec)
	var repeated: Array = no_news(l, rec)
	if not repeated.is_empty():
		card["repeated"] = repeated
	_mind().ledger_hear(w, l, "withdrawn:%s" % rec.who, [], 1.0, [rec.who, -1, "role"], {"kind": KIND, "how": "public", "role": rec.was, "who": rec.who, "workshop_card": Evidence.normalize_card(card)})

## The claims that still stand: every public claim but those taken back.
static func standing(w) -> Array:
	if w.claims_withdrawn.is_empty():
		return w.public_claims
	return w.public_claims.filter(func(pc): return not w.claims_withdrawn.any(func(r): return r.who == pc.who and r.was == pc.role and int(pc.day) <= int(r.day)))

## Whether `l` had spoken against, nominated or voted to hang someone a reading told under the old gift pointed at, once it was told.
static func _acted_on(w, l, n) -> bool:
	for i in range(w.public_log.size()):
		var e: Dictionary = w.public_log[i]
		if str(e.kind) != "reading" or not _own_reading(n, e):
			continue
		for j in range(i + 1, w.public_log.size()):
			var a: Dictionary = w.public_log[j]
			if str(a.by) == l.id and str(a.kind) in ["accusation", "nomination", "vote_yes"] and a.subjects.any(func(x): return x in e.subjects):
				return true
	return false

## Whether this public event is `n`'s own reading being told, or whom one cleared: not a dead person's that it passed on (Bailiff on #1468).
static func _own_reading(n, e: Dictionary) -> bool:
	return str(e.by) == n.id and str(e.kind) in ["reading", "clear"] and not e.get("data", {}).get("relayed", false)

## Everything told under the old gift falls. The entries stay, disowned, so the reveal and the player's cards still have them.
static func _disown(w, n, was: String) -> void:
	C.role_def(was).drop_kept(n)  # what it kept back (a Gainsayer's third fact) falls with the rest
	for i in range(n.info_log.size()):
		var e: Dictionary = n.info_log[i]
		if str(e.get("role", "")) == was and not e.get("disowned", false):
			# One nobody ever heard isn't a lie told, for the end-of-case list, as when a planned bluff is dropped (MindMeeting._change_bluff).
			if e.get("fake", false) and not e.get("shared", false) and not _evil()._lie_committed(n, i):
				for le in w.dlog.entries:
					if le["type"] == "fake_info" and le["actor"] == n.id and str(le["data"].get("role", "")) == was and str(le["data"].get("text", "")) == str(e.get("text", "")) \
							and int(le["data"].get("day", -1)) == int(e.get("day", -1)):
						le["type"] = "fake_info_dropped"
			e["disowned"] = true
			e["withdrawn_day"] = w.day
	# What its readings did to the town's view of whoever they named, for or against (Evil._heat_of).
	for e in w.public_log:
		if _own_reading(n, e):
			e["withdrawn"] = true

## Evil's plan moves to the new gift, and its cover mind forgets the old one's readings, as _change_bluff does before a claim.
static func _new_cover(w, n, was: String, now: String) -> void:
	w.evil_plan["bluffs"][n.id] = now
	if n.shadow != null:
		var s = n.shadow
		for e in s.info_log:
			if str(e.get("role", "")) == was:
				s.ledger.erase(_mind().info_eid(s.id, e))
		s.info_log = s.info_log.filter(func(e): return str(e.get("role", "")) != was)
		s.applied_info = s.info_log.size()
		s.role = now
		n.shadow_seen["fake"] = n.info_log.size()
	_evil().backfill_start_reading(w, n, now)
	# A gift that works every night has a reading for each night gone, there where the town knows it was out.
	var def = C.role_def(now)
	if C.has_readings(now) and def.is_ongoing_info() and not C.ROLES[now].get("day", false):
		var seen: Dictionary = seen_out(w, n)
		for nd in range(def.min_gift_day, w.day):
			_evil().backfill_reading(w, n, now, nd, str(seen.get(nd, "")))
	def.on_taken_as_cover(w, n)

static func _think_once(w, n, text: String, cause: String) -> void:
	var key: String = "take_back_stands:%s" % cause
	if not n.dialogue_memory.has(key):
		n.dialogue_memory[key] = w.day
		w.dlog.think(n.id, "take_back", text, {"cause": cause})
