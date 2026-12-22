## Does a reading confirm what the listener knows or strongly believes? (Michael, Nov 19:
## "Trust from readings that confirm what I know or strongly believe"; Lantern owns this test,
## Beadle the trust it earns.) A cutoff and tiers, not a scale:
##   "known"     the reading holds in every world the listener's own knowledge allows (its
##               own readings, role and alignment): a hard fact. Source "fact".
##   "moderate"  the listener's own chance the reading is right is at least
##               Tuning.Trust.READING_CONFIRM_MODERATE. Source "belief".
##   "small"     at least READING_CONFIRM_SMALL. Source "belief".
##   "none"      below that, or a reading this can't read (not a tabled report).
## "Right" is the better of two readings of the reading, both read from the listener's view:
## - its content holds (CaseEval's "holds" question: a Seer's "yes" is right if the Demon is
##   in the pair, a Gravedigger's role if that's who it was);
## - what it says about alignment holds: everyone it points toward evil is evil, and
##   everyone it speaks for is good (Gifts.implicated and clears, for a reading naming one
##   person toward evil). So "Edda was the Poisoner" confirms a listener who strongly
##   believes Edda is evil (Michael's example), though "the Poisoner exactly" is less sure.
## The belief side reads the listener's own chances that each person is evil (`chances`: its
## last connections refresh, the belief it acts on) for what the reading says about alignment,
## and asks its content with no cards, so the worlds are weighed by its standing view alone
## (CaseEval's team prior, which follows its suspicions only loosely: a suspicion of 0.97 weighs
## a world about as a chance of 0.7 would, so the alignment side reads the chances instead).
## The fact side asks with only its own readings, at a neutral prior, so a world is ruled out
## only by what it knows: its own readings are the prepared listener's personally received
## ones (Shared.prepare moves them into the union and keeps their ids as attention_reports).
## A reading whose content no world can fail (a count the table doesn't check, such as a
## Lamplighter's, or one true however the town is dealt) says nothing a liar couldn't, so its
## content confirms nothing; only what it says about alignment can.
## Role-naming good-info readings (`clerk`, `registrar` yes) only check coarse alignment in
## `reading_holds_table` (not specific good role identity). A Clerk's pair, so nearly always
## "holds", confirms only when the listener directly knows the named role holds (its own role in
## the pair, or one of its own role-identifying readings such as Gravedigger/Executor), or the
## whole town does (a Martyr's save: proved_in_public). A Registrar "yes" about the listener
## confirms only on its own role, and about a Martyr proven so on that; about anyone else it
## takes the usual one-person path.
## Call it before the reading is applied. Reads only; changes nothing.
extends RefCounted

const Tuning = preload("res://sim/tuning.gd")
const CaseEval = preload("res://workshop/case_eval.gd")
const Solver = preload("res://workshop/solver.gd")
const Gifts = preload("res://sim/gifts.gd")

## The chance this close to 1 counts as certain.
const CERTAIN = 1e-9

## {"tier", "agreement" (the listener's chance the reading is right, 0..1), "source" ("fact",
## "belief" or "")}. `view` and `listener`: a prepared evaluation's (Shared.prepare), with
## the reading among the view's cards.
## `chances`: {person id: the listener's chance they're evil}, from its last refresh
## (proposal.connections.posterior). Without it the alignment side asks CaseEval too.
static func assess(view: Dictionary, card: Dictionary, listener: Dictionary, chances: Dictionary = {}) -> Dictionary:
	var none: Dictionary = {"tier": "none", "agreement": 0.0, "source": ""}
	if card.is_empty() or str(card.get("kind", "")) != "report" or not Solver.tabled(card):
		return none
	if not view.get("cards", []).any(func(c): return str(c.get("id", "")) == str(card.get("id", ""))):
		return none
	var self_id: String = str(listener.get("id", listener.get("knowledge", {}).get("self", "")))
	if str(card.get("source", "")) == self_id:
		return none  # its own reading confirms nothing about its teller
	# The fact side: its own readings only, at a neutral prior.
	var knowledge: Dictionary = listener.get("knowledge", {})
	var own: Array = []
	for id in knowledge.get("own_reports", []) + knowledge.get("attention_reports", []):
		if str(id) != str(card.id) and not (str(id) in own) and view.cards.any(func(c): return str(c.get("id", "")) == str(id)):
			own.append(str(id))
	var rc: Dictionary = _role_claim_confirm(view, card, listener, own)
	if not rc.is_empty():
		return rc
	var heard: Dictionary = listener.duplicate(true)
	heard["knowledge"] = knowledge.duplicate(true)
	heard.knowledge["own_reports"] = own.duplicate()  # CaseEval weighs these on both sides
	var neutral: Dictionary = heard.duplicate(true)
	neutral["suspicion"] = {}
	var known: float = _right(view, card, neutral, own, {})
	if known >= 1.0 - CERTAIN:
		return {"tier": "known", "agreement": 1.0, "source": "fact"}
	# The belief side: no cards, the listener's own standing view.
	var agree: float = _right(view, card, heard, [], chances)
	var tier: String = "moderate" if agree >= Tuning.Trust.READING_CONFIRM_MODERATE else ("small" if agree >= Tuning.Trust.READING_CONFIRM_SMALL else "none")
	return {"tier": tier, "agreement": agree, "source": "belief" if tier != "none" else ""}

