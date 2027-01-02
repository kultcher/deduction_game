## How a listener answers the player's presentation, around the shared model's judgement
## (legacy purge phase 4a, docs/archive/legacy_retirement_plan.md). The Workshop judges evidence
## (`w.workshop_present`, WorkshopPresentation). This module does what it doesn't:
##   - repeat bookkeeping (`n.heard`), so a case told twice is recognised;
##   - evil listeners' masked answers, and their good self via the shadow (step 2).
## The social route for protect / spare preferences and bare beliefs was removed (Michael,
## Nov 20): nothing in play reached it.
## There is no template evaluator behind it any more: a presentation the Workshop cannot
## judge is blocked at the gate (GamePresentation._presentation_gate) with its reason.
extends RefCounted

const C = preload("res://sim/content.gd")
const Mind = preload("res://sim/mind.gd")
const Evil = preload("res://sim/evil.gd")
const Presentations = preload("res://sim/dialogue_presentations.gd")
const Deduction = preload("res://sim/deduction.gd")

const ACCUSING = Deduction.ACCUSING


static func evaluate(w, n, ded: Dictionary, board: Array, scale: float, speak: bool = true) -> Dictionary:
	var lines: Array = []
	var c: Dictionary = Deduction.normalize(ded["conclusion"])
	var target = w.by_id.get(c.get("a", ""))
	var supports: Array = board.filter(func(x): return x["n"] in ded["supports"])
	# Repetition follows the conclusion and the facts behind it, not the card's wording.
	var facts: Array = supports.map(func(x): return Mind.fact_id(x))
	facts.sort()
	var key: String = "ded:%s|%s" % [Deduction.conclusion_key(c), ",".join(PackedStringArray(facts))]
	var times: int = n.heard.get(key, 0)
	n.heard[key] = times + 1
	var trace_id = w.dlog.decision(n.id, "argument", "start", null,
		{"conclusion": c, "fact_ids": facts, "card": ded.get("n", 0),
			"ledger_id": "arg:" + Deduction.conclusion_key(c),
			"repeat_count": times, "scale": scale}, c.get("a", ""))
	var audience = "player" if scale >= 1.0 else "town"
	var delivery_memory: Dictionary = n.dialogue_memory if speak and not n.silenced else n.dialogue_memory.duplicate(true)
	if n.is_evil():
		return _evil(w, n, ded, board, scale, c, target, facts, key, times, audience, delivery_memory, trace_id, speak)
	if w.workshop_present.is_valid():
		var interpreted: Dictionary = w.workshop_present.call(n, ded, [], "deduction", "private" if scale >= 1.0 else ("nomination" if scale <= 0.5 else "meeting"), speak)
		if not interpreted.is_empty():
			return interpreted
	# Every case a good listener hears is weighed by the shared assessment; there is no other
	# judge (the social route was removed, Michael, Nov 20). Without one, nothing is said.
	return {"blocked": true, "lines": [], "facts": [], "agreement": 0.0}


# ---------------------------------------------------------------- evil listeners

## `n`'s good self `sh` weighs the case, and `n` remembers how far it moved that self on each teammate (Evil.case_talk; Michael, Jan 1, on #1802).
static func _as_good_self(w, n, sh, ded: Dictionary, board: Array, scale: float, town: bool) -> Dictionary:
	var mates: Array = w.evil_team().filter(func(m): return m.alive and m != n)
	var was: Dictionary = {}
	for m in mates:
		was[m.id] = clampf(float(sh.suspicion.get(m.id, 0.0)), 0.0, Mind.Tuning.Mind.MAX_SUSPICION)
	var r: Dictionary = evaluate(w, sh, ded, board, scale, false)
	var rises: Dictionary = {}
	for m in mates:
		rises[m.id] = clampf(float(sh.suspicion.get(m.id, 0.0)), 0.0, Mind.Tuning.Mind.MAX_SUSPICION) - was[m.id]
	if not r.get("blocked", false):
		Evil.note_case(w, n, int(ded.get("n", 0)), rises, town)
	return r


