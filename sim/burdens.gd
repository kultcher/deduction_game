## Burdens, NPC side (burdens prototype, Michael Nov 20; docs/design/burdens.md, sections 2,
## 7 and 9). What a known burden's holder says and when, and evil's burden bluffs.
##
## Stage 1 is Marked, now known to its holder:
##   - its disclosure is tiered (MARKED_SHARE): announced at the first meeting, shared
##     privately with whoever it trusts (the share scales with trust, to the player as to a
##     friend), or held until it's nominated or a reading names it evil;
##   - the forced reveal is "I've been Marked since birth" (Michael, Dec 20: the burden word in the line), in answer to a reading that
##     calls it evil, at the meeting or in private;
##   - burdens are unique, so a second claim is a lie and the real holder counter-claims.
## Evil bluffs a burden reactively (an evil reading of it calls for Marked), only from burdens
## on the script, never one already claimed, always on top of its gift bluff, and bolder as
## the days pass with no burden claimed (damped by its caution, so day 1 is very rare).
extends RefCounted

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Gifts = preload("res://sim/gifts.gd")
const ValueTally = preload("res://sim/value_tally.gd")  # the sweep's source tracker (log-only)
const EvilFrames = preload("res://sim/evil_frames.gd")

static func _mind():
	return load("res://sim/mind.gd")

static func _evil():
	return load("res://sim/evil.gd")

# ---------------------------------------------------------------- who carries what

## A good NPC carrying `kind`, and knowing it.
static func holds_known(n, kind: String) -> bool:
	return not n.is_evil() and n.secret_mod == kind and bool(n.burden_self_known)

static func on_script(w, kind: String) -> bool:
	return w.case_script != null and kind in w.case_script.secrets

## Who has claimed `kind`, in order (publicly or to anyone): burdens are unique.
static func claimants(w, kind: String) -> Array:
	return w.burden_claims.get(kind, [])

## Who has claimed `kind` before the town: what everyone, evil included, can know.
static func public_claimants(w, kind: String) -> Array:
	return w.burden_claims.get(kind + ":public", [])

## Claims of `kind` that `n` knows of: the public ones, and any told to it privately.
static func known_claimants(w, n, kind: String) -> Array:
	var out: Array = public_claimants(w, kind).duplicate()
	for owner in n.known_secrets:
		if owner in claimants(w, kind) and not owner in out:
			out.append(owner)
	return out

## Whether `n` is only now answering a claim to `kind` that `id` made at an earlier meeting, having kept quiet about it: not a direct reply, so it's worded
## differently (Michael, playtest 11604). Ask before recording n's own claim. Only the Marked answers need it (Herald, Jan 2).
static func late_answer(w, n, id: String, kind: String) -> bool:
	var said: int = int(w.burden_claim_days.get("%s:%s" % [kind, id], -1))
	return said >= 0 and said < int(w.day) and not n.dialogue_memory.get("burden_counterclaimed", false) \
		and int(w.burden_claim_days.get("%s:%s" % [kind, n.id], -1)) < said

static func any_public_claim(w) -> bool:
	for k in w.burden_claims:
		if str(k).ends_with(":public") and not w.burden_claims[k].is_empty():
			return true
	return false

## What `n` says it carries ("" if nothing): the real burden, once it has said so, or evil's bluff.
static func claimed_by(w, n) -> String:
	for k in w.burden_claims:
		if not str(k).ends_with(":public") and n.id in w.burden_claims[k]:
			return k
	return ""

## The days since the first day with no burden claimed: evil's "bolder with silence".
static func silent_days(w) -> int:
	return 0 if any_public_claim(w) else maxi(0, w.day - 1)

# ---------------------------------------------------------------- Marked's disclosure tier

## The holder's disposition, drawn once from its own seeded draw (so the world's stream
## doesn't move): "public", "private" or "held" (MARKED_SHARE, Michael Nov 20).
static func marked_style(w, n) -> String:
	if not n.dialogue_memory.has("burden_style"):
		var r := RandomNumberGenerator.new()
		r.seed = hash([w.seed_value, n.id, "burden_style"])
		var x: float = r.randf()
		var share: Dictionary = Tuning.Burden.MARKED_SHARE
		n.dialogue_memory["burden_style"] = "public" if x < share.public else ("private" if x < share.public + share.private else "held")
	return str(n.dialogue_memory["burden_style"])

# ---------------------------------------------------------------- the words

## The burden in the town's words, as a gossip line or a card: "carries the mark: a gift may
## read them as evil". "" for a hidden burden or none.
static func phrase(o) -> String:
	if not o.secret.is_empty():
		return str(o.secret.get("text", ""))
	# The gossip phrases are Michael's (Nov 21, docs/design/burdens_wording.md).
	if o.secret_mod == "marked":
		return "is Marked, and a gift may read them evil"
	if o.secret_mod == "unrequited":
		return "pines for someone, and goes to their door at night"
	if o.secret_mod == "ill_omened":
		return "is Ill-Omened, and hanging them would cost the town dear"
	return ""