## The listener's chance the reading is right (the better of its content and its alignment),
## from `cards` and the listener's prior.
static func _right(view: Dictionary, card: Dictionary, listener: Dictionary, cards: Array, chances: Dictionary) -> float:
	var epoch = view.get("alignment_epoch", "")
	var holds: float = 0.0
	if _checked(view, card):
		var question: Dictionary = Solver.empty_case()
		question.cards = cards.duplicate()
		question.conclusion = {"type": "holds", "report": str(card.id), "target": str(card.get("source", "")), "at": epoch}
		var ev: Dictionary = CaseEval.evaluate(view, question, listener)
		if ev.get("impossible", false):
			return 0.0
		holds = clampf(float(ev.get("posterior", 0.0)), 0.0, 1.0)
	var entry: Dictionary = {"role": str(card.get("role", "")), "data": card.get("data", {})}
	var accused: Array = Gifts.implicated(entry)
	var cleared: Array = Gifts.clears(entry)
	if accused.size() > 1 or (accused.is_empty() and cleared.is_empty()):
		return holds  # a group pointed at (one of them, or a count): its content says it
	# Alignment: everyone named toward evil evil and everyone spoken for good, jointly.
	var self_id: String = str(listener.get("id", listener.get("knowledge", {}).get("self", "")))
	# Naming a hanged soul, or one the listener voted to hang, as evil only echoes what the town
	# (or the listener) already said, which any liar can do at no risk: such a reading confirms
	# only through its content, never its alignment (Michael, Dec 21; playtest 35941: Lian's
	# "Merrin, whom we hanged, was the Revenant", with no curse, earned trust from every voter).
	var echoed: Dictionary = _echoed(view, self_id)
	if accused.any(func(p): return echoed.has(str(p))):
		return holds
	if not chances.is_empty():
		var j: float = 1.0
		for p in accused:
			j *= 0.0 if str(p) == self_id else clampf(float(chances.get(str(p), 0.0)), 0.0, 1.0)
		for p in cleared:
			j *= 1.0 if str(p) == self_id else clampf(1.0 - float(chances.get(str(p), 1.0)), 0.0, 1.0)
		return maxf(holds, j)
	var align: Dictionary = Solver.empty_case()
	align.cards = cards.duplicate()
	var parts: Array = []
	for p in accused:
		parts.append({"type": "evil", "target": str(p), "at": epoch})
	for p in cleared:
		parts.append({"type": "good", "target": str(p), "at": epoch})
	var joint: float = 1.0
	for part in parts:
		# One question each, multiplied: an approximation of the joint chance (CaseEval asks
		# about one person at a time). Exact for a reading that names one person, the case
		# Michael's example is about.
		align.conclusion = part
		var e: Dictionary = CaseEval.evaluate(view, align, listener)
		if e.get("impossible", false):
			return holds
		joint *= clampf(float(e.get("posterior", 0.0)), 0.0, 1.0)
	return maxf(holds, joint)

## The people the town hanged and the people the listener voted to hang ({id: true}), from the
## view's public timeline: naming one of them as evil says nothing a liar couldn't (_right).
static func _echoed(view: Dictionary, self_id: String) -> Dictionary:
	var out: Dictionary = {}
	var tl: Dictionary = view.get("timeline", {})
	for day_key in tl.get("executions", {}):
		for person in tl.executions[day_key]:
			out[str(person)] = true
	if self_id != "":
		for e in tl.get("events", []):
			if str(e.get("kind", "")) == "vote_yes" and str(e.get("by", "")) == self_id:
				for person in e.get("subjects", []):
					out[str(person)] = true
	return out

