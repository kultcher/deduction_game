## Meeting plan M2c (docs/meeting_flow_plan.md section 3, Step 4): supporters.
##
## After the defence and the podium press, the bystanders are offered the floor one at a
## time, in seat order (clockwise from the nominee, like the vote). Each decides for
## themselves from what they know and what's been said; nobody picks a "minimal set".
## The town stops listening after Tuning.Meeting.MAX_SUPPORTERS_SHOWN speakers.
##
## Moves, strongest first for each bystander:
##   counter_claim  (against)  the nominee claims the bystander's own gift: they come out
##                             with it. Speaks before anyone else.
##   exonerate      (for)      an unshared reading that clears the nominee, or seeing them go
##                             in for the night on a night they're accused of walking. A
##                             reading costs cover, so it's weighed (`support_reveal`):
##                             belief they're good, what their role is still worth, what
##                             speaking costs, and the danger they're in. Short of that, a hint.
##   vouch          (for)      the nominee confided their gift before today, and the bystander
##                             trusts them (M1's peer gossip pays off here).
##   pile_on        (against)  the bystander suspects them and has a reason of their own.
##   back           (for/against) someone else's reason the town has already heard, which they believe
##                             ("I believe Edda's reading too"; Michael, Dec 23). Support, not evidence: no
##                             new card, and it weighs what a vibes voice does.
##   vibes          (for/against) plain liking or distrust, said aloud: social, not evidence.
##
## Danger (how likely they hang if the bystander stays quiet) is re-read before every
## offer, so once a trusted voice has cleared them the next one keeps their own cover.
## Evil bystanders weigh it as their good self would (the shadow) and break cover only
## through Mind.evil_override: to defend a teammate in danger, or to pile onto the
## scapegoat.
extends RefCounted

