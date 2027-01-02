## "That isn't what you told me": someone told one gift in private, who hears the same person claim another before the town, says so at the meeting
## (sim/two_gifts.gd; docs/design/private_and_public_claims.md; Michael, Jan 1):
##   - a friend keeps quiet when it looks like hiding, and says so when it doesn't; someone who doesn't trust the claimant says so either way;
##   - evil told in private keeps quiet, and so does everyone with "Good townsfolk may lie" off; told only afterwards, there's nothing to say;
##   - whoever sides with them suspects the claimant a little more, and less than the one who was told does (WithdrawnClaims.as_heard);
##   - the others side with the one they trust more, and hold the private claim second-hand, dated when it was made; whoever was told it too keeps their own.
## A real good Seer who lies to stay safe; the draw to lie, whom it had confided in, and who trusts whom are placed.
##   godot --headless --path . --script res://tools/test_two_gifts.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Mind = preload("res://sim/mind.gd")
const Meeting = preload("res://sim/mind_meeting.gd")
const Podium = preload("res://sim/mind_podium.gd")
const Social = preload("res://sim/social.gd")
const TwoGifts = preload("res://sim/two_gifts.gd")
const Evil = preload("res://sim/evil.gd")
const Ledger = preload("res://workshop/shared_ledger.gd")
const Tuning = preload("res://sim/tuning.gd")

var checks := 0
var fails := 0
var _from: int = Seeds.SEEDS_FROM

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)

