## Whether a piece of gossip is something the player has already heard, from anyone: then nobody comes to them with it ("I'd prefer they just never approach
## if it's something the player has already heard", Michael, Dec 31). By the case board, cards thrown away since included.
extends RefCounted

const C = preload("res://sim/content.gd")
const Social = preload("res://sim/social.gd")

## `item`: one of Social._gossip_items, [kind, owner or index].
static func heard(g, n, item: Array) -> bool:
	var w = g.w
	if str(item[0]) == "secret":
		return w.by_id[item[1]].secret_known or g.board.any(func(c): return str(c.get("kind", "")) == "secret" and str(c.get("owner", "")) == str(item[1]))
	var h: Dictionary = n.hearsay[int(item[1])]
	var from: String = str(h.get("from", ""))
	# Told without saying who told them, it's no news if anyone's account says the same. Told with their name, a second witness still is.
	var unnamed: bool = Social.hides_source(w, n, h)
	var same: Callable = func(c): return unnamed or (str(c.get("source", "")) == from and not c.get("anonymous", false))
	match str(h.get("kind", "")):
		"reading":
			var e: Dictionary = h.entry
			return g.board.any(func(c): return str(c.get("kind", "")) == "info" and str(c.get("role", "")) == str(e.role) and int(c.get("day", -1)) == int(e.day) \
				and c.get("data", {}) == e.get("data", {}) and same.call(c))
		"sighting":
			return g.board.any(func(c): return str(c.get("kind", "")) == "sighting" and str(h.about) in c.get("subject", []) and int(c.get("day", -1)) == int(h.day) \
				and int(c.get("phase", -1)) == C.NIGHT and str(c.get("block", "")) == str(h.block) and (same.call(c) or str(c.get("source", "")) == "player"))
		"role_claim":
			if unnamed:   # "someone's told me they're the Seer": no news once anybody is known to say so
				return w.standing_claims().any(func(pc): return str(pc.role) == str(h.role)) or g.board.any(func(c): return str(c.get("kind", "")) == "claim" and str(c.get("role", "")) == str(h.role))
			return _knows_gift(g, from)
		"role_hint":
			return _knows_gift(g, from) or (w.by_id.has(from) and w.by_id[from].max_tier >= 2) \
				or g.board.any(func(c): return str(c.get("kind", "")) == "hint" and from in c.get("subject", []) and str(c.get("package", "")) == str(h.get("package", "")))
	return false

## Whether the player knows what `id` says their gift is.
static func _knows_gift(g, id: String) -> bool:
	var o = g.w.by_id.get(id)
	return o != null and (o.claim_public or o.max_tier >= 3 or g.board.any(func(c): return str(c.get("kind", "")) == "claim" and id in c.get("subject", [])))