## Claim `kind` (Marked, for now), publicly or to one listener. Records the claim, and for a
## real holder speaking publicly, that its burden is out. Returns {line, fact}.
static func claim(w, n, kind: String, public: bool, why: String, audience: String = "town", extra: Dictionary = {}) -> Dictionary:
	for k in [kind, kind + ":public"]:
		if not w.burden_claims.has(k):
			w.burden_claims[k] = []
	var rival: Array = known_claimants(w, n, kind).filter(func(id): return id != n.id)
	var late: bool = not rival.is_empty() and late_answer(w, n, str(rival[0]), kind)
	if not n.id in w.burden_claims[kind]:
		w.burden_claims[kind].append(n.id)
	if public and not n.id in w.burden_claims[kind + ":public"]:
		w.burden_claims[kind + ":public"].append(n.id)
		w.burden_claim_days["%s:%s" % [kind, n.id]] = w.day
	if public and not n.is_evil():
		n.secret_known = true
		n.secret_public = true
	var line: Dictionary
	var text: String
	if kind == "ill_omened":
		var omen: Dictionary = _omen_words(w, n, rival, bool(extra.get("at_nomination", false)))
		line = omen["line"]
		text = omen["text"]
	elif kind == "unrequited" and w.by_id.has(str(extra.get("beloved", ""))):
		var bl = w.by_id[str(extra["beloved"])]
		# The grave only if the beloved was dead by the night it answers for (Codex on #548).
		var grave: bool = not _alive_on_night(bl, int(extra["day"])) if extra.has("day") else not bl.alive
		var me: String = ("was at the graveyard, at %s's grave. My love for them was Unrequited, and now they'll never know" % bl.name) if grave else ("went to %s's door. I hold an Unrequited love for them, and they've no idea" % bl.name)
		# Michael's Nov 21 lines (Herald): the door, or the grave once the beloved is dead.
		line = _mind().say_voiced(n, "burden_unrequited_grave" if grave else "burden_unrequited_reveal", "...I wasn't home. I %s. Please, keep it quiet." % me, {"secret": me, "beloved": bl.name})
		line["burden"] = "unrequited"  # shown beside the words as the burden's name (Herald, #1166; Michael, Dec 20)
		text = "%s admitted they have an Unrequited love for %s." % [n.name, bl.name]
	elif not rival.is_empty() and not n.is_evil():
		# The real holder answers a claim already made: one of them is lying.
		var r = w.by_id[rival[0]]
		if late:
			line = _mind().say_voiced(n, "burden_marked_counterclaim_later", "%s has said they're Marked. They aren't. I am: I've been Marked since birth." % r.name, {"rival": r.name, "claimant": r.name})
		else:
			line = _mind().say_voiced(n, "burden_marked_counterclaim", "%s isn't Marked. I am: I've been Marked since birth." % r.name, {"rival": r.name, "claimant": r.name})
		text = "%s says they, not %s, are Marked: a gift may read them as evil." % [n.name, r.name]
	else:
		line = _mind().say_voiced(n, "burden_marked_public" if public else "burden_marked_private", "I've been Marked since birth. A gift may read me as evil, but I am not.")
		text = "%s says they've been Marked since birth: a gift may read them as evil." % n.name
	var told: Dictionary = told_at(w)
	var fact: Dictionary = {"kind": "secret", "subject": [n.id], "owner": n.id, "source": n.id, "secret_kind": kind,
		"mod": kind, "burden": true, "public": public, "text": text, "observed_at": told}
	fact.merge(extra, true)
	if not public:
		fact["private"] = true
		# Corroboration (Michael, Nov 21): when this listener heard it, so a later relay keeps the date.
		var key: String = "%s|%s" % [n.id, audience]
		if not w.burden_told.has(key):
			w.burden_told[key] = told
	var claim_data: Dictionary = {"kind": kind, "public": public, "evil": n.is_evil(), "why": why, "rival": rival}
	claim_data.merge(extra, true)
	w.dlog.add("burden_claim", n.id, audience, claim_data,
		"%s claims to be %s%s (%s)%s." % [n.name, C.secret_name(kind), " before the town" if public else " to " + audience, why, " [LIE]" if n.is_evil() else ""])
	if n.is_evil():
		# Names the burden it claimed (playtest 90470: every kind read "the mark").
		w.dlog.think(n.id, "lie", "Claims to be %s, to explain %s." % [C.secret_name(kind), why], {"lie": true, "burden": kind})
	return {"line": line, "fact": fact}

## When a telling happens, as a card dates it: the engine's phase (0 morning .. 3 night), so a
## morning testimony and an afternoon reading stay in order.
static func told_at(w) -> Dictionary:
	return {"day": w.day, "phase": int(w.phase)}

## A confidant passes on a burden it was told (or heard second-hand): the claimant stays the
## source and the original telling keeps its date; the confidant is `via`, whose credibility
## decides whether it's believed (Lantern, Nov 21). No `relay_source`: to the judge that means
## a Medium's relayed reading.
static func relay_fact(w, confidant, owner, said: String) -> Dictionary:
	var first_ear: String = str(confidant.known_secrets.get(owner.id, confidant.id))
	var told: Dictionary = w.burden_told.get("%s|%s" % [owner.id, first_ear], w.burden_told.get("%s|%s" % [owner.id, confidant.id], told_at(w)))
	return {"kind": "secret", "subject": [owner.id], "owner": owner.id, "source": owner.id, "via": confidant.id,
		"secret_kind": owner.secret_mod, "mod": owner.secret_mod, "burden": true,
		"public": false, "private": true, "observed_at": told,
		"text": "%s told you %s's secret: %s %s." % [confidant.name, owner.name, owner.name, said]}

# ---------------------------------------------------------------- when it comes out

## A reading that calls `id` evil (or the Demon): what Marked explains.
static func calls_evil(rd: Dictionary, id: String) -> bool:
	return id in Gifts.implicated(rd)

## At the first meeting, a "public" holder announces it, unasked.
static func testimony_claim(w, n) -> Dictionary:
	if n.silenced or not holds_known(n, "marked") or claimed_by(w, n) != "" or w.day > 1:
		return {}
	if marked_style(w, n) != "public":
		return {}
	return claim(w, n, "marked", true, "being plain with the town from the start")

## A real holder whose burden someone else has claimed counter-claims at its next meeting
## turn, whatever its tier: a second claim means a liar (burdens are unique).
##
## The Unrequited too (Michael, Nov 28, after #611 let evil bluff it even when claimed): it comes
## out before the town with its own love, naming whom it loves, and pays the reveal's usual trust
## cost. Once only, as for the others.
static func counterclaim(w, n) -> Dictionary:
	var kind: String = str(n.secret_mod)
	if n.silenced or not kind in ["marked", "ill_omened", "unrequited"] or not holds_known(n, kind) or n.dialogue_memory.get("burden_counterclaimed", false):
		return {}
	var others: Array = known_claimants(w, n, kind).filter(func(id): return id != n.id)
	if others.is_empty():
		return {}
	if kind == "unrequited":
		return _unrequited_counterclaim(w, n, others)
	var res: Dictionary = claim(w, n, kind, true, "someone else claimed my burden")
	n.dialogue_memory["burden_counterclaimed"] = true
	return res

static func _unrequited_counterclaim(w, n, others: Array) -> Dictionary:
	var b = w.by_id.get(str(n.beloved))
	if b == null:
		return {}
	n.dialogue_memory["burden_counterclaimed"] = true
	var r = w.by_id[others[0]]
	var res: Dictionary = claim(w, n, "unrequited", true, "%s claimed my burden" % r.id, "town", {"beloved": b.id})
	res["line"] = _mind().say_voiced(n, "burden_unrequited_counterclaim",
		"%s is lying. The Unrequited love is mine: I've cared for %s a long while, and they've no idea." % [r.name, b.name],
		{"claimant": r.name, "beloved": b.name})
	res["line"]["burden"] = "unrequited"
	res["fact"]["text"] = "%s says they, not %s, have an Unrequited love: for %s." % [n.name, r.name, b.name]
	reveal_cost(w, n, w.living())
	w.dlog.think(n.id, "counterclaim", "%s claimed my burden: I come out with my love for %s before the town." % [r.name, b.name], {"burden": "unrequited", "rival": r.id, "beloved": b.id})
	return res