func _init() -> void:
	var f: Dictionary = _town()
	check(not f.is_empty(), "a good Seer nobody has heard of (setup only)")
	if not f.is_empty():
		_who_speaks()
		_what_others_hold()
		_same_meeting()
		_how_much()
	print("two gifts: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## A good Seer who told `friend` (and `also`) its gift that afternoon; before the town it then claims the Martyr unless `claims` is false.
func _town(claims: bool = true, teller_first: bool = true) -> Dictionary:
	var f: Dictionary = Seeds.search(1, func(g):
		var s = g.w.living_with_role("seer")
		if s == null or s.is_evil() or s.claim_public or not "martyr" in g.w.case_script.town or g.w.living_with_role("martyr") != null or g.w.public_claims.any(func(pc): return pc.role in ["martyr", "seer"]):
			return {}
		var ls: Array = g.w.living_good().filter(func(l): return l != s and not l.known_claims.has(s.id) and l.secret_mod != "unrequited")
		return {"s": s, "ls": ls} if ls.size() >= 4 else {}, 10, _from, 1 if _from != Seeds.SEEDS_FROM else Seeds.SEEDS_COUNT)
	if f.is_empty():
		return f
	var w = f.g.w
	w.good_lies = true
	_from = f.seed   # the same town each time
	f["w"] = w
	f["friend"] = f.ls[0]
	f["evil"] = w.evil_team()[0]
	if teller_first:
		_tell(w, f.s, f.friend)
		_tell(w, f.s, f.evil)
	w.phase = C.EVENING
	if claims:
		_claim(w, f.s)
	return f

func _tell(w, s, l) -> void:
	w.phase = C.AFTERNOON
	Social._deliver(w, s, l, {"kind": "role_claim", "from": s.id, "about": s.id, "role": "seer", "key": "role:seer", "text": "I'm the Seer", "confide": true}, false)
	w.phase = C.EVENING

func _claim(w, s) -> Array:
	w.decision_draw_override = func(_d, _p, _who, topic, _t, _e, _draw, _n): return 0.0 if topic == "safety_lie" else (0 if topic == "safety_lie_as" else 0.999)
	var out: Dictionary = Podium.press_role(w, s, true)
	w.decision_draw_override = Callable()
	return out.get("facts", [])

func _says(w, n) -> Array:
	var lines: Array = []
	var facts: Array = []
	TwoGifts.say(w, n, lines, facts)
	return [lines, facts]

func _who_speaks() -> void:
	var f: Dictionary = _town()
	var w = f.w
	check(f.s.claim_public and f.s.claimed_role == "martyr" and str(f.friend.known_claims.get(f.s.id, {}).get("role", "")) == "seer", "it told a friend the Seer, and claims the Martyr (setup only)")
	f.friend.npc_trust[f.s.id] = 0.8
	check(_says(w, f.friend)[0].is_empty(), "a friend keeps the Seer behind the Martyr to themselves")
	check(_says(w, f.evil)[0].is_empty() and _says(w, f.ls[1])[0].is_empty(), "evil told the same says nothing, nor does somebody who wasn't told")
	w.good_lies = false
	f.friend.npc_trust[f.s.id] = 0.3
	check(_says(w, f.friend)[0].is_empty(), "with good lies off, nobody does")
	w.good_lies = true
	var said: Array = _says(w, f.friend)
	check(said[0].size() == 1 and f.s.name in str(said[0][0].text) and "Seer" in str(said[0][0].text), "someone who doesn't trust them says so: \"%s\"" % (said[0][0].text if not said[0].is_empty() else ""))
	check(said[1].size() == 1 and said[1][0].source == f.s.id and said[1][0].via == f.friend.id and int(said[1][0].observed_at.day) == int(w.day), "and leaves a card of the private claim, dated when it was made")
	check(_says(w, f.friend)[0].is_empty(), "once only")
	# The other way round, a modest gift and then one the Demon wants, isn't hiding. Placed: an evil soul told them the Martyr, and claims the Seer.
	var h: Dictionary = _town(false, false)
	h.w.phase = C.AFTERNOON
	Social._deliver(h.w, h.evil, h.friend, {"kind": "role_claim", "from": h.evil.id, "about": h.evil.id, "role": "martyr", "key": "role:martyr", "text": "I'm the Martyr", "lie": true}, false)
	h.w.phase = C.EVENING
	Seeds.inject_claim(h.evil, "seer", true)
	h.w.public_claims.append({"day": h.w.day, "who": h.evil.id, "role": "seer"})
	h.friend.npc_trust[h.evil.id] = 0.8
	check(_says(h.w, h.friend)[0].size() == 1, "a friend does say so when it doesn't look like hiding")
	# Told only on the day after.
	var late: Dictionary = _town(true, false)
	late.w.day += 1
	_tell(late.w, late.s, late.friend)
	late.friend.npc_trust[late.s.id] = 0.1
	check(_says(late.w, late.friend)[0].is_empty(), "told only afterwards, there's nothing to call out")

func _what_others_hold() -> void:
	var f: Dictionary = _town()
	var w = f.w
	_tell_before(w, f.s, f.ls[3])
	f.friend.npc_trust[f.s.id] = 0.3
	for p in [[f.ls[1], 0.8, 0.4], [f.ls[2], 0.4, 0.8], [f.ls[3], 0.8, 0.4]]:
		p[0].npc_trust[f.friend.id] = p[1]
		p[0].npc_trust[f.s.id] = p[2]
	var eid: String = Mind.claim_eid(f.s.id, "seer")
	var own: Dictionary = f.ls[3].ledger[eid].duplicate(true)
	_says(w, f.friend)
	var sided = f.ls[1]
	check(sided.ledger.has(eid) and str(sided.ledger[eid].meta.how) == "passed_on" and sided.ledger[eid].meta.workshop_card == f.friend.ledger[eid].meta.workshop_card, "whoever trusts them more holds the private claim second-hand, by the first telling's card")
	check(str(sided.known_claims[f.s.id].role) == "seer" and str(sided.known_claims[f.s.id].via) == f.friend.id, "and goes by it")
	check(float(sided.ledger[eid].eff) < float(own.eff) if sided.ledger[eid].has("eff") and own.has("eff") else float(sided.ledger[eid].weight) < float(own.weight), "for less than being told it")
	var hit: Dictionary = Seeds.cards_effect(f.g, sided.id, [f.s.id], func(c): return str(c.get("source", "")) == f.s.id and str(c.kind) == "claim" and str(c.role) == "seer")
	print("  whoever sides with them: %.3f evil with the private claim, %.3f without" % [hit.with[f.s.id], hit.without[f.s.id]])
	check(hit.with[f.s.id] < 0.9, "one person's word doesn't make the claimant a certain liar")
	check(not _would_say_any(w, sided, f.s), "without saying so in turn: nobody told them")
	check(not f.ls[2].ledger.has(eid) and not f.ls[2].known_claims.has(f.s.id), "whoever trusts the claimant more doesn't")
	check(f.ls[3].ledger[eid] == own and str(f.ls[3].known_claims[f.s.id].via) == f.s.id, "someone told it too keeps their own")
	var trust: float = float(f.ls[2].npc_trust[f.friend.id])
	check(is_equal_approx(trust, 0.4), "and it costs the one who said so no trust")
	# An evil soul nobody had told now knows the real gift, as if it had been told.
	var m = w.evil_team().filter(func(e): return e != f.evil)[0]
	check(Evil.known_role(m, f.s) == "seer", "evil at the meeting hears what it's really hiding")

func _tell_before(w, s, l) -> void:
	# Placed: as told that same afternoon, before the claim.
	_tell(w, s, l)

func _would_say_any(w, n, s) -> bool:
	return TwoGifts.would_say(w, n, s)

## At the meeting itself: whoever was told speaks up right after the claim, though their turn had passed.
func _same_meeting() -> void:
	var f: Dictionary = _town(false)
	var w = f.w
	f.friend.npc_trust[f.s.id] = 0.3
	if w.meeting.is_empty():
		w.begin_meeting()
	var st: Dictionary = Meeting.testimony_start(w)
	st["speakers"] = [f.friend, f.s, f.ls[1]]
	st["i"] = 2
	st["spoke_ids"] = {f.friend.id: true, f.s.id: true}
	Meeting._queue_reactions(w, st, f.s, _claim(w, f.s))
	check(st["speakers"][2] == f.friend, "whoever was told moves up to speak next, though they've had their turn")
	var turn: Dictionary = Meeting.testimony_step(w, st)
	check(turn.who == f.friend.id and turn.facts.any(func(x): return x.get("passed_on", false)), "and says it then")

## How much more each suspects the claimant (Lantern, Jan 2): the one who was told by Michael's figures, whoever sides with them by as much of that as they
## heard it. `odds`: how much likelier of evil the two stories are, for each listener.
func _how_much() -> void:
	for hiding in [true, false]:
		var f: Dictionary = _town(hiding, hiding)
		var w = f.w
		var who = f.s if hiding else f.evil
		var was: String = "seer" if hiding else "martyr"
		if not hiding:
			# Placed: an evil soul told them the Martyr that afternoon, and claims the Seer.
			w.phase = C.AFTERNOON
			Social._deliver(w, who, f.friend, {"kind": "role_claim", "from": who.id, "about": who.id, "role": was, "key": "role:" + was, "text": "I'm the Martyr", "lie": true}, false)
			w.phase = C.EVENING
			Seeds.inject_claim(who, "seer", true)
			w.public_claims.append({"day": w.day, "who": who.id, "role": "seer"})
			for l in w.npcs:
				if l != who and l.alive:
					Mind.hear_claim(w, l, who.id, "seer", Tuning.Mind.PUBLIC_CLAIM_HEARING_WEIGHT, "public")
		f.friend.npc_trust[who.id] = 0.3
		for p in [[f.ls[1], 0.8, 0.4], [f.ls[2], 0.4, 0.8]]:
			p[0].npc_trust[f.friend.id] = p[1]
			p[0].npc_trust[who.id] = p[2]
		var said: Array = _says(w, f.friend)
		var full: float = Tuning.Workshop.WITHDRAWN_CLAIM_ODDS if hiding else Tuning.Workshop.GOOD_LIAR_ODDS
		var heard: float = Tuning.Meeting.RELAY_WEIGHT * Tuning.Mind.HEARD_READING_WEIGHT
		var label: String = "hiding" if hiding else "not hiding"
		var told: Dictionary = _effect(f.g, f.friend, who)
		var sided: Dictionary = _effect(f.g, f.ls[1], who)
		var other: Dictionary = _effect(f.g, f.ls[2], who)
		print("  %s: told %s; sides with them %s; trusts the claimant more %s" % [label, told, sided, other])
		check(is_equal_approx(told.odds, full), "%s: the one who was told, in full" % label)
		check(is_equal_approx(sided.odds, lerpf(1.0, full, heard)), "%s: whoever sides with them, as far as they heard it" % label)
		check(other.odds < 0.0, "%s: whoever trusts the claimant more, not at all" % label)
		check(sided.more > 0.0 and sided.more < told.more, "%s: so they suspect the claimant a little more (%.3f), and less than the one who was told (%.3f)" % [label, sided.more, told.more])
		# The same card shown by the player in a case: no stronger than hearing it said.
		var fact: Dictionary = Ledger.Evidence.normalize_card(said[1][0])
		var eid: String = Mind.claim_eid(who.id, was)
		check(fact.id == f.friend.ledger[eid].meta.workshop_card.id, "%s: the player's card is the same claim" % label)
		check(is_equal_approx(Ledger._told_of_gift(fact, ["case:1"], f.ls[2].ledger), heard), "%s: shown in a case, it's still whoever was told's word" % label)
		check(Ledger._told_of_gift(fact, ["claim:" + eid, "case:1"], f.friend.ledger) == 1.0, "%s: and the one who was told still has their own" % label)

## What the two stories are worth to `l` against `who`, and how much more they suspect them for it: with the public claim's weight, and with none.
func _effect(g, l, who) -> Dictionary:
	var out: Dictionary = Seeds.cards_effect(g, l.id, [who.id], func(_c): return false)
	var odds: float = -1.0
	for c in g._workshop_plans[l.id + ":good"].prepared.view.cards:
		if c.has("two_stories"):
			odds = float(c.two_stories)
	var plain: Dictionary = Seeds.cards_effect(g, l.id, [who.id], func(_c): return false, Callable(), func(view):
		for c in view.cards:
			if c.has("two_stories"):
				c["two_stories"] = 1.0)
	return {"odds": odds, "more": float(out.with[who.id]) - float(plain.with[who.id]), "now": float(out.with[who.id])}