## Whether some world could make the reading's content wrong. One that holds in every world
## (unchecked, or true however the town is dealt) can't confirm anything by its content.
static func _checked(view: Dictionary, card: Dictionary) -> bool:
	var mask: PackedByteArray = Solver.reading_holds_table(view, card)
	for b in mask:
		if b == 0:
			return true
	return false

## Role-naming good-info readings (`clerk`, `registrar` yes) only check coarse alignment in
## `reading_holds_table`; confirm them only when the listener actually knows the named role
## sits in the pair/target. Returns {} for all other readings.
static func _role_claim_confirm(view: Dictionary, card: Dictionary, listener: Dictionary, own: Array) -> Dictionary:
	var role: String = str(card.get("role", ""))
	var d: Dictionary = card.get("data", {})
	var knowledge: Dictionary = listener.get("knowledge", {})
	var self_id: String = str(listener.get("id", knowledge.get("self", "")))
	var own_role: String = str(knowledge.get("own_role", ""))
	var none: Dictionary = {"tier": "none", "agreement": 0.0, "source": ""}
	if role == "clerk":
		var named_role: String = str(d.get("role", ""))
		var pair: Array = Array(d.get("pair", [])).map(func(p): return str(p))
		if named_role == "" or pair.is_empty():
			return none
		if (self_id in pair and own_role == named_role) or proved_in_public(card, listener):
			return {"tier": "known", "agreement": 1.0, "source": "fact"}
		if _own_confirms_role_in(view, own, pair, [named_role]):
			return {"tier": "moderate", "agreement": Tuning.Trust.READING_CONFIRM_MODERATE, "source": "belief"}
		return none
	if role == "registrar" and d.has("target") and bool(d.get("yes", false)):
		var target: String = str(d.get("target", ""))
		var roles: Array = Array(d.get("roles", [])).map(func(r): return str(r))
		if target == "" or roles.is_empty():
			return none
		if target == self_id:
			if own_role != "" and own_role in roles:
				return {"tier": "known", "agreement": 1.0, "source": "fact"}
			return none
		if proved_in_public(card, listener):
			return {"tier": "known", "agreement": 1.0, "source": "fact"}
		# About someone else, a Registrar "yes" speaks for one person's alignment (Gifts.clears or
		# implicated), so it confirms as any one-person reading does: by what the listener believes
		# of that person (Michael, Nov 19). The usual path judges it (Lantern on #877).
		return {}
	return {}

## Whether a role proved before the whole town bears the reading out: a Martyr hanged in another's
## place was the Martyr beyond doubt (knowledge.public_roles, from the public save; a declaration
## that failed proves nothing). A Clerk's pair with the Martyr in it, or a Registrar's "yes" on
## them with the Martyr among its roles (playtest 73881, the Clerk follow-up; Michael, Dec 10).
static func proved_in_public(card: Dictionary, listener: Dictionary) -> bool:
	var proved: Dictionary = listener.get("knowledge", {}).get("public_roles", {})
	if proved.is_empty():
		return false
	var d: Dictionary = card.get("data", {})
	match str(card.get("role", "")):
		"clerk":
			var named: String = str(d.get("role", ""))
			return named != "" and Array(d.get("pair", [])).any(func(p): return str(proved.get(str(p), "")) == named)
		"registrar":
			var held: String = str(proved.get(str(d.get("target", "")), ""))
			return held != "" and bool(d.get("yes", false)) and Array(d.get("roles", [])).any(func(r): return str(r) == held)
	return false

static func _own_confirms_role_in(view: Dictionary, own: Array, targets: Array, roles: Array) -> bool:
	for oid in own:
		var c: Dictionary = Solver.card_by_id(view, str(oid))
		if c.is_empty():
			continue
		var cr: String = str(c.get("role", ""))
		var cd: Dictionary = c.get("data", {})
		if cr == "gravedigger":
			if str(cd.get("executed", "")) in targets and str(cd.get("role", "")) in roles:
				return true
		elif cr == "executor" and cd.has("role") and not bool(cd.get("assigned", false)):
			if str(cd.get("target", "")) in targets and str(cd.get("role", "")) in roles:
				return true
	return false
