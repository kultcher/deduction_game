## An excuse the town has already been told can't be true (Michael, Dec 27; playtest 76676: Desmond, a Gainsayer, had told the town there was
## no Changeling and nobody was Ill-Omened, and was then killed by the Demon. Greta blamed a Changeling and later claimed the omen all the same).
## Before evil blames a Changeling or the Confessor, or claims a burden, it weighs what it knows the town has heard:
##   - a Gainsayer's word that the Changeling isn't in play, or that nobody holds the burden;
##   - a Gravedigger's that the one who was hanged before that night was the Changeling;
##   - for the Confessor, a Town Hall record it has been shown, when someone has claimed the record's other gift: only one of the two is in play.
## It minds on its Insight, less the more the town suspects whoever said it, so a dull liar can still blunder into it. One draw for each excuse and
## denial, kept all game: it neither notices one day and forgets the next, nor changes its mind for being asked again. Good people aren't affected: theirs is an honest guess.
extends RefCounted

const C = preload("res://sim/content.gd")
const Gifts = preload("res://sim/gifts.gd")

static func _evil(): return load("res://sim/evil.gd")

## Whether evil `n` thinks better of the excuse `kind`: "changeling" (for a sighting on night `nd`), "confessor", or a burden's id.
static func avoids(w, n, kind: String, nd: int = -1) -> bool:
	if not n.is_evil() or w.case_script == null:
		return false
	for d in denials(w, n, kind, nd):
		var r := RandomNumberGenerator.new()
		r.seed = hash([w.seed_value, n.id, "denied_excuse", kind, d.who])
		var draw: float = r.randf()
		if w.decision_draw_override.is_valid():
			draw = w.decision_draw_override.call(w.day, w.phase, n.id, "denied_excuse", kind, "", draw, 0)
		var teller = w.by_id.get(d.who)
		var p: float = clampf(float(n.traits.get("insight", 0.5)) * (1.0 - _evil().town_view(w, teller)), 0.0, 1.0)
		var key: String = "denied_excuse:%s:%s" % [kind, d.who]
		if not n.dialogue_memory.has(key):
			n.dialogue_memory[key] = draw < p
			w.dlog.think(n.id, "denied_excuse", "Evil: %s, so %s." % [d.why, "it won't use that excuse" if draw < p else "that excuse is shaky, but it doesn't see it"], {"kind": kind, "by": d.who, "p": snappedf(p, 0.001), "minds": draw < p})
		if bool(n.dialogue_memory[key]):
			return true
	return false

## Who has said, before the town, what rules `kind` out, and how: [{who, why}].
static func denials(w, n, kind: String, nd: int = -1) -> Array:
	var out: Array = []
	if kind == "confessor":
		return _record(w, n)
	for src in w.npcs:
		if src == n:
			continue
		for e in src.info_log:
			# A Gainsayer's kept fact is a telling of its own: the first two having been told says nothing of it (Bailiff on #1564).
			if e.get("disowned", false) or Gifts.withdrawn(e) or not _evil().told_town(w, src.id, int(e.get("day", -1)), str(e.get("role", "")), bool(e.get("late", false))):
				continue
			var d: Dictionary = e.get("data", {})
			if str(e.get("role", "")) == "gainsayer" and ((kind == "changeling" and str(d.get("minion", "")) == "changeling") or (kind != "changeling" and str(d.get("secret", "")) == kind)):
				out.append({"who": src.id, "why": "%s told the town there's no such thing here" % src.name})
			elif kind == "changeling" and str(e.get("role", "")) == "gravedigger" and str(d.get("role", "")) == "changeling" and int(e.get("day", -1)) <= nd:
				out.append({"who": src.id, "why": "%s told the town the Changeling was hanged by then" % src.name})
	return out

static func _record(w, n) -> Array:
	var ledger: Dictionary = (n.shadow if n.shadow != null else n).ledger
	for k in ledger:
		var card = ledger[k].get("meta", {}).get("workshop_card", {}) if ledger[k] is Dictionary else {}
		if not (card is Dictionary) or str(card.get("kind", "")) != "town_hall":
			continue
		var roles: Array = card.get("roles", card.get("content", {}).get("roles", []))
		if not ("confessor" in roles):
			continue
		for pc in w.standing_claims():
			if str(pc.get("role", "")) in roles and str(pc.role) != "confessor" and str(pc.who) != n.id:
				return [{"who": str(pc.who), "why": "the Town Hall's record has the Confessor or the %s here, and %s claims to be that" % [C.role_name(str(pc.role)), w.by_id[pc.who].name]}]
	return []