## The forced reveal: a reading that calls them evil, faced at the meeting or in private.
## A real holder always gives it (Michael: held until "named in an evil reading"); evil may
## bluff it (evil_marked_bluff). Returns {} if not.
static func answer_evil_reading(w, n, rd: Dictionary, public: bool, audience: String = "town", reader: String = "") -> Dictionary:
	if n.silenced or not calls_evil(rd, n.id):
		return {}
	if public and n.id in public_claimants(w, "marked"):
		# Already said before the town: the same words again, no new claim.
		return {"line": _since_birth(n, reader, public), "fact": {}}
	if holds_known(n, "marked"):
		if public and n.secret_known:
			# Already out before the town: the same words again, no new claim.
			return {"line": _since_birth(n, reader, public), "fact": {}}
		return _with_since_birth(n, claim(w, n, "marked", public, "a reading that named me evil", audience), reader, public)
	if n.is_evil() and (claimed_by(w, n) == "marked" or evil_marked_bluff(w, n, "a reading that named me evil")):
		return _with_since_birth(n, claim(w, n, "marked", public, "a reading that named it evil", audience), reader, public)
	return {}

## The forced reveal's words (Herald, Michael's Nov 21 lines): "been Marked since birth" (reworded Dec 20),
## naming the reader when the answer knows who read them. Dialogue only.
static func _since_birth(n, reader: String, public: bool) -> Dictionary:
	if reader != "":
		return _mind().say_voiced(n, "burden_marked_since_birth", "I've been Marked since birth. A gift may read me as evil, but I am not.", {"reader": reader})
	return _mind().say_voiced(n, "burden_marked_public" if public else "burden_marked_private", "I've been Marked since birth. A gift may read me as evil, but I am not.")

## A plain claim made in answer to a reading takes the forced reveal's words; a counter-claim
## keeps its own.
static func _with_since_birth(n, res: Dictionary, reader: String, public: bool) -> Dictionary:
	if not res.is_empty() and str(res.get("line", {}).get("statement", "")) == "I've been Marked since birth. A gift may read me as evil, but I am not.":
		res["line"] = _since_birth(n, reader, public)
	return res

## Private sharing (the "private" tier): with a listener it trusts, the share rising with
## that trust. Weight for the peer-talk draw; 0 for anyone not sharing.
static func private_share_weight(w, s, trust: float) -> float:
	if not holds_known(s, "marked") or marked_style(w, s) == "held":
		return 0.0
	return Tuning.Burden.MARKED_PRIVATE_SHARE_SCALE * maxf(0.0, trust - Tuning.Burden.MARKED_PRIVATE_SHARE_FLOOR)

## To the player, in the same breath as telling its gift privately: a draw against trust.
static func tell_player(w, n) -> Dictionary:
	if not holds_known(n, "marked") or marked_style(w, n) == "held" or n.dialogue_memory.get("burden_told_player", false):
		return {}
	var r := RandomNumberGenerator.new()
	r.seed = hash([w.seed_value, w.day, n.id, "burden_tell_player"])
	if r.randf() >= clampf((n.trust - Tuning.Burden.MARKED_PRIVATE_SHARE_FLOOR) * Tuning.Burden.MARKED_PRIVATE_SHARE_SCALE, 0.0, 1.0):
		return {}
	n.dialogue_memory["burden_told_player"] = true
	return claim(w, n, "marked", false, "trusting the Demonologist", "player")

# ---------------------------------------------------------------- evil's bluff

## Does evil bluff Marked now, to explain `why`? Only if Marked is on the script, nobody has
## claimed it, and it holds a gift bluff (a burden sits on top of a gift, Michael Q17). Its
## own seeded draw: REACTIVE, halved if a Rumormonger is publicly claimed (it could name the
## real holder), raised by the days of silence, damped by its caution.
static func evil_marked_bluff(w, n, why: String) -> bool:
	return evil_burden_bluff(w, n, "marked", why)

## Whether nobody left could hold `kind`, by proof evil `n` knows of (Michael, Dec 29; playtest 97629: "since the player's Ward confirms people as
## good, Constance trying to claim Unrequited only made her look guiltier, so evil shouldn't do that"). Someone it has heard claim a Burden is proven
## good, by a stopped attack, a Martyr's save or the Demon killing them, so what they said is true: that Burden is theirs, and once such people account
## for every Burden in play (the script says how many) there's none left to claim. A Burden claimed by someone unproven is only disputed: that's evil_burden_bluff's.
static func ruled_out_by_proof(w, n, kind: String) -> bool:
	if w.case_script == null:
		return false
	var held: Array = w.case_script.secrets.filter(func(k): return known_claimants(w, n, k).any(func(id): return id != n.id and w.by_id.has(id) \
		and (_evil().proven_innocent(w, id) or w.by_id[id].death_cause == "demon")))
	return kind in held or held.size() >= int(w.case_script.secrets_in_play)

## The same draw for any known burden evil might bluff (Ill-Omened at a nomination too).
## Unrequited may still be bluffed even when already claimed, damped by BLUFF_UNREQUITED_CONTESTED_DAMP.
static func evil_burden_bluff(w, n, kind: String, why: String) -> bool:
	if not n.is_evil() or not on_script(w, kind) or load("res://sim/gainsayer_callout.gd").ruled_out_by_team(w, n, kind):
		return false
	# The town has been told nobody holds it, and it minds (Michael, Dec 27; playtest 76676). A bluff it has already made it keeps up.
	# Nor one that proof has ruled out, whatever its Insight.
	if str(w.evil_plan.get("burden_bluffs", {}).get(n.id, "")) != kind and (ruled_out_by_proof(w, n, kind) or load("res://sim/denied_excuse.gd").avoids(w, n, kind)):
		return false
	var contested: bool = not known_claimants(w, n, kind).is_empty()
	if contested and kind != "unrequited":
		return false
	if kind == "ill_omened" and str(w.evil_plan.get("omen_holder", "")) != "":
		return _dead_holder_bluff(w, n)  # a real one is dealt: claim it only once they're dead
	if str(w.evil_plan.get("bluffs", {}).get(n.id, "")) == "" and not n.turned:
		return false
	if w.evil_plan.has("burden_bluffs") and w.evil_plan["burden_bluffs"].has(n.id):
		return str(w.evil_plan["burden_bluffs"][n.id]) == kind
	var p: float = Tuning.Burden.BLUFF_REACTIVE + Tuning.Burden.BLUFF_SILENCE_PER_DAY * silent_days(w)
	if contested:
		p *= Tuning.Burden.BLUFF_UNREQUITED_CONTESTED_DAMP
	if w.standing_claims().any(func(pc): return str(pc.get("role", "")) == "rumormonger") and not rumoured(w, n.id, kind):
		p *= Tuning.Burden.BLUFF_RUMORMONGER_DAMP
	p *= 1.0 - _evil().caution(w, n)
	if rumoured(w, n.id, kind, true):
		p = minf(1.0, p * Tuning.Burden.BLUFF_RUMOURED_BOOST)
	var r := RandomNumberGenerator.new()
	r.seed = hash([w.seed_value, w.day, n.id, "burden_bluff", why] if kind == "marked" else [w.seed_value, w.day, n.id, "burden_bluff", kind, why])
	var draw: float = r.randf()
	w.dlog.think(n.id, "burden_bluff", "Evil: bluff %s to %s? -> %s (p=%.2f)" % [C.secret_name(kind), ("explain " + why) if kind == "marked" else why, "yes" if draw < p else "no", p], {"result": draw < p, "p": p, "why": why, "kind": kind})
	if draw >= p:
		return false
	if not w.evil_plan.has("burden_bluffs"):
		w.evil_plan["burden_bluffs"] = {}
	w.evil_plan["burden_bluffs"][n.id] = kind
	return true

