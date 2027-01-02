## The conclusion vocabulary (types, normalising, text, keys, filing checks), used by the
## board, the Case Workshop canvas and presentations. The old
## two-card template matcher and its `link` / `conclude` commands were retired in legacy
## purge phase 4 (docs/archive/legacy_retirement_plan.md): cases are built in the Workshop.
extends RefCounted

const C = preload("res://sim/content.gd")

## Conclusions that speak against someone (as opposed to for them).
const ACCUSING = ["evil", "demon", "lied", "notrole", "unreliable", "suspicious"]

## Old names kept working.
static func normalize(c: Dictionary) -> Dictionary:
	var t: String = c.get("type", "")
	if t == "poisoned" or t == "mistaken":
		c["type"] = "misled"
	return c

static func _names(w, ids: Array) -> String:
	var names: Array = ids.map(func(x): return _nm(w, x))
	if names.size() <= 1:
		return "".join(PackedStringArray(names))
	return ", ".join(PackedStringArray(names.slice(0, names.size() - 1))) + " and " + names[-1]

# ---------------------------------------------------------------- names

static func _nm(w, id: String) -> String:
	return w.by_id[id].name if w.by_id.has(id) else id

# ---------------------------------------------------------------- conclusions

## The type a conclusion is answered as. "X holds a Burden" (Michael, Dec 23) of a burden its holder knows about is
## answered as "is Marked" always was: only a good soul carries one, so it speaks for them. A hidden one is
## answered as "carries a hidden burden" was.
static func spoken_type(c: Dictionary) -> String:
	var t: String = str(c.get("type", ""))
	return "marked" if t == "secret_mod" and c.get("holds", false) and str(c.get("mod", "")) != "delusional" else t

static func conclusion_text(w, c: Dictionary) -> String:
	c = normalize(c)
	var a = _nm(w, c.get("a", ""))
	var night = (" on night %d" % c["night"]) if c.has("night") else ""
	var about = (" (card #%d)" % c["card"]) if c.get("card", -1) > 0 else ""
	match c["type"]:
		"evil":
			return "%s is evil" % a
		"demon":
			# About someone the town hanged: "was the Demon when hanged", as the Workshop
			# canvas reads it (CanvasModel.HANGED_DEMON_TEXT; Michael, Nov 19).
			# Only where a Scion could have risen (the Workshop's own gate,
			# CanvasModel.premise_offered; Steward A9): with no Scion on the script the plain form.
			var who = w.by_id.get(c.get("a", ""), null) if w != null else null
			var sc = w.case_script if w != null else null
			var minions: Array = sc.minions if sc != null else load("res://sim/script_def.gd").default_minions()
			if who != null and not who.alive and who.death_cause == "executed" and (minions.is_empty() or "scion" in minions):
				return "%s was the Demon when hanged" % a
			return "%s is the Demon" % a
		"good":
			return "%s is good" % a
		"notdemon":
			return "%s is not the Demon" % a
		"notrole":
			return "%s is not the %s" % [a, C.role_name(c["role"])]
		"lied":
			return "%s is lying%s" % [a, about]
		"truthful":
			return "%s is not lying%s" % [a, about]
		"misled":
			return "%s is misled%s%s" % [a, night, about]
		"unreliable":
			return "%s is misled or lying%s%s" % [a, night, about]
		"suspicious":
			return "%s is suspicious" % a
		"turned":
			return "%s was turned by the Revenant's curse" % a
		"secret":
			return "%s is hiding a secret (an innocent one)" % a
		"marked":
			return "%s is Marked (good, but may read as evil)" % a
		"red_herring":
			return "%s is the Seer's red herring (good, but reads as the Demon)" % a
		"secret_mod":
			if c.get("holds", false):
				return "%s holds a Burden: %s" % [a, C.secret_name(c.get("mod", ""))]
			match c.get("mod", ""):
				"delusional":
					return "%s is Delusional (their gift tells them nothing true)" % a
				"lovers":
					return "%s is a Secret Lover" % a
				"sleepwalker":
					return "%s is a Sleepwalker" % a
	return c["type"]

# ---------------------------------------------------------------- evaluation

## A key for "the same conclusion": type, person and its qualifier.
static func conclusion_key(c: Dictionary) -> String:
	return "%s:%s:%s:%s" % [c.get("type", ""), c.get("a", ""), c.get("role", c.get("mod", "")), str(c.get("night", c.get("card", "")))]

