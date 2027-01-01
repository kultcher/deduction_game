## An excuse the town has already been told can't be true (Michael, Dec 27; playtest 76676: Desmond, a Gainsayer, had told the town there was
## no Changeling and nobody was Ill-Omened, and was then killed by the Demon. Greta blamed a Changeling and later claimed the omen all the same).
## Before evil blames a Changeling or the Confessor, or claims a burden, it weighs what it knows the town has heard:
##   - a Gainsayer's word that the Changeling isn't in play, or that nobody holds the burden;
##   - a Rumormonger's that somebody has another burden, as there's only one in a case (playtest 54238: Howell claimed the Mark, unprompted, the day
##     after Odette's reading of a Delusional);
##   - a Gravedigger's that the one who was hanged before that night was the Changeling;
##   - for the Confessor, a Town Hall record it has been shown, when someone has claimed the record's other gift: only one of the two is in play.
## It minds on its Insight, less the more the town suspects whoever said it, so a dull liar can still blunder into it. One draw for each excuse and
## denial, kept all game: it neither notices one day and forgets the next, nor changes its mind for being asked again. Good people aren't affected: theirs is an honest guess.
## Nothing need have been said yet for a Changeling to be a poor excuse beside a Monitor, which learns who really passed its house
## (Michael, Dec 29: "evil should use that lie less, and less still once somebody has claimed the Monitor"): beside_monitor.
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
	return kind == "changeling" and beside_monitor(w, n, nd)

## Whether `n` minds that a Monitor could show no Changeling was about on night `nd`. A Changeling walks every block, so any Monitor sound on that
## night would have learned of one, or of someone. On its Insight, times how likely it is that there's a Monitor to say so. One draw, kept all game: a claim can only make it warier.
static func beside_monitor(w, n, nd: int) -> bool:
	var risk: Dictionary = _monitor_risk(w, n, nd)
	if risk.is_empty():
		return false
	var r := RandomNumberGenerator.new()
	r.seed = hash([w.seed_value, n.id, "denied_excuse", "changeling", "monitor"])
	var draw: float = r.randf()
	if w.decision_draw_override.is_valid():
		draw = w.decision_draw_override.call(w.day, w.phase, n.id, "denied_excuse", "changeling", "monitor", draw, 0)
	var p: float = clampf(float(n.traits.get("insight", 0.5)) * float(risk.chance), 0.0, 1.0)
	var key: String = "denied_excuse:changeling:monitor:%s" % risk.who
	if not n.dialogue_memory.has(key):
		n.dialogue_memory[key] = draw < p
		w.dlog.think(n.id, "denied_excuse", "Evil: %s, so %s." % [risk.why, "it won't blame a Changeling" if draw < p else "blaming a Changeling is a risk, and it takes it"], {"kind": "changeling", "by": risk.who, "p": snappedf(p, 0.001), "minds": draw < p})
	return bool(n.dialogue_memory[key])

## How likely `n` thinks it that a Monitor could speak of night `nd`: {chance, who, why}, or {} when none could.
##   Claimed: as likely as the town is to believe the claimant, and never less than before the claim.
##   Not claimed: the chance that someone good was dealt it, by how many good people there are for the gifts evil knows nothing of. None if evil holds it as a bluff.
static func _monitor_risk(w, n, nd: int) -> Dictionary:
	if nd < C.role_def("monitor").min_gift_day or not "monitor" in w.case_script.town:
		return {}   # it learns nothing of the night before you arrived
	var open: Array = w.case_script.town.filter(func(r): return not r in w.bluffs)
	var dealt: float = 0.0 if "monitor" in w.bluffs else clampf(float(w.npcs.filter(func(m): return not m.is_evil() or m.turned).size()) / maxf(1.0, open.size()), 0.0, 1.0)
	var claims: Array = w.standing_claims().filter(func(pc): return str(pc.role) == "monitor" and str(pc.who) != n.id and not _evil().is_teammate(w, n, str(pc.who)))
	if not claims.is_empty():
		var able: Array = claims.map(func(pc): return w.by_id[str(pc.who)]).filter(func(m): return m.alive or int(m.death_day) > nd)   # hanged on day `nd` it read nothing that night (Codex on #1681); murdered in it, it told nobody
		if able.is_empty():
			return {}   # the only one didn't live to tell of it
		able.sort_custom(func(a, b): return _evil().town_view(w, a) < _evil().town_view(w, b))
		return {"chance": maxf(dealt, 1.0 - _evil().town_view(w, able[0])), "who": able[0].id, "why": "%s claims the Monitor, and would know if a Changeling had walked that night" % able[0].name}
	return {} if dealt <= 0.0 else {"chance": dealt, "who": "script", "why": "there may be a Monitor here, who'd know if a Changeling had walked that night"}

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
			elif str(e.get("role", "")) == "rumormonger" and kind != "changeling" and str(d.get("secret", "")) != kind and int(w.case_script.secrets_in_play) == 1:
				out.append({"who": src.id, "why": "%s told the town somebody is %s, and only one burden is in play" % [src.name, C.secret_name(str(d.get("secret", "")))]})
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