## Whether evil `n` could still claim `kind` and hope to be believed, by what's known tonight. It draws nothing and leaves no trace: whether it
## will is evil_burden_bluff's. Nobody bluffs a Delusion.
static func could_claim(w, n, kind: String) -> bool:
	var bluff: String = str(w.evil_plan.get("bluffs", {}).get(n.id, ""))
	if not n.is_evil() or not n.alive or not on_script(w, kind) or (bluff == "" and not n.turned) or not known_claimants(w, n, kind).is_empty() \
			or load("res://sim/gainsayer_callout.gd").ruled_out_by_team(w, n, kind) or ruled_out_by_proof(w, n, kind) or not load("res://sim/denied_excuse.gd").denials(w, n, kind).is_empty():
		return false
	match kind:
		"marked":
			return true
		"unrequited":   # out at night, with no walking gift to say why
			return load("res://sim/vigil_suspect.gd").walks(n) and not C.ROLES.get(bluff, {}).get("night_walk", false)
		"ill_omened":   # only once the real one is dead, and never after a nomination passed without it
			var holder = w.by_id.get(str(w.evil_plan.get("omen_holder", "")))
			return (holder == null or not holder.alive) and not w.omen_unclaimed.has(n.id)
	return false


## Whether a rumour told the town names `id` as one of two who may hold `kind`: a claim of it then has the rumour behind it, so there's no
## Rumormonger to fear (Michael, Dec 26: "If they do, the rumor backs their bluff", docs/design/storyteller.md).
## `by_evil`: only a rumour a teammate made up, which was told to give them that burden.
static func rumoured(w, id: String, kind: String, by_evil: bool = false) -> bool:
	return w.npcs.any(func(m): return m.id != id and (m.is_evil() or not by_evil) and m.info_log.any(func(e): return str(e.get("role", "")) == "rumormonger" and e.get("shared", false) and not Gifts.withdrawn(e) \
		and (e.get("fake", false) or not by_evil) and str(e.get("data", {}).get("secret", "")) == kind and id in e.get("data", {}).get("pair", [])))

## Proactive, at the meeting: evil claims Marked unprompted only after days of silence, at the
## same public tier a real holder would, damped by its caution ("bolder with silence follows
## the same rules as good", Michael Q16). Very rare on day 1.
static func evil_silence_claim(w, n) -> Dictionary:
	if n.silenced or not n.is_evil() or not on_script(w, "marked") or not known_claimants(w, n, "marked").is_empty() or load("res://sim/gainsayer_callout.gd").ruled_out_by_team(w, n, "marked") \
			or ruled_out_by_proof(w, n, "marked") or load("res://sim/denied_excuse.gd").avoids(w, n, "marked"):
		return {}
	if str(w.evil_plan.get("bluffs", {}).get(n.id, "")) == "":
		return {}
	var p: float = Tuning.Burden.MARKED_SHARE.public * (Tuning.Burden.SILENCE_START + Tuning.Burden.SILENCE_PER_DAY * silent_days(w)) * (1.0 - _evil().caution(w, n))
	var r := RandomNumberGenerator.new()
	r.seed = hash([w.seed_value, w.day, n.id, "burden_silence_claim"])
	var draw: float = r.randf()
	if w.decision_draw_override.is_valid():   # a test sets it, as any decision draw (Codex on #1769)
		draw = w.decision_draw_override.call(w.day, w.phase, n.id, "burden_silence_claim", "marked", "", draw, 0)
	if draw >= p:
		return {}
	if not w.evil_plan.has("burden_bluffs"):
		w.evil_plan["burden_bluffs"] = {}
	w.evil_plan["burden_bluffs"][n.id] = "marked"
	return claim(w, n, "marked", true, "the town's silence about burdens (p=%.3f)" % p)

# ---------------------------------------------------------------- Ill-Omened (stage 2)

## Its words (Michael's revised wording, Nov 21): never the effect, only a cost to the town.
static func _omen_words(w, n, rival: Array, at_nomination: bool) -> Dictionary:
	if not rival.is_empty() and not n.is_evil():
		var r = w.by_id[rival[0]]
		return {"line": _mind().say_voiced(n, "burden_ill_omened_counterclaim", "That isn't true of %s. The omen is mine. There's only one." % r.name, {"claimant": r.name}),
			"text": "%s says they, not %s, are Ill-Omened: hanging them would cost the town." % [n.name, r.name]}
	if at_nomination:
		return {"line": _mind().say_voiced(n, "burden_ill_omened_nomination", "I am Ill-Omened. Hang me, and it'll come with a cost to us all."),
			"text": "%s, nominated, says they are Ill-Omened: hanging them would cost the town." % n.name}
	return {"line": _mind().say_voiced(n, "burden_ill_omened_early", "Be careful where this goes. I'm Ill-Omened, and hanging me would cost the town."),
		"text": "%s says they are Ill-Omened: hanging them would cost the town." % n.name}

