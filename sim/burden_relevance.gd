## When something the town has heard bears on a Burden reading still kept back: the Gainsayer's "nobody is Marked", or the Rumormonger's "one of A and B is
## Marked". "It should be Day 3 *OR* when relevant, where by relevant I mean when it would contradict or support something. Same should be true of
## rumormonger" (Michael, Dec 31, through Seneschal; docs/design/reveal_timing.md). What counts:
##   - the Gainsayer: that Burden claimed or named by a Rumormonger (against it), or another one (for it, as there's one Burden in a case; Michael, Jan 1);
##   - the Rumormonger: anyone claiming any Burden, a Gainsayer ruling its own out, or something the Burden would explain about one of its two people.
## Nothing else said about the two counts, or it would come out early nearly every game. Evil bluffing either keeps to the same, or its timing would show.
## Only what the town has heard counts, never what was told in private. Draws nothing.
extends RefCounted

const C = preload("res://sim/content.gd")
const Gifts = preload("res://sim/gifts.gd")
const EvilFrames = preload("res://sim/evil_frames.gd")


## The gift `n` has or bluffs, when it's one of the two.
static func role_of(w, n) -> String:
	var role: String = load("res://sim/reveal_timing.gd").role_of(w, n)
	return role if role in ["gainsayer", "rumormonger"] else ""


## Whether `n` has one of these still kept back, and something the town has heard bears on it.
static func bears(w, n) -> bool:
	match role_of(w, n):
		"gainsayer":
			var G = load("res://sim/roles/gainsayer.gd")
			return G.holding(n) and not for_gainsayer(w, n, str(n.dialogue_memory[G.HELD].get("secret", ""))).is_empty()
		"rumormonger":
			return not n.claim_public and n.info_log.any(func(e): return str(e.get("role", "")) == "rumormonger" and not Gifts.withdrawn(e) and for_rumour(w, n, e) != "")
	return false


## Everyone living for whom that's so.
static func holders(w) -> Dictionary:
	var out: Dictionary = {}
	for n in w.living():
		if bears(w, n):
			out[n.id] = true
	return out


## Why a Gainsayer would tell that nobody has `kept`: {key, by, why}, with which of its lines it calls for, or {}. What contradicts it comes first.
static func for_gainsayer(w, n, kept: String) -> Dictionary:
	var claims: Dictionary = _claims(w, n)
	var rumours: Array = _told(w, n, "rumormonger")
	if claims.has(kept):
		return {"key": "claimed", "by": str(claims[kept][-1]), "why": "someone claimed %s" % kept}
	for r in rumours:
		if str(r.entry.get("data", {}).get("secret", "")) == kept:
			return {"key": "rumour", "by": r.by, "why": "a Rumormonger named %s" % kept}
	# The line for these is the plain one, which speaks of nobody's claim.
	for k in claims:
		return {"key": "few", "by": "", "why": "someone claimed %s, which it bears out" % k}
	for r in rumours:
		return {"key": "few", "by": "", "why": "a Rumormonger named %s, which it bears out" % str(r.entry.get("data", {}).get("secret", ""))}
	return {}


## Why a Rumormonger would tell its reading `e` now, or "".
static func for_rumour(w, n, e: Dictionary) -> String:
	var kind: String = str(e.get("data", {}).get("secret", ""))
	var pair: Array = e.get("data", {}).get("pair", [])
	var claims: Dictionary = _claims(w, n)
	for k in claims:
		if k == kind and claims[k].any(func(id): return id in pair):
			return "one of the two claimed %s" % kind
		return "someone claimed %s" % k
	if _told(w, n, "gainsayer").any(func(r): return str(r.entry.get("data", {}).get("secret", "")) == kind):
		return "a Gainsayer said nobody is %s" % kind
	match kind:
		"marked":
			if w.public_log.any(func(ev): return str(ev.kind) == "reading" and ev.subjects.any(func(id): return id in pair)):
				return "a reading called one of the two evil"
		"ill_omened":
			if w.public_log.any(func(ev): return str(ev.kind) == "nomination" and ev.subjects.any(func(id): return id in pair)):
				return "one of the two was nominated"
		"unrequited":
			if pair.any(func(id): return _told_out(w, n, str(id))):
				return "one of the two was said to have been out at night"
		"delusional":
			if pair.any(func(id): return _disputed(w, str(id))):
				return "one of the two gave a reading that another disputes"
	return ""


## The Burdens others have claimed before the town: kind -> who.
static func _claims(w, n) -> Dictionary:
	var out: Dictionary = {}
	for k in w.burden_claims:
		if str(k).ends_with(":public"):
			var who: Array = w.burden_claims[k].filter(func(id): return str(id) != n.id)
			if not who.is_empty():
				out[str(k).trim_suffix(":public")] = who
	return out