const Tuning = preload("res://sim/tuning.gd")
const C = preload("res://sim/content.gd")
const Gifts = preload("res://sim/gifts.gd")
const PlayerWords = preload("res://sim/player_words.gd")
const Evil = preload("res://sim/evil.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const WorkshopLedger = preload("res://workshop/shared_ledger.gd")

static var _mind_script


static func _mind():
	if _mind_script == null:
		_mind_script = load("res://sim/mind.gd")
	return _mind_script


## Run Step 4 for the pending nomination. Returns {"lines", "facts", "speakers"} where
## speakers is [{id, move, side}] in speaking order.
static func run(w, nominee_id: String, nominator_id: String) -> Dictionary:
	var out: Dictionary = {"lines": [], "facts": [], "speakers": []}
	if not w.by_id.has(nominee_id):
		return out
	var d = w.by_id[nominee_id]
	_mind().flush_beliefs(w)
	var ctx: Dictionary = {"for_ids": [], "accused": 0, "spoken": [], "nominator": nominator_id, "case_facts": w.meeting.get("pending", {}).get("case_facts", [])}
	var queue: Array = candidates(w, d, nominator_id)
	# Anyone holding the gift the nominee claims speaks first.
	var first: Array = queue.filter(func(s): return _counter_claim_ready(w, s, d))
	for s in first:
		if out.speakers.size() >= Tuning.Meeting.MAX_SUPPORTERS_SHOWN:
			break
		_speak(w, s, d, {"move": "counter_claim", "side": "against"}, ctx, out)
		queue.erase(s)
	for s in queue:
		if out.speakers.size() >= Tuning.Meeting.MAX_SUPPORTERS_SHOWN:
			break
		var choice: Dictionary = choose(w, s, d, ctx)
		w.dlog.add("support_offer", s.id, d.id, {"move": choice.get("move", ""), "side": choice.get("side", ""), "danger": snappedf(danger(w, s, d, ctx), 0.001)},
			"%s is offered the floor on %s: %s." % [s.name, d.name, choice.get("move", "") if choice.get("move", "") != "" else "stays quiet"])
		if choice.get("move", "") == "":
			continue
		_speak(w, s, d, choice, ctx, out)
	load("res://sim/safety_lie.gd").before_vote(w, d, out)   # a good liar the town isn't convinced by tells it the truth ("Good townsfolk may lie")
	return out


## Who may speak: living, unsilenced townsfolk other than the nominee and the nominator,
## in seat order from the nominee.
static func candidates(w, d, nominator_id: String) -> Array:
	var out: Array = []
	for id in w.vote_order(d.id):
		if id == "player" or id == d.id or id == nominator_id or not w.by_id.has(id):
			continue
		var s = w.by_id[id]
		if s.alive and not s.silenced:
			out.append(s)
	return out


## How likely `d` is to hang if `s` stays quiet: high unless someone else is firmly on the
## block; voices already raised for them take some of it away (as far as `s` trusts those
## voices), voices against add.
static func danger(w, s, d, ctx: Dictionary) -> float:
	var base: float = 1.0 - MindMeeting.block_safety(w, d)
	var defended: float = 0.0
	for id in ctx.get("for_ids", []):
		defended += float(s.npc_trust.get(id, 0.5))
	return clampf(base * (1.0 - Tuning.Meeting.SUPPORT_DANGER_DEFENCE_DAMPING * minf(defended, 1.0))
		+ Tuning.Meeting.SUPPORT_DANGER_PER_ACCUSER * int(ctx.get("accused", 0)), 0.0, 1.0)


## The bystander's move: a good mind decides as itself; an evil one as its good self would,
## unless breaking cover is worth it.
static func choose(w, s, d, ctx: Dictionary) -> Dictionary:
	var pick: Dictionary = _choose(w, s, d, ctx)
	# Evil doesn't speak against its own word at this meeting (Michael, Dec 22; playtest 32927: Jory was
	# "right there with you on Isolde", then spoke up for her). It keeps quiet.
	var said: String = Evil.said_side(w, s, d.id)
	if said != "" and str(pick.get("side", "")) not in ["", said]:
		w.dlog.think(s.id, "support", "Evil: has already spoken %s %s at this meeting, so it doesn't speak %s them now." % [said, d.name, pick["side"]],
			{"use": "said_" + said, "target": d.id})
		return {}
	# Piling on is restating an accusation: not twice at one meeting by the same speaker.
	if pick.get("move", "") == "pile_on" and MindMeeting.already_accused(w, s, d.id):
		return {}
	if not _fits_its_vote(w, s, d, str(pick.get("side", "")), str(ctx.get("nominator", ""))):
		return {}
	return pick


## Whether speaking `side` ("for" or "against") of nominee `d` fits how `s` means to vote as things stand (Michael, Dec 27; playtest 54667: Finnegan
## spoke up for Odette, then voted to hang them). The line gives way, not the vote: it keeps quiet. What it hears after that can still change its mind.
## Evil's own vote counts, not its good self's: having spoken for someone it votes no on them anyway (MindVote), so only a word against is asked about.
static func _fits_its_vote(w, s, d, side: String, nominator: String) -> bool:
	if side == "" or (s.is_evil() and side == "for"):
		return true
	var Vote = load("res://sim/mind_vote.gd")
	var yes: bool = bool(Vote.dry_vote(w, s.shadow if s.is_evil() and s.shadow != null else s, d.id, nominator).get("yes", false))
	if s.is_evil():
		yes = Vote.evil_means_to_hang(w, s, d.id, yes)
	if yes == (side == "against"):
		return true
	w.dlog.think(s.id, "support", "Would have spoken %s %s, but means to vote %s: keeps quiet." % [side, d.name, "yes" if yes else "no"], {"use": "fits_its_vote", "target": d.id})
	return false


## A friend of the nominee whose vote sits close to the yes line (within the close margin
## the vote lines use), judged by a dry run of its vote before the player's is known.
static func _doubting_friend(w, s, d, ctx: Dictionary) -> bool:
	if not (d.id in s.friends) or s.is_evil():
		return false
	var margin: float = load("res://sim/mind_vote.gd").dry_margin(w, s, d.id, str(ctx.get("nominator", "")))
	return absf(margin) < Tuning.Meeting.VOTE_RESISTANCE_CLOSE_MARGIN

static func _choose(w, s, d, ctx: Dictionary) -> Dictionary:
	if not s.is_evil():
		return _choose_good(w, s, d, ctx)
	Evil.recheck_lies(w, s)
	var sh = _mind().shadow_eval(w, s, func(sh): return _choose_good(w, sh, d, ctx))
	var shadow_choice: Dictionary = sh if sh is Dictionary else {}
	var dang: float = danger(w, s, d, ctx)
	if Evil.is_teammate(w, s, d.id):
		var stakes: float = Tuning.Meeting.SUPPORT_EVIL_DEFEND_STAKES * Evil.teammate_value(w, d.id) * dang
		if shadow_choice.get("side", "") == "against" and C.is_demon(d.role) and not C.is_demon(s.role):
			# A Minion never speaks against its own Demon, whatever its good self would say (Michael,
			# Dec 15 and Dec 17; #1045): it keeps quiet. A Demon speaking against its Minion stays as it was.
			w.dlog.think(s.id, "support", "My good self would speak against %s, my Demon. I keep quiet." % d.name,
				{"use": "spare_own_demon", "target": d.id})
			return {}
		if shadow_choice.get("side", "") == "against":
			# Their good self would speak against a teammate: keep quiet instead, if it's worth it.
			if _mind().evil_override(w, s, "support", stakes, 0.5, "stay quiet rather than speak against teammate %s" % d.id):
				return {}
			return shadow_choice
		if shadow_choice.get("side", "") != "for" and _mind().evil_override(w, s, "support", stakes, 1.0, "speak up for teammate %s" % d.id):
			return {"move": "vibes", "side": "for"}
		return shadow_choice
	if Evil.EvilFrames.is_frame(w, d.id) and shadow_choice.get("side", "") != "against":
		var push: float = Tuning.Meeting.SUPPORT_EVIL_PILE_STAKES * dang
		if _mind().evil_override(w, s, "support", push, 1.0, "pile onto scapegoat %s" % d.id):
			return {"move": "pile_on", "side": "against"}
	# Its good self may clear someone a teammate has just nominated, and that's meant (Michael, Dec 30; playtest 80217: Merritt cleared Greta after
	# Bartholomew, the Demon, nominated them on Merritt's reading). Two evil players disagreeing in public is good cover, and always staying quiet could
	# become a giveaway.
	# An evil bystander never reveals a "clearing" reading it doesn't hold: its good self's
	# exonerate is played from the bluff's own (fabricated) readings, as any reveal is.
	return shadow_choice


## What `d` told `s` of its gift in private, in its own words, or {}. Nothing to vouch for if the town has known since before today: "they told me before
## today" says no more than everyone heard (playtest 54238: Lian vouched for Jory's Clerk, which Jory had claimed before the town the day before).
static func confided_early(w, s, d) -> Dictionary:
	var kc: Dictionary = s.known_claims.get(d.id, {})
	if str(kc.get("via", "")) != d.id or w.public_claims.any(func(pc): return str(pc.who) == d.id and str(pc.role) == str(kc.get("role", "")) and int(pc.day) < w.day):
		return {}
	return kc

static func _choose_good(w, s, d, ctx: Dictionary) -> Dictionary:
	var dang: float = danger(w, s, d, ctx)
	var sus: float = MindMeeting.susp(s, d.id)
	var trust: float = float(s.npc_trust.get(d.id, 0.5))
	# 1. Exonerate: a reading that clears them, or a window alibi on a night they're accused of.
	var clearing: Array = clearing_readings(s, d, w)
	if not clearing.is_empty():
		var parts: Dictionary = exonerate_parts(w, s, d, true, dang)
		var why: String = "Reveal what clears %s (danger %.2f)?" % [d.id, dang]
		if _mind().decide(w, s, "support_reveal", parts, why):
			return {"move": "exonerate", "side": "for", "how": "reveal", "entries": clearing}
		if benefit_clears_hint(parts):
			return {"move": "exonerate", "side": "for", "how": "hint", "entries": clearing}
	var alibis: Array = window_alibis(w, s, d, ctx)
	if not alibis.is_empty():
		var a_parts: Dictionary = exonerate_parts(w, s, d, false, dang)
		if _mind().decide(w, s, "support_alibi", a_parts, "Say I saw %s stay in that night?" % d.id):
			return {"move": "exonerate", "side": "for", "how": "alibi", "beliefs": alibis}
	# 2. Vouch: they confided their gift before today, and I trust them.
	var kc: Dictionary = confided_early(w, s, d)
	if not kc.is_empty() and not load("res://sim/safety_lie.gd").keeps_secret(d, s) and int(kc.get("first_claimed_day", 99)) <= w.day - 1 and trust >= Tuning.Meeting.VOUCH_MIN_TRUST and sus < Tuning.Meeting.VOUCH_MAX_SUSP:
		var v_parts: Dictionary = {"base": Tuning.Meeting.VOUCH_BASE,
			"believes_good": ((1.0 - sus) - Tuning.Meeting.SUPPORT_GOOD_PIVOT) * Tuning.Meeting.SUPPORT_GOOD_SLOPE * dang,
			"trust": (trust - 0.5) * Tuning.Meeting.SUPPORT_TRUST_SLOPE * dang}
		if _mind().decide(w, s, "support_vouch", v_parts, "Vouch for %s's early claim?" % d.id):
			return {"move": "vouch", "side": "for", "claim": kc}
	# 2b. Back a reason to believe them good that the town has already heard: someone else's, from someone I
	# trust (Michael, Dec 23). Weighed as a vouch, with trust in the one who gave it.
	var kept: Dictionary = heard_reason_for(w, s, d, ctx) if sus < Tuning.Meeting.VOUCH_MAX_SUSP else {}
	if not kept.is_empty():
		var bf_parts: Dictionary = {"base": Tuning.Meeting.VOUCH_BASE,
			"believes_good": ((1.0 - sus) - Tuning.Meeting.SUPPORT_GOOD_PIVOT) * Tuning.Meeting.SUPPORT_GOOD_SLOPE * dang,
			"trust": (float(s.npc_trust.get(kept.src, 0.5)) - 0.5) * Tuning.Meeting.SUPPORT_TRUST_SLOPE * dang}
		if _mind().decide(w, s, "support_back", bf_parts, "Back %s's word for %s?" % [kept.src, d.id], d.id, "for"):
			return {"move": "back", "side": "for", "reason": kept}
	# Under the spell, an Unrequited never speaks against its beloved (Michael, Dec 4; Steward
	# #695 A1): no reason of its own against them, no "I don't trust them". Speaking for them stays.
	# Nor does a Martyr against someone it would die for (Michael, Dec 10).
	var holds_tongue: bool = load("res://sim/burdens.gd").shields_beloved(s, d.id) or load("res://sim/martyr_declare.gd").spares(w, s, d.id)
	# 3. Pile on: I suspect them, with a reason of my own the town hasn't heard today.
	if not holds_tongue and sus >= Tuning.Meeting.SUPPORT_PILE_ON_MIN_SUSP and _has_own_reason(w, s, d, ctx):
		var p_parts: Dictionary = {"base": Tuning.Meeting.SUPPORT_PILE_ON_BASE,
			"suspicion": (sus - Tuning.Meeting.SUPPORT_PILE_ON_MIN_SUSP) * Tuning.Meeting.SUPPORT_PILE_ON_SLOPE,
			"confidence": (MindMeeting.trait_of(s, "confidence") - 0.5) * Tuning.Meeting.ACCUSE_CONFIDENCE_SLOPE,
			"heard_against": -0.3 * int(ctx.get("accused", 0))}
		if _mind().decide(w, s, "support_pile_on", p_parts, "Add my own reason against %s?" % d.id):
			return {"move": "pile_on", "side": "against"}
	# 3b. Back a reason against them the town has already heard, with none of my own to give (Michael, Dec 23).
	# The bar and the weighing are the pile-on's.
	elif not holds_tongue and sus >= Tuning.Meeting.SUPPORT_PILE_ON_MIN_SUSP and not MindMeeting.already_accused(w, s, d.id):
		var heard: Dictionary = heard_reason_against(w, s, d, ctx)
		if not heard.is_empty():
			var ba_parts: Dictionary = {"base": Tuning.Meeting.SUPPORT_PILE_ON_BASE,
				"suspicion": (sus - Tuning.Meeting.SUPPORT_PILE_ON_MIN_SUSP) * Tuning.Meeting.SUPPORT_PILE_ON_SLOPE,
				"confidence": (MindMeeting.trait_of(s, "confidence") - 0.5) * Tuning.Meeting.ACCUSE_CONFIDENCE_SLOPE,
				"heard_against": -0.3 * int(ctx.get("accused", 0))}
			if _mind().decide(w, s, "support_back", ba_parts, "Back what the town has heard against %s?" % d.id, d.id, "against"):
				return {"move": "back", "side": "against", "reason": heard}
	# 4. Vibes: plain liking or distrust.
	var indisc: float = MindMeeting.indiscretion(s)   # Discretion turned over (Michael, Dec 18)
	# Nor, having accused them at this meeting, do they say now that they can't believe it of them (playtest 97629: Merritt, of Lian).
	if trust >= Tuning.Meeting.VIBES_TRUST_MIN and sus < Tuning.Meeting.VOUCH_MAX_SUSP and not MindMeeting.already_accused(w, s, d.id):
		var f_parts: Dictionary = {"base": Tuning.Meeting.VIBES_BASE, "trust": (trust - Tuning.Meeting.VIBES_TRUST_MIN) * 4.0 * dang, "indiscretion": (indisc - 0.5)}
		if _mind().decide(w, s, "support_vibes", f_parts, "Speak up for %s?" % d.id, d.id, "for"):
			return {"move": "vibes", "side": "for"}
	# Having accused them at this meeting already, "I don't trust them" adds nothing (Michael, Dec 10).
	elif sus >= Tuning.Meeting.VIBES_SUSP_MIN and not holds_tongue and not MindMeeting.already_accused(w, s, d.id):
		var g_parts: Dictionary = {"base": Tuning.Meeting.VIBES_BASE, "suspicion": (sus - Tuning.Meeting.VIBES_SUSP_MIN) * 3.0, "indiscretion": (indisc - 0.5),
			"heard_against": -0.3 * int(ctx.get("accused", 0))}
		if _mind().decide(w, s, "support_vibes", g_parts, "Say I don't trust %s?" % d.id, d.id, "against"):
			return {"move": "vibes", "side": "against"}
	return {}


## The four groups of the self-exposing defence (plan 4B), as decision parts. `reading`
## says whether speaking means revealing a gift's reading (costs cover) or only an
## alibi (costs nothing but saying it).
static func exonerate_parts(w, s, d, reading: bool, dang: float) -> Dictionary:
	var sus: float = MindMeeting.susp(s, d.id)
	var good: float = ((1.0 - sus) - Tuning.Meeting.SUPPORT_GOOD_PIVOT) * Tuning.Meeting.SUPPORT_GOOD_SLOPE
	if reading:
		good += Tuning.Meeting.SUPPORT_CLEARING_READING
	var parts: Dictionary = {"base": Tuning.Meeting.SUPPORT_BASE,
		"believes_good": good * dang,
		"trust": (float(s.npc_trust.get(d.id, 0.5)) - 0.5) * Tuning.Meeting.SUPPORT_TRUST_SLOPE * dang}
	var belief01: float = clampf(1.0 - sus, 0.0, 1.0)
	var pv: Dictionary = protect_value(w, s, d)
	for k in pv:
		parts["worth_" + k] = pv[k] * belief01 * dang
	if reading:
		var cost: Dictionary = MindMeeting.reveal_cost(w, s)
		for k in cost:
			parts["cost_" + k] = -cost[k] * Tuning.Meeting.SUPPORT_REVEAL_COST_SCALE
	return parts


## A hint instead of a reveal: the benefit side clears a fraction of the cost.
static func benefit_clears_hint(parts: Dictionary) -> bool:
	var benefit: float = 0.0
	var cost: float = 0.0
	for k in parts:
		if str(k).begins_with("cost_"):
			cost -= float(parts[k])
		elif k != "base":
			benefit += float(parts[k])
	return cost > 0.0 and benefit >= Tuning.Meeting.SUPPORT_HINT_FRACTION * cost


## What `s` believes the nominee's role is still worth, as decision parts.
static func protect_value(w, s, d) -> Dictionary:
	var role: String = ""
	if d.claim_public:
		role = d.claimed_role
	else:
		role = str(s.known_claims.get(d.id, {}).get("role", ""))
	var parts: Dictionary = {}
	if role == "" or not C.has_role_def(role):
		parts["unknown_role"] = Tuning.Meeting.PROTECT_VALUE_UNKNOWN
		return parts
	C.role_def(role).score_protect_value(w, d, parts)
	return parts


## Unshared readings of `s` that speak for `d`.
static func clearing_readings(s, d, w = null) -> Array:
	if w != null and load("res://sim/scripted_case.gd").holds_readings(w, s):
		return []
	var out: Array = []
	for e in s.info_log:
		if e.get("shared", false) or e.get("disowned", false) or e.get("quiet", false) or load("res://sim/safety_lie.gd").is_made_up(e):
			continue
		if d.id in Gifts.clears(e):
			out.append(e)
	return out


## Nights `s` saw `d` go in and stay in, among nights the case puts `d` out.
static func window_alibis(w, s, d, ctx: Dictionary) -> Array:
	var nights: Dictionary = {}
	for f in ctx.get("case_facts", []):
		if int(f.get("phase", -1)) == C.NIGHT and d.id in f.get("subject", []) and not f.get("home", false):
			nights[int(f.get("day", -1))] = true
	for c in w.public_log:
		if c.get("kind", "") == "sighting" and d.id in c.get("subjects", []):
			nights[int(c.get("day", -1))] = true
	var out: Array = []
	for b in s.beliefs:
		# Never one made up to frame them, which evil may not have got to say (Bailiff on #1465).
		if b.get("kind", "") == "stayed_in" and not b.get("frame", false) and b.get("who", "") == d.id and nights.has(int(b.get("day", -2))):
			if not s.told_to.has("town|alibi:%s:%d" % [d.id, int(b.day)]):
				out.append(b)
	return out


## The strongest of `s`'s own reasons to suspect `d` that rests on someone else's word the town has heard:
## {key (its line), kind, id, src (who gave it, "" for a contradiction), night}, or {}. Only a reason `s` itself
## weighs against `d`, so it's one it believes. Not one of its own readings or sightings, and nothing already
## backed at this nomination, nor the same kind of reason twice (Herald, Dec 23: they'd sound alike).
static func heard_reason_against(w, s, d, ctx: Dictionary) -> Dictionary:
	for x in _mind().case_against(w, s, d.id, 6):
		if str(x.get("kind", "")) != "public":
			continue
		var r: Dictionary = _backed_against(w, s, d, x)
		if not r.is_empty() and _unbacked(ctx, r):
			return r
	return {}


static func _backed_against(w, s, d, x: Dictionary) -> Dictionary:
	var eid: String = str(x.get("eid", ""))
	var p: PackedStringArray = eid.split(":")
	var channel: String = str(x.get("channel", ""))
	# Both claims to one gift are public, so everyone has heard why.
	if channel == "role_clash":
		return {} if eid == "own_role" else {"key": "back_contradiction_against", "kind": "contradiction", "id": "clash:" + d.id, "src": "", "night": -1}
	if channel == "challenge_lie":
		return {"key": "back_contradiction_against", "kind": "contradiction", "id": "lie:" + d.id, "src": "", "night": -1} if _shown_the_town(s, x) else {}
	if p.size() < 4 or p[1] in [s.id, d.id, "player"] or not w.by_id.has(p[1]):
		return {}
	if p[0] == "info":
		var e: Dictionary = x.get("entry", {})
		if d.id in Gifts.seen_out(e):
			return {"key": "back_sighting_against", "kind": "sighting", "id": eid, "src": p[1], "night": int(e.get("day", -1))}
		if d.id in Gifts.implicated(e):
			return {"key": "back_reading_against", "kind": "reading", "id": eid, "src": p[1], "night": -1}
	elif p[0] == "sighting" and w.by_id[p[1]].told_to.keys().any(func(k): return str(k).begins_with("town|sighting:%s:%s:%s:%d:" % [p[1], d.id, p[3], C.NIGHT])):
		return {"key": "back_sighting_against", "kind": "sighting", "id": eid, "src": p[1], "night": int(p[3])}
	return {}


## Whether the cards behind reason `x` were set out before the town, so "we've all heard why" is true.
static func _shown_the_town(s, x: Dictionary) -> bool:
	var ws: Dictionary = (s.shadow if s.is_evil() and s.shadow != null else s).workshop_state
	var gone: Dictionary = ws.get("withdrawn", {})
	var shown: Dictionary = ws.get("presentations", {})
	for k in shown:
		if gone.has(k) or gone.has(str(k)) or str(shown[k].get("venue", "private")) == "private":
			continue
		if x.get("cards", []).any(func(c): return c in shown[k].get("selected", [])):
			return true
	return false


## Someone else's word for `d` that the town has heard, from someone `s` trusts and doesn't suspect (a vouch's
## own bars): a reading that clears them, or having seen them go in for the night. The most trusted first.
static func heard_reason_for(w, s, d, ctx: Dictionary) -> Dictionary:
	var best: Dictionary = {}
	for p in w.npcs:
		var trust: float = float(s.npc_trust.get(p.id, 0.5))
		if p.id in [s.id, d.id] or trust < Tuning.Meeting.VOUCH_MIN_TRUST or MindMeeting.susp(s, p.id) >= Tuning.Meeting.VOUCH_MAX_SUSP:
			continue
		if not best.is_empty() and trust <= float(best.trust):
			continue
		for e in p.info_log:
			# One that clears them only of being the Demon, or only a Minion, doesn't speak for them (maintenance report, Dec 28, A7).
			if e.get("disowned", false) or not (d.id in Gifts.clears(e)) or Gifts.clears_only(e) != "" or not (e.get("shared", false) if p.alive else Evil._heard_publicly(w, p.id, e)):
				continue
			var r: Dictionary = {"key": "back_reading_for", "kind": "reading", "id": _mind().info_eid(p.id, e), "src": p.id, "night": -1, "trust": trust, "pair": _good_among_two(e)}
			if _unbacked(ctx, r):
				best = r
				break
		if best.get("src", "") == p.id:
			continue
		for k in p.told_to:
			var t: PackedStringArray = str(k).split(":")
			if t.size() == 3 and t[0] == "town|alibi" and t[1] == d.id:
				var h: Dictionary = {"key": "back_home_for", "kind": "sighting", "id": "home:%s:%s:%s" % [p.id, d.id, t[2]], "src": p.id, "night": int(t[2]), "trust": trust}
				if _unbacked(ctx, h):
					best = h
					break
	return best


## A reading that names two people and proves only one of them good: a Clerk's or a Rumormonger's, or a Medium's word of one.
static func _good_among_two(e: Dictionary) -> bool:
	var item: Dictionary = e.get("data", {}).get("item", {})
	if str(e.get("role", "")) == "medium" and item.get("type", "") == "reading":
		return _good_among_two(item["entry"])
	return str(e.get("role", "")) in ["clerk", "rumormonger"]


static func _unbacked(ctx: Dictionary, r: Dictionary) -> bool:
	return not ctx.get("backed", []).any(func(b): return b.id == r.id or b.kind == r.kind)


static func _counter_claim_ready(w, s, d) -> bool:
	if s.is_evil() or s.claim_public or not d.claim_public or d.claimed_role == "":
		return false
	# Under the spell, not even its own gift claimed by the beloved turns it on them (Codex on
	# #745): no "they're lying". The spell breaking is what turns it.
	# Nor does a Martyr turn on someone it would die for (Codex on #913).
	if load("res://sim/burdens.gd").shields_beloved(s, d.id) or load("res://sim/martyr_declare.gd").spares(w, s, d.id):
		return false
	return s.role == d.claimed_role and C.has_role_def(s.role)


static func _has_own_reason(w, s, d, ctx: Dictionary) -> bool:
	var rs: Dictionary = MindMeeting.reason_status(w, s, d.id)
	return rs.get("kind", "none") in ["private", "relay", "player"]


## Say it, apply it, and re-read the room for the next offer.
static func _speak(w, s, d, choice: Dictionary, ctx: Dictionary, out: Dictionary) -> void:
	var lines: Array = []
	var bare_against: bool = false  # spoke against d with no reason (the log only)
	var facts: Array = []
	match choice.get("move", ""):
		"counter_claim":
			MindMeeting._public_disclosure(w, s, lines, facts)
			lines.append(_mind().say_voiced(s, "support_counter_claim", "%s is lying. That gift is mine." % d.name, {"target": d.name}))
			_stance_against(w, s, d)
			facts.append({"kind": "accusation", "subject": [d.id], "source": s.id, "text": "%s says %s's claim of the %s is false: it's their own gift." % [s.name, d.name, C.role_name(s.role)], "hint": false})
		"exonerate":
			match choice.get("how", ""):
				"reveal":
					var before: int = lines.size()
					MindMeeting._come_forward(w, s, "its gift clears %s" % d.name, lines, facts)
					if lines.size() == before:
						# Nothing new to disclose (already public): say again what clears them, so
						# the closing line has its reason in the same breath.
						for e in choice.get("entries", []).slice(0, 1):
							var said: String = str(e.get("text", "")).trim_suffix(".")
							if said != "":
								lines.append(_mind().say_voiced(s, "support_exonerate_recall", "Remember what my gift told me: %s." % said, {"target": d.name, "reading": said}))
					lines.append(_mind().say_voiced(s, "support_exonerate", "That's why I won't see %s hang." % d.name, {"target": d.name}))
				"hint":
					lines.append(_mind().say_voiced(s, "support_hint", "I have reason to believe %s is innocent, though I'm not ready to say why." % d.name, {"target": d.name}))
					facts.append({"kind": "hint", "subject": [d.id], "source": s.id, "stance": "for", "day": w.day, "phase": w.phase,
						"text": "%s hints at a private reason to believe %s is innocent." % [s.name, d.name]})
				"alibi":
					var rebut_facts: Array = []
					for b in choice.get("beliefs", []):
						var nd: int = int(b.day)
						lines.append(_mind().say_voiced(s, "support_window_alibi", "From my window %s, I saw %s go in for the night, and they never came out." % [C.spoken_when(nd, w.day), d.name],
							{"when": C.spoken_when(nd, w.day), "target": d.name}))
						facts.append({"kind": "alibi", "subject": [d.id], "home": true, "witness": true, "day": nd, "phase": C.NIGHT, "source": s.id, "block": b.get("block", d.home_block),
							"text": "%s says they saw %s go home for the night on night %d and not come out (from their window)." % [s.name, d.name, nd]})
						s.told_to["town|alibi:%s:%d" % [d.id, nd]] = true
						_vouch_caught(w, s, d, nd, lines, rebut_facts)
					_town_hears(w, s, facts)
					# The answers' own facts, heard as theirs (_rebut_lie_about_other), not again as s's.
					facts.append_array(rebut_facts)
			_stance_for(w, s, d)
		"vouch":
			var kc: Dictionary = choice.get("claim", {})
			var role: String = str(kc.get("role", ""))
			if d.claim_public and d.claimed_role == role and role != "":
				lines.append(_mind().say_voiced(s, "support_vouch_named", "%s confided to me back on day %d that they were the %s, and their word has held steady since." % [d.name, int(kc.get("first_claimed_day", w.day - 1)), C.role_name(role)],
					{"target": d.name, "day": str(int(kc.get("first_claimed_day", w.day - 1))), "role": C.role_name(role)}))
			else:
				lines.append(_mind().say_voiced(s, "support_vouch", "%s trusted me with their calling early on, and nothing they've done contradicts it." % d.name, {"target": d.name}))
			facts.append({"kind": "opinion", "subject": [d.id], "source": s.id, "stance": "for", "vouch": true, "day": w.day, "phase": w.phase,
				"text": "%s vouches for %s: they confided their gift early, and it has held." % [s.name, d.name]})
			_stance_for(w, s, d)
		"pile_on":
			var acc: Dictionary = MindMeeting.accuse_named(w, s, d, lines, facts)
			if acc.has("line"):
				lines.append(acc.line)
			if acc.has("fact"):
				facts.append(acc.fact)
		"back":
			var r: Dictionary = choice.get("reason", {})
			var for_them: bool = choice.get("side", "") == "for"
			var src: String = w.by_id[r.src].name if w.by_id.has(str(r.src)) else ""
			var nt: String = C.public_nights(C.ordinal_night(int(r.night))) if int(r.night) >= 0 else ""
			var plain: Dictionary = {
				"back_reading_against": "I believe %s's reading. It counts against %s." % [src, d.name],
				"back_sighting_against": "I believe %s. %s was out on %s." % [src, d.name, nt],
				"back_contradiction_against": "%s's story doesn't add up. We've all heard why." % d.name,
				"back_reading_for": "I believe %s's reading. It speaks for %s." % [src, d.name],
				"back_pair_for": "I believe %s's reading. It may speak for %s." % [src, d.name],
				"back_home_for": "I believe %s. %s stayed in on %s." % [src, d.name, nt]}
			# One of the two is good, so it only may speak for them (Michael, Dec 26).
			var said: String = "back_pair_for" if r.key == "back_reading_for" and r.get("pair", false) else str(r.key)
			lines.append(_mind().say_voiced(s, said, str(plain[said]), {"target": d.name, "reader": src, "witness": src, "night": nt}))
			# An opinion, as a vibes voice gives: the reading or sighting itself is already on everyone's record.
			facts.append({"kind": "opinion", "subject": [d.id], "source": s.id, "stance": choice.side, "day": w.day, "phase": w.phase,
				"text": "%s %s %s, going by %s." % [s.name, "speaks up for" if for_them else "speaks against", d.name, ("%s's word" % src) if src != "" else "a story that doesn't add up"]})
			ctx["backed"] = ctx.get("backed", []) + [r]
			if s.is_evil():
				w.dlog.think(s.id, "lie", "Evil: says it believes what the town has heard %s %s, as its good self would." % ["for" if for_them else "against", d.name],
					{"lie": true, "use": "back_reason", "target": d.id, "why": "keeping to what its good self would say", "reason": r.id})
			if for_them:
				_stance_for(w, s, d)
			else:
				_stance_against(w, s, d)
		"vibes":
			# The Demonologist told them the same, privately: they give that as their reason, and the player's
			# word is on everyone's record (NPC questions stage 3; Michael, Dec 17).
			var cite_dir: String = "good" if choice.get("side", "") == "for" else "evil"
			if not PlayerWords.citable(w, s, d.id, cite_dir).is_empty():
				if cite_dir == "good":
					lines.append(_mind().say_voiced(s, "support_player_word_for", "The Demonologist told me, in private, that %s is good." % d.name, {"target": d.name}))
					facts.append({"kind": "opinion", "subject": [d.id], "source": s.id, "stance": "for", "day": w.day, "phase": w.phase, "text": "%s speaks up for %s, citing the Demonologist." % [s.name, d.name]})
					_stance_for(w, s, d)
				else:
					lines.append(_mind().say_voiced(s, "support_player_word_against", "The Demonologist told me, in private, that they suspect %s." % d.name, {"target": d.name}))
					facts.append({"kind": "opinion", "subject": [d.id], "source": s.id, "stance": "against", "day": w.day, "phase": w.phase, "text": "%s distrusts %s, citing the Demonologist." % [s.name, d.name]})
					_stance_against(w, s, d)
				PlayerWords.cited(w, s, d.id, cite_dir)
			elif choice.get("side", "") == "for":
				if _doubting_friend(w, s, d, ctx):
					# A friend close to voting yes defends them, but with doubt (Michael, Nov 22).
					lines.append(_mind().say_voiced(s, "support_doubt_for", "I've known %s for a long time. They wouldn't be capable of something like this... would they?" % d.name, {"target": d.name}))
					facts.append({"kind": "opinion", "subject": [d.id], "source": s.id, "stance": "for", "doubt": true, "day": w.day, "phase": w.phase, "text": "%s speaks up for %s, though with doubt." % [s.name, d.name]})
				else:
					lines.append(_mind().say_voiced(s, "support_vibes_for", "I've known %s long enough. I can't believe them evil." % d.name, {"target": d.name}))
					facts.append({"kind": "opinion", "subject": [d.id], "source": s.id, "stance": "for", "day": w.day, "phase": w.phase, "text": "%s speaks up for %s." % [s.name, d.name]})
				_stance_for(w, s, d)
			else:
				# A present unease, not lifelong distrust: the Demon took its host only recently (Michael, Dec 10).
				lines.append(_mind().say_voiced(s, "support_vibes_against", "Something about %s doesn't sit right with me." % d.name, {"target": d.name}))
				bare_against = true
				facts.append({"kind": "opinion", "subject": [d.id], "source": s.id, "stance": "against", "day": w.day, "phase": w.phase, "text": "%s distrusts %s." % [s.name, d.name]})
				_stance_against(w, s, d)
	var side: String = choice.get("side", "")
	if side == "for":
		ctx["for_ids"].append(s.id)
		w.note_spoken_for(d.id, s.id)
	elif side == "against":
		ctx["accused"] = int(ctx.get("accused", 0)) + 1
	ctx["spoken"].append(s.id)
	Evil.note_said(w, s, d.id, side)
	out.lines.append_array(lines)
	out.facts.append_array(facts)
	out.speakers.append({"id": s.id, "move": choice.get("move", ""), "side": side, "how": choice.get("how", "")})
	w.meeting["pending"]["case_facts"] = w.meeting.get("pending", {}).get("case_facts", []) + facts
	# `bare`: spoke against them with no reason at all, for the sweep's bare-accusation count
	# (Michael, Dec 20). Log only.
	w.dlog.add("supporter", s.id, d.id, {"move": choice.get("move", ""), "side": side, "how": choice.get("how", "") if choice.get("move", "") != "back" else str(choice.reason.key), "bare": bare_against, "evil": s.is_evil()},
		"%s speaks %s %s (%s)." % [s.name, "for" if side == "for" else "against", d.name, choice.get("move", "")])
	_mind().flush_beliefs(w)


static func _stance_for(w, s, d) -> void:
	w.defences[s.id] = {"target": d.id, "day": w.day}
	for l in w.living():
		MindMeeting.refresh_consensus(w, l, d.id)


static func _stance_against(w, s, d) -> void:
	var prev: String = w.stances.get(s.id, {}).get("target", "")
	w.stances[s.id] = {"target": d.id, "day": w.day, "hint": false}
	for l in w.living():
		MindMeeting.refresh_consensus(w, l, d.id)
		if prev != "" and prev != d.id:
			MindMeeting.refresh_consensus(w, l, prev)


## Every other living listener takes a witness's alibi as testimony (as the podium press
## does for the nominee's own account).
static func _town_hears(w, s, facts: Array) -> void:
	for f in facts:
		if f.get("kind", "") != "alibi":
			continue
		var card: Dictionary = f.duplicate(true)
		var receipt: Dictionary = WorkshopLedger.Evidence.normalize_card(card)
		var eid: String = "support:%s:%s" % [s.id, receipt.id]
		for l in w.living():
			if l == s:
				continue
			_mind().ledger_hear(w, l, eid, [], 0.5 + 0.5 * l.npc_trust.get(s.id, 0.5), [s.id, -1, "report"],
				{"kind": "tell", "support": "alibi", "text": f.get("text", ""), "workshop_card": receipt, "workshop_teller": s.id, "workshop_public": true})


## A window alibi for `d` on night `nd` told the town: anyone who saw `d` out that night has caught a
## lie about someone else (the vouch; Michael, Dec 12), loses trust in `s` as for a lie about
## itself, and answers on the spot where its own account lets it tell that sighting. Evil, as its
## good self would: never about a teammate, never against one (Social.vouch_lie_guilt).
static func _vouch_caught(w, s, d, nd: int, lines: Array, facts: Array) -> void:
	var Social = load("res://sim/social.gd")
	for o in w.living():
		if o == s or o == d:
			continue
		var cv: Dictionary = Social.caught_lying_about_other(w, o, s.id, d.id, nd, "", true, true)
		# Silence stops its answer, not its hearing: a silenced witness still trusts the supporter
		# less (Codex on #997).
		if cv.is_empty() or o.silenced or not MindMeeting._public_sighting_allowed(w, o, cv.get("seen", {})):
			continue
		MindMeeting._rebut_lie_about_other(w, o, {"liar": s.id, "other": d.id, "night": nd, "block": "", "seen_block": str(cv.seen_block), "guilt": float(cv.guilt), "vouch": true}, lines, facts)