## Nominated: a real holder always cites the omen (Michael: "always cites it before an
## execution"), restating it if it said so earlier. Evil restates a bluff it already made, or
## may start one now with the same reactive draw as Marked, if the omen is on the script and
## unclaimed. Only this restatement arms the omen (a hard rule, Nov 20). {} if nothing is said.
static func omen_at_nomination(w, n) -> Dictionary:
	if n.silenced:
		return {}
	# A holder turned evil before it ever claimed is still the real one (Codex on #547): it claims
	# at its first nomination too, and its hanging still brings the omen (on_executed).
	var real: bool = holds_known(n, "ill_omened") or (bool(n.turned) and n.secret_mod == "ill_omened" and bool(n.burden_self_known))
	# A real holder always claims at its first nomination (Michael, Nov 21), so someone already
	# nominated once without claiming can't be the Ill-Omened, and evil won't bluff it now.
	var passed: bool = w.omen_unclaimed.has(n.id)
	if not real and not (n.is_evil() and (claimed_by(w, n) == "ill_omened" or (not passed and evil_burden_bluff(w, n, "ill_omened", "stay off the rope")))):
		if not passed:
			w.omen_unclaimed[n.id] = w.day
		return {}
	w.omen_restated[n.id] = w.day
	return claim(w, n, "ill_omened", true, "nominated for hanging", "town", {"at_nomination": true})

## Earlier, under pressure (Michael: "sometimes earlier, if pressure is high or the town is
## already turning on them"): the first time it's accused before the town, a real holder warns
## once. Evil doesn't: its bluff waits for the nomination, where it's needed.
static func omen_early_warning(w, n) -> Dictionary:
	if n.silenced or not holds_known(n, "ill_omened") or n.id in public_claimants(w, "ill_omened"):
		return {}
	return claim(w, n, "ill_omened", true, "the town turning on me", "town", {"at_nomination": false})

## The cost of hanging a publicly claimed Ill-Omened, as a vote term: about enough to cancel
## the player's yes for a median-trust listener (design §9 item 9). Derived from that bump, so
## no new constant. Evil's good self weighs it too, so evil votes as its good self would.
## Weighted by the voter's belief that the claim is true (1 - its suspicion of the claimant),
## and shared between rival claimants, since only one can hold it (Michael, Nov 21: option A).
## Without a voter, the full cost.
## A Minion's push to hang a real Ill-Omened (Michael, Nov 21): hanging one poisons every good
## gift for a night. Non-Scion Minions only; the Demon and the Scion play as their good selves.
## "Real" is any public claimant who isn't a teammate, since evil knows its own bluffs. Returns
## the claimant to push, or "".
## The evil team knows the Ill-Omened (Michael, Nov 22): it learns the holder at the
## deal. "" when it isn't dealt (evil then knows it isn't in play).
static func setup_evil_knows_omen(w) -> void:
	var holder: String = ""
	for n in w.npcs:
		if n.secret_mod == "ill_omened" and not n.is_evil():
			holder = n.id
	w.evil_plan["omen_holder"] = holder
	w.dlog.add("evil_knows_omen", "world", holder, {"holder": holder}, "Evil knows the Ill-Omened: %s." % (holder if holder != "" else "not in play"))

## The Demon killed the holder anyway (Michael, Nov 22), so nobody can counter-claim:
## evil claims it at its nomination, unless the dead holder had claimed it in public, or a
## Rumormonger reading has shown it in play (then only now and then). The usual rules hold: at
## the nomination, and never after a nomination passed without it (omen_at_nomination).
static func _dead_holder_bluff(w, n) -> bool:
	var h = w.by_id.get(str(w.evil_plan.get("omen_holder", "")))
	if h == null or h.alive or h.id in public_claimants(w, "ill_omened"):
		return false
	if not (claimed_by(w, n) in ["", "ill_omened"]):
		return false
	var why: String = "the Ill-Omened %s is dead and never claimed it, so nobody can counter-claim" % h.id
	if rumor_showed_omen(w):
		var r := RandomNumberGenerator.new()
		r.seed = hash([w.seed_value, w.day, n.id, "dead_holder_bluff"])
		var go: bool = r.randf() < Tuning.Evil.OMEN_DEAD_BLUFF_RUMOR_CHANCE
		w.dlog.think(n.id, "burden_bluff", "Evil: claim Ill-Omened (%s), though a Rumormonger reading showed it in play? -> %s" % [why, "yes" if go else "no"], {"result": go, "kind": "ill_omened", "dead_holder": h.id, "rumor": true})
		if not go:
			return false
	else:
		w.dlog.think(n.id, "burden_bluff", "Evil: claims Ill-Omened: %s." % why, {"result": true, "kind": "ill_omened", "dead_holder": h.id})
	if not w.evil_plan.has("burden_bluffs"):
		w.evil_plan["burden_bluffs"] = {}
	w.evil_plan["burden_bluffs"][n.id] = "ill_omened"
	return true

## A Rumormonger reading naming Ill-Omened, shared before the town.
static func rumor_showed_omen(w) -> bool:
	for e in w.public_log:
		if str(e.get("kind", "")) != "reading" or not w.by_id.has(e["by"]):
			continue
		for ie in w.by_id[e["by"]].info_log:
			if ie.get("role", "") == "rumormonger" and ie.get("shared", false) and not Gifts.withdrawn(ie) and str(ie.get("data", {}).get("secret", "")) == "ill_omened":
				return true
	return false

static func evil_known_omen(w) -> String:
	var h: String = str(w.evil_plan.get("omen_holder", ""))
	return h if h != "" and w.by_id.has(h) and w.by_id[h].alive and not w.by_id[h].is_evil() else ""

static func omen_push_target(w, n) -> String:
	if not n.is_evil() or n.id == w.demon_id or C.is_demon(n.role) or n.role == "scion":
		return ""
	# A soul proven innocent before the town can't be pushed to the rope, omen or no (Michael, PR 896 review, Dec 10).
	if w.evil_plan.has("omen_holder"):  # the known holder, claimed or not (Michael, Nov 22)
		var holder: String = evil_known_omen(w)
		return "" if _evil().proven_innocent(w, holder) else holder
	for id in public_claimants(w, "ill_omened"):
		if id != n.id and w.by_id.has(id) and w.by_id[id].alive and not _evil().is_teammate(w, n, id) and not _evil().proven_innocent(w, id):
			return id
	return ""

static func omen_push(w, n, nominee: String) -> bool:
	return nominee != "" and omen_push_target(w, n) == nominee

static func omen_vote_cost(w, nominee: String, v = null) -> float:
	var claim: Array = public_claimants(w, "ill_omened")
	if not nominee in claim:
		return 0.0
	var full: float = -(Tuning.Meeting.PLAYER_VOTE_YES_SLOPE * 0.5 + Tuning.Meeting.PLAYER_VOTE_YES_OFFSET)
	var belief: float = 1.0 if v == null else clampf(1.0 - float(v.suspicion.get(nominee, 0.5)), 0.0, 1.0)
	return full * belief / float(claim.size())

