## A Gainsayer who told the town nobody holds a burden, against whoever claims it before the town (Michael, Dec 25; docs/roles/gainsayer.md,
## docs/design/gainsayer_lines.md): the Gainsayer calls them out, the claimant objects, and the Gainsayer answers, on the spot. Always, once a claimant.
## Where the claim came first and the Gainsayer's own telling has just contradicted it, the claimant objects and is answered.
##   - The Gainsayer lets it pass only if it's silenced or already takes its own gift for turned (it holds that burden itself, or doubts the reading).
##   - A bluffer does the same, or its silence would give it away; never against its own side, who don't claim what it has ruled out (ruled_out_by_team).
## Speech only: the judge already sees that the reading and the claim can't both be true.
extends RefCounted

const C = preload("res://sim/content.gd")

static func _mind(): return load("res://sim/mind.gd")

## After a turn, a defence or a press: whatever was just told that calls for it. Adds the lines.
static func after(w, lines: Array, facts: Array) -> void:
	for f in facts.duplicate():
		if str(f.get("kind", "")) == "secret" and f.get("burden", false) and f.get("public", false):
			var kind: String = str(f.get("mod", f.get("secret_kind", "")))
			for g in _tellers(w, kind):
				_exchange(w, g, w.by_id.get(str(f.get("source", ""))), kind, lines, true)
		elif str(f.get("kind", "")) == "info" and str(f.get("role", "")) == "gainsayer" and str(f.get("data", {}).get("secret", "")) != "":
			var said: String = str(f.data.secret)
			var teller = w.by_id.get(str(f.get("source", "")))
			for id in w.burden_claims.get(said + ":public", []):
				if teller in _tellers(w, said):
					_exchange(w, teller, w.by_id.get(str(id)), said, lines, false)

## The living Gainsayers, real or bluffed, who have told the town that nobody holds `kind` and still stand by it.
static func _tellers(w, kind: String) -> Array:
	return w.living().filter(func(g): return not g.silenced and g.claim_public and str(g.claimed_role) == "gainsayer" and g.info_log.any(func(e): return _rules_out(e, kind) and e.get("shared", false)) and not _doubts(g, kind))

static func _rules_out(e: Dictionary, kind: String) -> bool:
	return kind != "" and str(e.get("role", "")) == "gainsayer" and not e.get("disowned", false) and str(e.get("data", {}).get("secret", "")) == kind

## Whether it takes its own reading for a turned one.
static func _doubts(g, kind: String) -> bool:
	if not g.gift_doubt.is_empty():
		return true
	return not g.is_evil() and (load("res://sim/burdens.gd").holds_known(g, kind) or not load("res://workshop/source_doubt.gd").doubts_own_gift(g).is_empty())

static func _exchange(w, g, claimant, kind: String, lines: Array, call: bool) -> void:
	if claimant == null or claimant == g or not claimant.alive or claimant.silenced or (g.is_evil() and claimant.is_evil()):
		return
	var key: String = "gainsayer_called:%s" % claimant.id
	if g.dialogue_memory.get(key, false):
		return
	g.dialogue_memory[key] = true
	var burden: String = C.secret_name(kind)
	var slots: Dictionary = {"claimant": claimant.name, "burden": burden}
	if call:
		lines.append(_mind().say_voiced(g, "gainsayer_callout", "%s claims to be %s. Nobody here is." % [claimant.name, burden], slots))
	lines.append(_mind().say_voiced(claimant, "gainsayer_callout_objection", "I am %s. Your gift is wrong." % burden, slots))
	lines.append(_mind().say_voiced(g, "gainsayer_callout_answer", "I know what I learned. One of us is wrong.", slots))
	w.dlog.add("gainsayer_callout", g.id, claimant.id, {"burden": kind, "called": call, "gainsayer_evil": g.is_evil(), "claimant_evil": claimant.is_evil()},
		"%s, who told the town nobody is %s, and %s, who says they are, contradict each other before it." % [g.name, burden, claimant.name])
	for x in [g, claimant]:
		if x.is_evil():
			w.dlog.think(x.id, "lie", "Stands by its made-up %s before the town." % ("reading that nobody is %s" % burden if x == g else "claim to be %s" % burden), {"lie": true, "why": "backing down would show the lie"})

## Whether a teammate bluffing the Gainsayer has said, or means to say, that nobody holds `kind`: evil won't claim it then (Michael, Dec 25).
static func ruled_out_by_team(w, n, kind: String) -> bool:
	return w.npcs.any(func(m): return m != n and m.is_evil() and str(w.evil_plan.get("bluffs", {}).get(m.id, "")) == "gainsayer" and (m.info_log.any(func(e): return _rules_out(e, kind)) \
		or str(m.dialogue_memory.get("gainsayer_held", {}).get("secret", "")) == kind))