static func _evil(w, n, ded: Dictionary, board: Array, scale: float, c: Dictionary, target, facts: Array,
		key: String, times: int, audience: String, delivery_memory: Dictionary, trace_id: int, speak: bool = true) -> Dictionary:
	var lines: Array = []
	var workshop_covered = false
	if target != null and target.is_evil() and c["type"] in ACCUSING:
		Evil.add_intel(w, n, "player_suspects", target.id, 0.0, "the Demonologist argues: %s" % Deduction.conclusion_text(w, c))
	w.dlog.add("argument", n.id, c.get("a", ""), {"conclusion": c, "evil": true}, "Evil hears the argument: %s" % ded["text"])
	var ask := func(): return Mind.shadow_eval(w, n, func(sh): return _as_good_self(w, n, sh, ded, board, scale, audience == "town"))
	# A case put again: the answer it chose last time, while its good self still thinks what it did then, or has come round
	# to that answer. Otherwise, or if it never answered as evil (the curse turned it since), it chooses afresh, as for a
	# new case. So its good self is asked first (the stand-in reviews of #1410).
	var sr = ask.call() if times > 0 and C.SHADOW_SELF else null
	var before: Dictionary = n.dialogue_memory.get("case_answers", {}).get(key, {}) if times > 0 else {}
	# The very same case: `key` leaves out the answers and challenges on its cards, and changing those makes it a new one.
	var shapes: Dictionary = n.dialogue_memory.get("case_shapes", {})
	var shape: int = _shape(ded.get("workshop_case", {}))
	var accepted_before: bool = str(before.get("stance", "")) == "accept" and int(shapes.get(key, 0)) == shape
	shapes[key] = shape
	n.dialogue_memory["case_shapes"] = shapes
	if not before.is_empty() and not (str(sr.dialogue.get("stance", "")) if target != n and sr != null and sr.has("dialogue") else "") in [str(before.mine), str(before.stance)]:
		before = {}
	var mask = _evil_mask(w, n, c, _agreed_before(n, c), before)
	var approved = descriptor(w, c, facts, mask.get("stance", "partial"))
	var cover_stance: String = ""
	approved["special"] = mask.get("special", "")
	approved["already"] = mask.get("already", false)
	if approved["stance"] != "accept" and approved["special"] == "":
		_evil_reason(w, n, c, ded, approved)
	var masked_answer: Dictionary = approved.duplicate(true)
	var causes: Dictionary = {}   # what in the case could have moved its good self, each way
	var mine_answer: Dictionary = {}
	# Shadow self (step 2): answer as their good self would, unless breaking cover is
	# worth it. Arguments about themselves keep the mask ("it's about me").
	if C.SHADOW_SELF:
		if times == 0:
			sr = ask.call()
		# Refused for their good self (a listener-specific exit): refuse too, as a good
		# listener would, rather than answer through the mask (Michael, Nov 20: no fallback).
		if sr != null and sr.get("blocked", false):
			return {"blocked": true, "lines": sr.get("lines", []), "facts": [], "agreement": 0.0}
		workshop_covered = sr != null and sr.get("workshop", false)
		causes = sr.get("causes", {}) if sr != null else {}
		if times > 0 and causes.has("held"):   # a case put again: what it already counted for (ReplyReason.held)
			causes = causes.duplicate()
			for way in ["up", "down"]:
				if causes[way].is_empty():
					causes[way] = causes.held[way]
		if target == n and workshop_covered and sr["dialogue"].get("same_again", false):
			# Told the same thing about itself again: "same as before", as a good soul says, not the
			# denial word for word (playtest 38229, finding 1).
			approved["voiced_text"] = sr["dialogue"]["voiced_text"]
		if target != n and sr != null and sr.has("dialogue"):
			var mine: Dictionary = sr["dialogue"]
			mine_answer = mine
			cover_stance = str(mine.get("stance", ""))
			if mine.get("stance", "") == approved["stance"]:
				approved = mine.duplicate(true)
			elif not before.is_empty():
				pass   # nothing has changed for its good self: it stands by the answer it gave
			else:
				var rank = {"reject": 0, "partial": 1, "accept": 2}
				var dev = absf(rank.get(mine["stance"], 1) - rank.get(approved["stance"], 1)) / 2.0
				var stakes = _evil_argument_stakes(w, n, c, target)
				if not Mind.evil_override(w, n, "argument", stakes, dev, "%s (good self: %s, evil: %s)" % [Deduction.conclusion_text(w, c), mine["stance"], approved["stance"]]):
					approved = mine.duplicate(true)
	if times > 0 and not workshop_covered:
		var prior: Dictionary = delivery_memory.get("decisions", {}).get(JSON.stringify([audience, Deduction.conclusion_key(c)]), {})
		# Reuse their expressed position, not new private strategy. A new audience
		# gets a cautious answer without pretending it heard the earlier reply.
		for field in ["stance", "special", "reason", "alternative", "source", "preferred"]:
			if prior.has(field):
				approved[field] = prior[field]
	var forced: String = ""   # the answer what it has said aloud leaves it: "own", or "half" when none of its own fits
	var said: String = Evil.said_side(w, n, c.get("a", "")) if audience == "town" else ""
	if said != "" and _spoken_side(c, approved) not in ["", said]:
		# It has taken the other side aloud at this meeting: whichever of its two answers agrees with that
		# is the one it gives. When neither does, the case has changed its mind, and the answer says so
		# (Michael, Dec 22; playtest 32927). Checked after a repeated case takes up its earlier answer, which
		# may be from before it took this side (Bailiff on #1268).
		var fits: Dictionary = _answer_that_fits(c, said, [mine_answer, masked_answer])
		forced = "own" if not fits.is_empty() else ""
		if fits.is_empty() and times > 0:
			# A case it accepted, spoke against since, and hears again: nothing in it is new, so it half-agrees rather
			# than turn back to the answer it has gone against (Bailiff on #1268).
			fits = descriptor(w, c, facts, "partial")
			fits["special"] = ""
			fits["already"] = false
			_evil_reason(w, n, c, ded, fits)
			forced = "half"
		if not fits.is_empty():
			approved = fits.duplicate(true)
			if times > 0 and bool(mine_answer.get("same_again", false)):
				approved.erase("voiced_text")   # "the same as before", which it isn't
			w.dlog.think(n.id, "argument", "Evil: has already spoken %s %s at this meeting, and answers to match." % [said, c.get("a", "")],
				{"use": "said_" + said, "target": c.get("a", "")})
	if audience == "town" and speak and not n.silenced:
		Evil.note_said(w, n, c.get("a", ""), _spoken_side(c, approved), "yes" if _spoken_vote(approved) == "would_hang" else "")
	if speak and not n.silenced and str(c.get("a", "")) == n.id and Deduction.spoken_type(c) in ["turned", "secret_mod", "inconsistent"]:
		# It says of itself what a good soul in its place would (Presentations.about_self_key).
		w.dlog.think(n.id, "lie", ("Denies having turned, though the curse turned it." if n.turned and c["type"] == "turned"
			else "Answers a claim about itself as a good soul would."), {"lie": true, "why": "an answer only evil gives would show what it is", "claim": c["type"]})
	if approved.get("voiced_text", "") == mine_answer.get("voiced_text", "-") and hides_what_it_knew(w, n, str(c.get("a", "")), causes):
		approved["voiced_text"] = causes.unexplained
		approved["voiced_reason"] = false
	if not n.silenced:
		if workshop_covered:
			if approved.has("voiced_text"):
				var v_shadow: String = Mind.Dialogue.apply_tics(n.id, str(approved["voiced_text"]), delivery_memory)
				lines.append({"speaker": n.id, "name": n.name, "text": v_shadow, "statement": str(approved.get("special", v_shadow)),
					# The good shadow's reply kind, so the answer bundles like a good listener's (Codex, #373).
					"reply_key": str(approved.get("voiced_reply_key", "")), "reply_named": approved.get("voiced_named", []), "vote_reply": str(approved.get("voiced_vote", "")),
					"gave_reason": bool(approved.get("voiced_reason", false))})
			else:
				# "Same as before" only when its good self would say so: a good listener answers a later day's
				# repeat on its merits (Michael, Nov 20; Beadle, Dec 24).
				var canon_ev: String = Mind.Dialogue.decision(n.id, approved, audience, delivery_memory.duplicate(true))["text"]
				lines.append(Presentations.render_evil_override(w, n, Presentations.with_cause(c, ded.get("workshop_case", {})), str(approved.get("stance", "partial")), bool(approved.get("already", false)), forced == "" and bool(mine_answer.get("same_again", false)), audience, canon_ev, delivery_memory, causes, accepted_before))
		else:
			lines.append(line(n, approved, audience, delivery_memory))
	# What it stands by is the answer it chose, kept while it repeats it. A half-agreement it was only left with by what it
	# had said aloud lasts for that meeting, as what it said does (Evil.said_side). One of its own two answers, chosen afresh
	# to match what it had said, is kept: it stands by that at the next meeting too.
	var answers: Dictionary = n.dialogue_memory.get("case_answers", {})
	if before.is_empty() and forced != "half":
		answers[key] = {"stance": str(approved["stance"]), "special": "" if approved.has("voiced_text") else str(approved.get("special", "")), "mine": cover_stance}
	n.dialogue_memory["case_answers"] = answers
	# `reply_key`: the voiced reply's key when it is the good shadow's, for the sweep's "lost the
	# thread" count (Michael, Dec 20). Log only.
	var reply_key: String = str(approved.get("voiced_reply_key", "")) if workshop_covered and approved.has("voiced_text") else ""
	w.dlog.add("argument_stance", n.id, c.get("a", ""), {"key": Deduction.conclusion_key(c), "stance": approved["stance"], "evil": true, "repeat": times > 0, "reply_key": reply_key,
		"override": workshop_covered and not approved.has("voiced_text"), "gave_reason": not lines.is_empty() and bool(lines[-1].get("gave_reason", false))})
	w.dlog.decision(n.id, "argument", "outcome", approved, {"route": "evil_mask",
		"agreement": 0.0, "updates_real_beliefs": false, "repeat_count": times}, c.get("a", ""), trace_id)
	# "masked": what they said isn't what their good cover would say, so the cover's beliefs
	# don't describe where they publicly stand (Codex on #898).
	return {"lines": lines, "agreement": 0.0, "repeated": times > 0, "dialogue": approved, "workshop": workshop_covered,
		"masked": str(approved["stance"]) != cover_stance}