## A hanging: if it restated the omen at today's nomination, the town marks it, and if it was
## the real holder, every good person is poisoned from now until the next night but one
## begins (the night after the hanging and the following day; design §9 item 5). A bluffer's
## hanging poisons nobody, and nobody can tell (item 6).
static func on_executed(w, n) -> void:
	if int(w.omen_restated.get(n.id, -1)) != w.day:
		return
	# A holder turned evil still carries the omen (Michael, Nov 21): the script's text holds.
	var real: bool = n.secret_mod == "ill_omened" and (not n.is_evil() or bool(n.turned))
	# Public: the town saw a claimed Ill-Omened hanged. Whether the poison fell stays hidden.
	w.public_event("omen_hanged", [n.id], "world")
	w.dlog.add("omen_hanged", "world", n.id, {"day": w.day},
		"%s, who claimed to be Ill-Omened when nominated, is hanged.%s" % [n.name, "" if real else " [BLUFF: no effect]"])
	if not real:
		return
	w.omen_nights.append({"executed": n.id, "day": w.day, "night": w.day})
	for m in w.npcs:
		if m.alive and not m.is_evil():
			m.omen_poisoned_day = w.day
	w.dlog.add("omen_poison", "world", n.id, {"executed": n.id, "day": w.day, "from_night": w.day, "until": w.day + 1},
		"The omen falls: every good person's gift fails from this night until the next night begins.")

## The start of a night: the omen's poison lifts once the night after the hanging and the
## following day have passed.
static func lift_omen(w) -> void:
	for m in w.npcs:
		if int(m.omen_poisoned_day) >= 0 and w.day > int(m.omen_poisoned_day):
			m.omen_poisoned_day = -1

# ---------------------------------------------------------------- Unrequited (stage 2)

## At the deal: the holder's errand (the confession paths read `secret`), and trust in the
## beloved near the maximum, so it takes more to sway them against them (Michael, Nov 20).
static func setup_unrequited(w) -> void:
	for n in w.npcs:
		if n.secret_mod != "unrequited" or n.beloved == "" or n.is_evil():
			continue
		var b = w.by_id[n.beloved]
		n.secret = {"kind": "unrequited", "burden": true, "beloved": b.id, "dest": b.home_block,
			"text": "has an Unrequited love for %s" % b.name,
			"me": "went to %s's door. I hold an Unrequited love for them, and they've no idea" % b.name}
		n.npc_trust[b.id] = 1.0 - Tuning.Setup.INITIAL_TRUST_JITTER
		n.suspicion[b.id] = minf(float(n.suspicion.get(b.id, Tuning.Setup.INITIAL_SUSPICION_BASE)), Tuning.Setup.INITIAL_SUSPICION_BASE + Tuning.Setup.INITIAL_SUSPICION_FRIEND)

## Whom `n`'s first-night reading leaves out: an Unrequited's beloved, or "". A reading that marked them evil before the game had begun
## would settle what the love is meant to make hard (Michael, Dec 27; playtest 76676: Howell's Archivist reading named Greta). Left out
## whatever the reading would have said, so that a pair without them tells nobody anything.
static func spared_first_reading(w, n) -> String:
	return str(n.beloved) if int(w.day) == 0 and n.secret_mod == "unrequited" and not n.is_evil() else ""

## Tonight's visit, or "": the beloved's block (including a same-block visit, which still counts
## as being out), or Chapel Hill once they're dead (their grave), on UNREQUITED_VISIT_CHANCE
## (1.0, every night; Michael, Nov 28). Not on a night it's already out on other business.
static func unrequited_visit(w, n) -> String:
	if n.secret_mod != "unrequited" or n.is_evil() or n.beloved == "" or n.out_last_night or not w.by_id.has(n.beloved):
		return ""
	if n.dialogue_memory.get("unrequited_spell_broken", false):
		return ""
	var last: int = int(n.dialogue_memory.get("unrequited_last_visit", w.day - 1))
	var due: bool = w.day - last >= 2
	var r := RandomNumberGenerator.new()
	r.seed = hash([w.seed_value, w.day, n.id, "unrequited_visit"])
	if not due and r.randf() >= Tuning.Burden.UNREQUITED_VISIT_CHANCE:
		return ""
	n.dialogue_memory["unrequited_last_visit"] = w.day
	var b = w.by_id[n.beloved]
	if not b.alive:
		n.secret["dest"] = "hill"
		n.secret["me"] = "was at the graveyard, at %s's grave. My love for them was Unrequited, and now they'll never know" % b.name
		return "hill"
	# Walking to someone on the same block still counts as being out (as Night Watch on its own block).
	return b.home_block

## What any Unrequited confession or gossip adds to its fact: the beloved, the burden flag,
## the date and the card's words ("X admitted they have an Unrequited love for Y", §9 item 11; the
## burden's name capitalised, so the card carries its styling: Herald, Michael, Dec 20).
## Empty for any other secret.
static func errand_extras(w, o) -> Dictionary:
	if str(o.secret.get("kind", "")) != "unrequited":
		return {}
	var b = w.by_id.get(str(o.secret.get("beloved", "")))
	if b == null:
		return {}
	return {"secret_kind": "unrequited", "mod": "unrequited", "burden": true, "beloved": b.id,
		"observed_at": told_at(w), "text": "%s admitted they have an Unrequited love for %s." % [o.name, b.name]}

static func with_errand(w, o, fact: Dictionary) -> Dictionary:
	var nd: int = int(fact.get("day", -1)) if int(fact.get("phase", -1)) == C.NIGHT else -1
	fact.merge(errand_extras(w, o), true)
	# A confession that answers for a night keeps the night in its card's words, so the same love
	# confessed for two nights is two cards, not one card told twice (playtest 58715: Merrin's
	# Night 3 confession rejoined her Night 2 card; Michael, Dec 20, via Herald). Wording approved (Michael, Dec 28).
	if nd >= 0 and fact.get("burden", false):
		fact["text"] = str(fact["text"]).trim_suffix(".") + (" (out on night %d)." % nd)
	return fact

## Defending within reason (§9 item 13): a reading it would volunteer that implicates the
## beloved moderately to strongly (them among two at most) is held back, with a logged reason.
## Only what it volunteers: pressed, or nominated itself, it gives it up.
## Under the spell, a good Unrequited doesn't turn on its beloved before the town: the spell
## breaking (spell_breaks) is what turns it (docs/design/burdens.md: "no single event turns them
## against the beloved"). Seed 98933: Merrin accused Edda on a roll below the pivot.
static func shields_beloved(n, target_id: String) -> bool:
	return not n.is_evil() and n.secret_mod == "unrequited" and str(n.beloved) != "" and str(n.beloved) == target_id and not n.dialogue_memory.get("unrequited_spell_broken", false)