## Everything others have read before the town: [{by, entry}]. A Medium marks a dead person's reading `shared` at their hearth, before telling anyone, so
## that one counts only once the Medium has told it (Bailiff on #1788).
static func _town_readings(w, n) -> Array:
	var out: Array = []
	var hearths: Array = []   # [the dead, their reading, whether the town has been told]
	for m in w.npcs:
		for e in m.info_log:
			var item: Dictionary = e.get("data", {}).get("item", {})
			if str(e.get("role", "")) == "medium" and str(item.get("type", "")) == "reading" and item.get("entry") is Dictionary:
				hearths.append({"by": str(e.data.get("dead", "")), "entry": item.entry, "told": m != n and _said(e)})
	# Passed on by somebody they'd told: the dead's own log doesn't say so, and evil may have made it up (MindMeeting._late_relay; Codex on #1788).
	for r in w.relayed_readings:
		if r.by != n.id:
			out.append({"by": r.src, "entry": r.entry})
	for h in hearths:
		if h.told:
			out.append({"by": h.by, "entry": h.entry})
	for m in w.npcs:
		if m == n:
			continue
		for e in m.info_log:
			if _said(e) and not hearths.any(func(h): return h.by == m.id and ["role", "day", "phase", "data"].all(func(k): return h.entry.get(k) == e.get(k))):
				out.append({"by": m.id, "entry": e})
	return out


static func _said(e: Dictionary) -> bool:
	return bool(e.get("shared", false)) and not Gifts.withdrawn(e) and not e.get("disowned", false)


## The readings of a Burden others have told the town as the `role`.
static func _told(w, n, role: String) -> Array:
	return _town_readings(w, n).filter(func(r): return str(r.entry.get("role", "")) == role and str(r.entry.get("data", {}).get("secret", "")) != "")


## Whether `n` heard it told before the town that `id` was out at night: a sighting, on their own block too, since someone calling on a neighbour still walks
## (Burdens.unrequited_visit), or what a watch, or someone dead through the Medium, saw (Codex on #1788).
static func _told_out(w, n, id: String) -> bool:
	for r in _town_readings(w, n):
		var item: Dictionary = r.entry.get("data", {}).get("item", {})
		if id in Gifts.seen_out(r.entry) or (str(item.get("type", "")) == "sighting" and str(item.get("who", "")) == id):
			return true
	var mind = n.shadow if n.is_evil() and n.shadow != null else n
	for l in mind.ledger.values():
		var meta: Dictionary = l.get("meta", {})
		var card = meta.get("workshop_card", {})
		if not meta.get("workshop_public", false) or not card is Dictionary or str(card.get("kind", "")) != "sighting" or str(card.get("observed_at", {}).get("phase", "")) != "night":
			continue
		if id in card.content.get("subjects", []):
			return true
	return false


## Whether what `id` read has met another's word before the town: somebody it called evil, cleared by another's reading or proven good; or somebody it
## cleared, called evil by another's. A reading passed on for the dead is theirs, not the teller's (Codex on #1788).
static func _disputed(w, id: String) -> bool:
	var said: Array = []   # [{by, kind, subjects, as}]: "as" is what an accusing one calls them, or the only thing a clearing one says they aren't
	for ev in w.public_log:
		if str(ev.kind) in ["reading", "clear"] and not ev.get("data", {}).get("relayed", false):
			var d: Dictionary = ev.get("data", {})
			var as_what: String = EvilFrames.entry_frame_kind({"role": str(d.get("reading", {}).get("role", ""))}) if str(ev.kind) == "reading" \
				else ("demon" if d.get("demon_only", false) else ("minion" if d.get("minion_only", false) else ""))
			said.append({"by": _reader(w, ev), "kind": str(ev.kind), "subjects": ev.subjects, "as": as_what})
	# The public log has only the accusing side of one passed on for the dead, and the teller's name on it (Codex on #1788).
	for r in w.relayed_readings:
		said.append({"by": str(r.src), "kind": "reading", "subjects": Gifts.implicated(r.entry), "as": EvilFrames.entry_frame_kind(r.entry)})
		said.append({"by": str(r.src), "kind": "clear", "subjects": Gifts.clears(r.entry), "as": Gifts.clears_only(r.entry)})
	for mine in said.filter(func(x): return x.by == id):
		var other: String = "clear" if mine.kind == "reading" else "reading"
		for s in mine.subjects:
			if other == "clear" and w.proven_good(str(s)):
				return true
			if said.any(func(o): return o.kind == other and o.by != id and s in o.subjects and _at_odds(mine, o)):
				return true
	return false


## Whose reading a public one is. A Medium's word of a dead person's is theirs, though the town's record of it is in the Medium's name (Codex on #1795). One that
## accuses says whose it was; one that only clears doesn't, so it's found among what the Medium has told.
static func _reader(w, ev: Dictionary) -> String:
	var by: String = str(ev.by)
	if str(ev.kind) == "reading":
		return str(ev.get("data", {}).get("reading", {}).get("src", by))
	for e in (w.by_id[by].info_log if w.by_id.has(by) else []):
		var d: Dictionary = e.get("data", {})
		if str(e.get("role", "")) == "medium" and str(d.get("item", {}).get("type", "")) == "reading" and e.get("shared", false) and Gifts.clears(e) == ev.subjects:
			return str(d.get("dead", by))
	return by


## Whether one of these accuses somebody of what the other says they aren't: "not the Demon" leaves room for a Minion (Codex on #1788).
static func _at_odds(a: Dictionary, b: Dictionary) -> bool:
	var clearing: Dictionary = a if a.kind == "clear" else b
	var accusing: Dictionary = b if a.kind == "clear" else a
	return clearing["as"] == "" or clearing["as"] == accusing["as"]