## A filed case's cards with what the player chose on them, as one number; how often it was edited doesn't count.
static func _shape(case_data: Dictionary) -> int:
	return JSON.stringify(["answers", "reasons", "citations", "reading_challenges", "disputes", "faults"].map(func(f): return case_data.get(f)), "", true).hash()

## The side of the case's subject an answer takes aloud: "for", "against", or "" when it takes neither.
static func _side_of(c: Dictionary, stance: String) -> String:
	var points: String = "against" if c["type"] in ["evil", "demon", "lied", "notrole", "suspicious"] else "for" if c["type"] in ["good", "notdemon", "truthful"] else ""
	if points == "" or stance not in ["accept", "reject"]:
		return ""
	return points if stance == "accept" else ("for" if points == "against" else "against")

## How an answer says its giver would vote: "would_hang", "no_hang", or "" when it doesn't say.
static func _spoken_vote(answer: Dictionary) -> String:
	return str(answer.get("voiced_vote", "")) if answer.has("voiced_text") else ""

## The side an answer takes aloud, by the vote it announces where it announces one: "Not convinced. Voting to hang anyway" is against them, and
## "I agree, but I wouldn't hang them" is for them (Michael, Dec 22; playtest 70821, case #91: Lian said the first, then voted no as if having spoken up).
static func _spoken_side(c: Dictionary, answer: Dictionary) -> String:
	var vote: String = _spoken_vote(answer)
	return {"would_hang": "against", "no_hang": "for"}[vote] if vote in ["would_hang", "no_hang"] else _side_of(c, str(answer["stance"]))