## Under the spell, a good Unrequited also holds back its sightings of the beloved and anything
## else it would pass on against them (Michael, Nov 29): `who` is whom the item is about. Not when
## it's itself the nominee, as with its readings. Logged once a day. Votes are untouched.
static func withholds_info_on_beloved(w, n, who: Array, what: String) -> bool:
	if n.is_evil() or n.secret_mod != "unrequited" or str(n.beloved) == "" or n.dialogue_memory.get("unrequited_spell_broken", false):
		return false
	if not str(n.beloved) in who:
		return false
	if str(w.meeting.get("pending", {}).get("nominee", "")) == n.id:
		return false
	var key: String = "unrequited_withheld_info:%d:%s" % [w.day, what]
	if not n.dialogue_memory.get(key, false):
		n.dialogue_memory[key] = true
		w.dlog.think(n.id, "withhold", "Keeps %s about %s, whom they love, to themselves." % [what, w.by_id[n.beloved].name if w.by_id.has(n.beloved) else n.beloved], {"burden": "unrequited", "beloved": n.beloved, "what": what})
	return true

## Whether a private gossip item (`Social._pick_item`) would tell against the beloved: a sighting
## of them, by night or day, or seen meeting someone; suspicion of them; the Demonologist's case
## against them; or someone else's reading that strongly implicates them (two people at most).
static func gossip_against_beloved(w, n, item: Dictionary) -> bool:
	var kind: String = str(item.get("kind", ""))
	var who: Array = []
	match kind:
		"sighting", "day_sighting", "opinion", "unease", "case":
			who = [str(item.get("about", ""))]
		"meeting":
			who = [str(item.get("about", "")), str(item.get("with", ""))]
		"player_word":
			if str(item.get("direction", "")) != "evil":
				return false
			who = [str(item.get("about", ""))]
		"reading":
			if item.get("relay", false) or str(item.get("from", "")) != n.id:
				var entry: Dictionary = item.get("entry", {}) if item.get("entry") is Dictionary else {}
				who = Gifts.implicated(entry) if not entry.is_empty() else [str(item.get("about", ""))]
				# Only a strong implication, as with its own readings: a group of more than two
				# (one evil among four) still circulates (Codex on #654; docs/design/burdens.md).
				if who.size() > 2:
					return false
		_:
			return false
	return withholds_info_on_beloved(w, n, who, "gossip" if kind != "sighting" and kind != "day_sighting" and kind != "meeting" else "a sighting")

## Someone else's reading `entry` that n would pass on (to the town or the Demonologist), held
## under the spell as a relayed reading is (Codex on #654).
static func relay_against_beloved(w, n, entry: Dictionary) -> bool:
	if n.secret_mod != "unrequited" or n.is_evil():
		return false
	return gossip_against_beloved(w, n, {"kind": "reading", "relay": true, "entry": entry, "from": ""})

static func withholds_for_beloved(w, n, entry: Dictionary) -> bool:
	if n.secret_mod != "unrequited" or n.is_evil() or n.beloved == "" or n.dialogue_memory.get("unrequited_spell_broken", false):
		return false
	var who: Array = Gifts.implicated(entry)
	if not n.beloved in who or who.size() > 2:
		return false
	if str(w.meeting.get("pending", {}).get("nominee", "")) == n.id:
		return false
	var key: String = "unrequited_withheld:%s" % str(entry.get("day", -1))
	if not n.dialogue_memory.get(key, false):
		n.dialogue_memory[key] = true
		w.dlog.think(n.id, "withhold", "Holds back a reading against %s, whom they love: not on so little." % w.by_id[n.beloved].name, {"burden": "unrequited", "beloved": n.beloved})
	return true

## Evil's Unrequited bluff (§9 item 12), pressed with an unexplained sighting of itself on `block`
## on night `nd`: a beloved who explains that night. The beloved must fit by the judge's own visit
## rule (workshop/cs/LiveActivity.cs ComputeUnrequitedProfiles): the walk from home to the
## beloved's block (including a same-block walk, which still counts as being out), or to Chapel
## Hill if they were dead by that night. Every block it could be seen on that night must lie on
## that walk: the sighting it's shown and where it really went (another witness may have seen
## that), so the claim never makes the contradiction a judge would see (Michael, Nov 23). Once
## claimed, the same beloved must fit every later sighting. The shared reactive draw decides. {} if it doesn't.
static func evil_unrequited_bluff(w, n, nd: int, block: String, public: bool = false, audience: String = "player") -> Dictionary:
	if not n.is_evil() or block == "" or not on_script(w, "unrequited"):
		return {}
	if not w.evil_plan.has("unrequited_beloved"):
		w.evil_plan["unrequited_beloved"] = {}
	var mine: String = str(w.evil_plan["unrequited_beloved"].get(n.id, ""))
	var pick: String = unrequited_bluff_beloved(w, n, nd, block, mine)
	if pick == "":
		return {}
	if mine == "" and not evil_burden_bluff(w, n, "unrequited", "explain being out on %s on night %d" % [C.block_name(block), nd]):
		return {}
	w.evil_plan["unrequited_beloved"][n.id] = pick
	return claim(w, n, "unrequited", public, "caught out on %s on night %d" % [C.block_name(block), nd], audience,
		{"beloved": pick, "block": block, "day": nd, "phase": C.NIGHT})

## Whom evil would name for a sighting on `block` on night `nd` ("" if no one fits): `mine`
## if it has already claimed a beloved, else one drawn among those who fit, a good one if it
## can (never a teammate it might drag down with it), and never one it has turned on. No side effects.
static func unrequited_bluff_beloved(w, n, nd: int, block: String, mine: String = "") -> String:
	var seen: Array = [block]
	var where: String = str(n.history.get(w.time_key(nd, C.NIGHT), ""))
	if where.begins_with("night:"):
		for b in [n.home_block, w.loc_block(where)]:
			if not (b in seen):
				seen.append(b)
	if mine != "":
		return mine if w.by_id.has(mine) and _visit_fits(w, n, w.by_id[mine], nd, seen) else ""
	var fits: Array = w.npcs.filter(func(m): return m != n and (m.alive or not _alive_on_night(m, nd)) and _visit_fits(w, n, m, nd, seen) and not _turned_on(w, n, m))
	if fits.is_empty():
		return ""
	var goods: Array = fits.filter(func(m): return not m.is_evil())
	var pool: Array = goods if not goods.is_empty() else fits
	pool.sort_custom(func(a, b): return a.id < b.id)
	var r := RandomNumberGenerator.new()
	r.seed = hash([w.seed_value, n.id, "unrequited_beloved", nd, block])
	return pool[r.randi_range(0, pool.size() - 1)].id