## Three-valued trace relevance from ONLY discovered board/profile receipts (`matches` | `unknown` | `contradicts`).
## Never consults hidden NPC haunts, unobserved history, or unlearned relationships.
static func trace_fit_from_receipts(person_id: String, trace_card: Dictionary, receipts: Array) -> String:
	var fam: String = str(trace_card.get("trace_family", ""))
	var night: int = int(trace_card.get("crime_night", trace_card.get("day", -1)))
	if fam == "locations":
		var locs: Array = trace_card.get("locs", [])
		var work_loc: String = ""
		var haunts: Array = []
		for r in receipts:
			if r.get("deleted", false) or person_id not in r.get("subject", []):
				continue
			var rkind: String = str(r.get("kind", ""))
			if rkind == "work":
				work_loc = str(r.get("loc", ""))
			elif rkind == "haunt":
				for hl in r.get("locs", [r.get("loc", "")]):
					if hl != "" and hl not in haunts:
						haunts.append(hl)
		if work_loc != "" and work_loc in locs:
			return "matches"
		for hl in haunts:
			if hl in locs:
				return "matches"
		if work_loc != "" and haunts.size() >= 2:
			return "contradicts"
		return "unknown"
	elif fam == "connection":
		var victim: String = str(trace_card.get("victim", ""))
		var vblock: String = str(trace_card.get("scene_block", ""))
		var known_home: String = ""
		var has_bond: bool = false
		var shared_day: bool = false
		var victim_day_locs: Dictionary = {}
		var person_day_phases: Dictionary = {}
		for r in receipts:
			if r.get("deleted", false):
				continue
			var rkind: String = str(r.get("kind", ""))
			var subjs: Array = r.get("subject", [])
			if rkind == "home":
				if person_id in subjs:
					known_home = str(r.get("block", ""))
				if vblock == "" and victim != "" and victim in subjs:
					vblock = str(r.get("block", ""))
			elif rkind == "bond" and person_id in subjs and victim != "" and victim in subjs:
				has_bond = true
			elif rkind in ["sighting", "conversation"] and int(r.get("day", -2)) == night and int(r.get("phase", -1)) in [C.MORNING, C.AFTERNOON, C.EVENING]:
				if person_id in subjs and victim != "" and victim in subjs:
					shared_day = true
				var ph: int = int(r.get("phase", -1))
				var rloc: String = str(r.get("loc", ""))
				if victim != "" and victim in subjs and rloc != "":
					victim_day_locs[ph] = rloc
				if person_id in subjs:
					person_day_phases[ph] = rloc if rloc != "" else ("block:" + str(r.get("block", "")))
		for ph_k in victim_day_locs:
			if person_day_phases.get(ph_k, "") == victim_day_locs[ph_k]:
				shared_day = true
		if has_bond or (known_home != "" and vblock != "" and known_home == vblock) or shared_day:
			return "matches"
		if known_home != "" and vblock != "" and known_home != vblock and person_day_phases.size() >= 2:
			return "contradicts"
		return "unknown"
	# Legacy block-only trace cards: check discovered home/work receipts only.
	var blk: String = str(trace_card.get("block", ""))
	if blk == "":
		return "unknown"
	var l_home: String = ""
	var l_work_blk: String = ""
	for r in receipts:
		if r.get("deleted", false) or person_id not in r.get("subject", []):
			continue
		if r.get("kind", "") == "home":
			l_home = str(r.get("block", ""))
		elif r.get("kind", "") == "work":
			var wloc2: String = str(r.get("loc", ""))
			l_work_blk = str(C.LOCATIONS[wloc2]["block"]) if C.LOCATIONS.has(wloc2) else str(r.get("block", ""))
	if (l_home != "" and l_home == blk) or (l_work_blk != "" and l_work_blk == blk):
		return "matches"
	if l_home != "" and l_work_blk != "":
		return "contradicts"
	return "unknown"

## Do these cards actually say something about the conclusion's subject?
## Uses only discovered `known_receipts` (falling back to `cards`) so filing never leaks hidden truth.
static func bears_on(w, c: Dictionary, cards: Array, known_receipts: Array = []) -> bool:
	var a: String = c.get("a", "")
	var pool: Array = known_receipts if not known_receipts.is_empty() else cards
	for x in cards:
		if a in x.get("subject", []) or x.get("source", "") == a or a in x.get("data", {}).get("pair", []):
			return true
		if x.get("kind", "") == "trace" and w.by_id.has(a):
			if trace_fit_from_receipts(a, x, pool) != "contradicts":
				return true
	return false

## Is this deduction allowed? Returns "" if fine, otherwise a reason for the player.
## A deduction can rest on weak or secondhand evidence, but it can't simply restate what
## someone has said about themselves.
static func filing_problem(w, c: Dictionary, supports: Array, board: Array, matched: bool) -> String:
	if supports.is_empty():
		return "Pick at least one card as evidence."
	var a: String = c.get("a", "")
	var cards: Array = board.filter(func(x): return x["n"] in supports)
	if cards.is_empty():
		return "Those cards aren't on your board."
	for x in cards:
		if x.get("tavern_gossip", false) or not x.get("workshop_usable", true):
			return "Card #%d is an unattributed tavern rumour and cannot be used to build a case." % int(x.get("n", 0))
	if matched:
		return ""
	var positive = spoken_type(c) in ["good", "notdemon", "truthful", "secret", "marked", "red_herring"] \
		or (c["type"] == "secret_mod" and c.get("mod", "") != "delusional")
	if not positive:
		return ""
	# A family hint is deliberately weaker than a complete role claim. Q4 allows
	# the player to offer that tentative support for innocence; the evaluator
	# weighs it as fallible speech, rather than declaring a healthy good gift.
	if c["type"] == "good" and cards.any(func(card): return card.get("kind") == "hint" and card.get("source") == a and card.get("subject", []) == [a] and card.get("package", "") in C.HINT_PACKAGES):
		return ""
	for x in cards:
		var src: String = x.get("source", "")
		var via: String = x.get("via", "")
		if src != a and via != a:
			return ""
	return "That only restates what %s has said about themselves. You need evidence from someone or something else." % _nm(w, a)