## Whether evil drops its good self's "something I already knew" from an answer about `subject`. About a teammate, what
## the good self knew can be a sighting of them that evil keeps back when asked (MindAnswers), so the hint would lead
## to nothing (Beadle, Dec 24). The good self doesn't know its team, so it's settled here, where evil takes its answer.
static func hides_what_it_knew(w, n, subject: String, causes: Dictionary) -> bool:
	return causes.has("unexplained") and subject != n.id and Evil.is_teammate(w, n, subject)

## The first of these answers that doesn't speak against the side already taken aloud, or {}.
static func _answer_that_fits(c: Dictionary, said: String, answers: Array) -> Dictionary:
	for a in answers:
		if not a.is_empty() and _spoken_side(c, a) in ["", said]:
			return a
	return {}

## An evil listener's stated reason for not being convinced, drawn from the same kinds of
## reason good listeners give (another explanation, shaky evidence, a likelier suspect),
## so evil replies aren't all "the evidence doesn't establish that". Deterministic per
## listener and argument: no game RNG is drawn.
static func _evil_reason(w, n, c: Dictionary, ded: Dictionary, approved: Dictionary) -> void:
	var h: int = absi(hash(n.id + "|" + Deduction.conclusion_key(c)))
	var alts: Array = ded.get("explanations", []).filter(func(e): return e.get("id", -1) != ded.get("chosen", 0))
	var pick: int = h % 4
	if pick <= 1 and not alts.is_empty():
		approved["reason"] = "alternative" if pick == 0 else "possible_alternative"
		approved["alternative"] = alts[(h / 4) % alts.size()]["label"]
	elif pick == 2:
		approved["reason"] = "quality"
	else:
		approved["reason"] = "weak"
	var sg = w.by_id.get(Evil.EvilFrames.push_target(w, false, n.id))
	if c["type"] in ["evil", "demon"] and sg != null and sg.alive and sg.id != c.get("a", "") and sg != n and (h / 16) % 2 == 0:
		approved["preferred"] = sg.name