## Has evil `n` turned on `m` before the town (accused, nominated or voted to hang them), or
## does it mean to (evil's scapegoat)? Then claiming to love them can't be believed (playtest
## 90470: Lian named Kiran, whom it was accusing that day).
static func _turned_on(w, n, m) -> bool:
	if EvilFrames.is_frame(w, m.id):
		return true
	return w.public_log.any(func(e): return str(e.get("by", "")) == n.id and str(e.get("kind", "")) in ["accusation", "nomination", "vote_yes"] and m.id in e.get("subjects", []))

## Whether every block in `seen` lies on a visit to `b` on night `nd`, by the judge's rule.
## Walking to a beloved on the same block still counts as being out on that block.
static func _visit_fits(w, n, b, nd: int, seen: Array) -> bool:
	var dest: String = b.home_block if _alive_on_night(b, nd) else "hill"
	return seen.all(func(x): return x == n.home_block or x == dest)

## Alive through night `nd`, as the judge's timeline counts it (workshop/live_history.gd): a
## Demon's victim was alive for the night it died; a hanged soul was dead by that evening.
static func _alive_on_night(m, nd: int) -> bool:
	if m.alive or int(m.death_day) < 0:
		return m.alive
	return nd <= int(m.death_day) if str(m.death_cause) == "demon" else nd < int(m.death_day)

## The reveal's trust cost (Michael, Nov 21, option a): those who hear it lose trust in the
## Unrequited, by the secret-spread amount (SECRET_SPREAD_BASE + SECRET_SPREAD_PRIVACY x its
## Privacy). Once per listener. Evil listeners too: their good selves model the town.
static func reveal_cost(w, o, listeners: Array) -> void:
	if str(o.secret.get("kind", "")) != "unrequited":
		return
	var loss: float = Tuning.Trust.SECRET_SPREAD_BASE + Tuning.Trust.SECRET_SPREAD_PRIVACY * float(o.traits.get("privacy", 0.5))
	var heard: Dictionary = o.dialogue_memory.get("unrequited_reveal_heard", {})
	for l in listeners:
		if l == o or not l.alive or heard.has(l.id):
			continue
		heard[l.id] = true
		var before: float = float(l.npc_trust.get(o.id, 0.5))
		ValueTally.set_npc(l, o.id, clampf(before - loss, 0.0, 1.0), "hid an unrequited love")
		w.dlog.add("npc_trust", l.id, o.id, {"from": snappedf(before, 0.01), "to": snappedf(l.npc_trust[o.id], 0.01), "why": "unrequited_reveal"},
			"%s trusts %s less: they hid an unrequited love for %s." % [l.name, o.name, w.by_id[str(o.secret.get("beloved", ""))].name])
	o.dialogue_memory["unrequited_reveal_heard"] = heard

## A Burden told before the town: everyone there keeps it, honest or a bluff, so it's weighed as Michael settled (Nov 20; docs/design/burdens.md
## section 13). Said in the meeting's speaking round or as a nominee's warning, it was on the player's board and in nobody's memory (Michael, Dec 27;
## found from playtest 76676). Said again, it's the same claim, not a second one: only the first telling is kept, or an honest Ill-Omened, who must warn
## the town at every nomination, would be suspected more each time. Giving up a love (`spell_broken`) is news even to those who knew of it.
static func town_keeps(w, n, fact: Dictionary) -> void:
	var to: Array = w.living().filter(func(l): return l != n and (fact.get("spell_broken", false) or not holds_told(l, n, fact)))
	if not to.is_empty():
		load("res://sim/mind_podium.gd")._town_hears(w, n, [fact], to)

## Whether `l` (evil: its good self) already keeps `n`'s own word, given before the town, that says all this one does: the same Burden, the same
## love (a bluffer who changes whom it loves has said something new), and not only for some other night, since a card told for a night explains
## that night alone (Lantern's review, Dec 28; two nights are two cards, playtest 58715).
static func holds_told(l, n, fact: Dictionary) -> bool:
	var mind = l.shadow if l.is_evil() and l.shadow != null else l
	var said: Dictionary = load("res://workshop/live_evidence.gd").normalize_card(fact)
	for e in mind.ledger.values():
		var meta: Dictionary = e.get("meta", {})
		var card = meta.get("workshop_card", {})
		if not (meta.get("workshop_public", false) or str(meta.get("kind", "")) == "defence") or not card is Dictionary or str(card.get("kind", "")) != "secret" or str(card.get("source", "")) != n.id:
			continue
		if str(card.content.get("secret_kind", "")) != str(said.content.get("secret_kind", "")) or str(card.content.get("beloved", "")) != str(said.content.get("beloved", "")):
			continue
		if str(card.observed_at.phase) != "night" or (str(said.observed_at.phase) == "night" and int(card.observed_at.day) == int(said.observed_at.day)):
			return true
	return false

## The spell breaks (Michael, Nov 21): once its suspicion of the beloved reaches the level that
## drives a good NPC's accusations (ACCUSE_SUSPICION_PIVOT), the Unrequited says so before the
## town and gives the burden up. It stops shielding them and stops its visits. {} if not.
static func spell_breaks(w, n) -> Dictionary:
	if n.silenced or n.is_evil() or n.secret_mod != "unrequited" or n.beloved == "" or n.dialogue_memory.get("unrequited_spell_broken", false):
		return {}
	var b = w.by_id.get(n.beloved)
	if b == null or not b.alive or float(n.suspicion.get(b.id, 0.0)) < Tuning.Meeting.ACCUSE_SUSPICION_PIVOT:
		return {}
	n.dialogue_memory["unrequited_spell_broken"] = true
	n.dialogue_memory["unrequited_spell_broken_day"] = w.day
	n.secret_known = true
	n.secret_public = true
	w.dlog.think(n.id, "spell_breaks", "Can't keep believing %s is good: suspicion %.2f. Gives up the burden." % [b.name, float(n.suspicion[b.id])], {"burden": "unrequited", "beloved": b.id, "day": w.day})
	var line: Dictionary = _mind().say_voiced(n, "burden_unrequited_spell_breaks", "My love for %s was Unrequited, and I kept telling myself they were good. I can't, not after this." % b.name, {"beloved": b.name})
	line["burden"] = "unrequited"
	var fact: Dictionary = with_errand(w, n, {"kind": "secret", "subject": [n.id], "owner": n.id, "source": n.id, "public": true})
	fact["spell_broken"] = true
	reveal_cost(w, n, w.living())
	# Howell's love explained their night out only once the player's case carried it (Michael, Dec 27; playtest 76676).
	town_keeps(w, n, fact)
	return {"line": line, "fact": fact}