## What answering as evil (rather than as its good self) buys an evil listener: protecting a
## teammate under fire, or pushing a case against the good (more for the scapegoat).
static func _evil_argument_stakes(w, n, c: Dictionary, target) -> float:
	if target == null:
		return 0.2
	var accusing = c["type"] in ACCUSING
	if target.is_evil():
		var v = Evil.teammate_value(w, target.id)
		return Evil.worth_saving(w, n, target.id, v * (0.3 + Evil.public_heat(w, target))) if accusing else 0.4 * v
	var sg = Evil.EvilFrames.is_frame(w, target.id)
	if accusing:
		return 0.25 + (0.35 if sg else 0.0)
	return 0.3 + (0.2 if Evil.intel_threat(n, target.id) > 0.0 else 0.0)


## Whether evil has agreed to a case for this before, on whatever evidence: only then is it "already convinced" (the
## stand-in review of #1410; it used to be any it had heard).
static func _agreed_before(n, c: Dictionary) -> bool:
	var answers: Dictionary = n.dialogue_memory.get("case_answers", {})
	return answers.keys().any(func(k): return str(k).begins_with("ded:%s|" % Deduction.conclusion_key(c)) and str(answers[k].stance) == "accept")

## An evil listener's reply: drawn from the same lines a good listener uses, according to
## what serves evil, so the wording carries no alignment tell.
## A case put again gets the answer it gave before (`before`): it used to half-agree every time, whatever it had said,
## and even to a case against itself (Quill and Beadle, Dec 24).
static func _evil_mask(w, n, c: Dictionary, agreed: bool, before: Dictionary = {}) -> Dictionary:
	# Same branch order and RNG draws as the original mask; only its output is structured.
	if not before.is_empty():
		return {"stance": str(before.stance), "special": str(before.special)}
	var target = w.by_id.get(c.get("a", ""))
	var accusing = c["type"] in ACCUSING
	var serves = 0.5
	if target != null:
		if target == n and c["type"] in ["misled", "unreliable"]:
			var agrees = w.rng.randf() < 0.5
			return {"stance": "partial", "special": "I'm no liar. But my gift may have failed me; I'll grant that." if agrees else "I'm no liar, and I trust what my gift showed me. But I'll think on it."}
		if target == n and accusing:
			return {"stance": "reject", "special": "I don't buy it: it's about me, and I know it's false."}
		if target.is_evil():
			serves = 0.1 if accusing else 0.9
		else:
			serves = 0.85 if accusing else 0.3
	var r = w.decision_draw(n, "evil_town_case", str(c.get("a", "")))
	if serves >= 0.7 and agreed:
		return {"stance": "accept", "already": true}
	if serves >= 0.7 and r < 0.65:
		return {"stance": "accept"}
	if serves <= 0.2 and r < 0.4:
		return {"stance": "reject"}
	return {"stance": "partial"}


# ---------------------------------------------------------------- social speech

## A good listener's answer to speech the Workshop doesn't judge: a protect / spare
## preference, or a bare belief with no evidence. It weighs how far they trust the player
## and what they already believe about the person; it never changes suspicion. Accepted
## positions become protect / spare / believed-role preferences (Mind._apply_conclusion_pref).
# ---------------------------------------------------------------- shared helpers

static func descriptor(w, c: Dictionary, facts: Array, stance: String) -> Dictionary:
	return {"kind": "argument", "key": Deduction.conclusion_key(c), "facts": facts.duplicate(), "stance": stance,
		"claim": Deduction.conclusion_text(w, c), "target_id": c.get("a", ""),
		"accusing": c.get("type", "") in ACCUSING}


static func line(n, approved: Dictionary, audience: String, memory: Dictionary) -> Dictionary:
	return Mind.say(n, Mind.Dialogue.decision(n.id, approved, audience, memory)["text"])


## Support references for a card list, looking through nested deductions to their roots.
static func support_refs(cards: Array, board: Array, depth: int = 0) -> Array:
	var out: Array = []
	for card in cards:
		if card.get("kind", "") == "deduction" and depth < 4 and not board.is_empty():
			var inner: Array = board.filter(func(x): return x["n"] in card.get("supports", []))
			for r in support_refs(inner, board, depth + 1):
				out.append(r)
		else:
			out.append(Mind.support_ref(card))
	return out
