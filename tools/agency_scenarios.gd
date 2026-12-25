## The agency scenario suites' shared helper (Michael, Dec 15: a fixed scenario suite that answers
## the agency questions in minutes and stays on to catch drift in how beliefs move). Each suite
## (tools/test_agency_s*.gd) builds its situation, files a case through the real Workshop path and
## presents it; this measures every good listener the case is put to:
##   susp_before/after   their suspicion of the target, bounded as every consumer reads it
##                       (WorkshopPresentation.bounded_suspicion, #1043)
##   margin_before/after their dry vote on the target (tools/dry_vote.gd): how far above or below
##                       voting yes they'd be if the target were nominated now; flip = no -> yes
##   stance, scoped      the voiced stance and the assessment's own verdict (argument_stance)
##   reject_reason       for a voiced reject: nothing_new, already or unmoved (as the I2 probe)
## and the case's badge band (WorkshopCanvas.test_juror, as the player sees it).
## Suites assert direction and loose bands, not exact values (Michael, Dec 15), and read
## `lift_on()` to pick today's expectations or the acting layer's.
extends RefCounted

const Seeds = preload("res://tools/fixture_seeds.gd")
const WorkshopCanvas = preload("res://game/workshop_canvas.gd")
const CanvasModel = preload("res://workshop/canvas_model.gd")
const WP = preload("res://game/workshop_presentation.gd")
const DryVote = preload("res://tools/dry_vote.gd")
const Connections = preload("res://workshop/connections.gd")

## Whether the acting layer is on (Connections.acting_layer): each suite runs once with it off
## (today's judge) and once on, and picks its expectations by this.
static func lift_on() -> bool:
	return Connections.acting_layer  # the acting layer (workshop/connections.gd); the suites run both


## File a case that `target` is `kind` from the board cards `ids`, through the Workshop canvas, as
## the player would. Returns {num, compiled} (num 0 when the canvas blocks it, with its issues).
static func file_case(g, ids: Array, target: String, kind: String = "evil") -> Dictionary:
	var view: Dictionary = WorkshopCanvas.view(g)
	var model = CanvasModel.new(view)
	var root: String = model.selected
	model.nodes[root].conclusion = {"type": kind, "target": target, "at": view.alignment_epoch}
	for cid in ids:
		var node: String = "e:" + str(cid)
		if model.nodes.has(node) and not model.nodes[node].has("merged"):
			model.connect_cards(node, root)
	var compiled: Dictionary = model.compile(root)
	var status: Dictionary = WorkshopCanvas.status(g, compiled)
	if status.get("blocked", true):
		return {"num": 0, "compiled": compiled, "issues": status.get("issues", [])}
	return {"num": WorkshopCanvas.file(g, compiled, 0), "compiled": compiled}


## The badge the player would see on the case: negligible, weak, moderate, strong (strong takes in
## Damning and Conclusive), contradicts, or "" when it can't be weighed.
static func badge(g, compiled: Dictionary) -> String:
	var r: Dictionary = WorkshopCanvas.test_juror(g, compiled)
	if not r.get("ready", false):
		return ""
	var cat: String = str(r.get("category", ""))
	return {"none": "negligible", "damning": "strong"}.get(cat, cat)


## Each listener's state on the target right now: {id: {susp, margin, yes}}.
static func snapshot(g, target: String, listener_ids: Array) -> Dictionary:
	var out: Dictionary = {}
	for lid in listener_ids:
		var n = g.w.by_id[lid]
		var dv: Dictionary = DryVote.evaluate_id(g.w, lid, target)
		out[lid] = {"susp": WP.bounded_suspicion(n, target), "margin": dv.get("margin", null), "yes": bool(dv.get("yes", false))}
	return out


## Present filed case `num` and measure the listeners. The one-presentation-per-meeting flag is
## reset first: a suite may present more than once in a meeting (a scenario's control, never the
## game's). Returns {id: row} with the fields in the header.
static func present(g, num: int, target: String, listener_ids: Array) -> Dictionary:
	var before: Dictionary = snapshot(g, target, listener_ids)
	var from: int = g.w.dlog.entries.size()
	g.presented_today = false  # scenario control (see above)
	g.command("present %d" % num)
	var after: Dictionary = snapshot(g, target, listener_ids)
	var stances: Dictionary = {}
	for i in range(from, g.w.dlog.entries.size()):
		var e: Dictionary = g.w.dlog.entries[i]
		if str(e.get("type", "")) == "argument_stance":
			stances[str(e.get("actor", ""))] = e.get("data", {})
	var out: Dictionary = {}
	for lid in listener_ids:
		var b: Dictionary = before[lid]
		var a: Dictionary = after[lid]
		var d: Dictionary = stances.get(lid, {})
		out[lid] = {"susp_before": b.susp, "susp_after": a.susp, "shift": a.susp - b.susp,
			"margin_before": b.margin, "margin_after": a.margin,
			"flip": not b.yes and a.yes, "stance": str(d.get("stance", "")), "scoped": str(d.get("scoped_stance", "")),
			"reject_reason": reject_reason(d), "assessed": not d.is_empty()}
	return out


## Why a voiced reject is one, from the values the stance was read from (argument_stance's
## belief_before / belief_after / nothing_new, #1036): nothing_new, already, unmoved, or "".
static func reject_reason(d: Dictionary) -> String:
	if str(d.get("stance", "")) != "reject" or not d.has("belief_after"):
		return ""
	var before: float = float(d.belief_before)
	var after: float = float(d.belief_after)
	if bool(d.get("nothing_new", false)) and WP.belief_toward("evil", before, after) > -WP.STANCE_MOVE.partial:
		return "nothing_new"
	if WP.holds_claim("evil", before):
		return "already"
	return "unmoved"


## The good listeners a case is put to at a meeting, less any excluded ids (the target, a reader).
static func listeners(g, exclude: Array) -> Array:
	return g.w.living_good().filter(func(n): return not (n.id in exclude)).map(func(n): return n.id)


## The board cards added since `before` (ids), skipping claim cards.
static func new_cards(g, before: Dictionary) -> Array:
	var ids: Array = []
	for c in WorkshopCanvas.view(g).get("cards", []):
		var cid: String = str(c.get("id", ""))
		if not before.has(cid) and str(c.get("kind", "")) != "claim":
			ids.append(cid)
	return ids


static func board_ids(g) -> Dictionary:
	var out: Dictionary = {}
	for c in WorkshopCanvas.view(g).get("cards", []):
		out[str(c.get("id", ""))] = true
	return out


static func mean(xs: Array) -> float:
	return 0.0 if xs.is_empty() else xs.reduce(func(a, b): return a + b, 0.0) / float(xs.size())


## Play an existing game forward, passively, to the meeting of day `day` (as
## FixtureSeeds.play_to_meeting does from the start). False if the game ends first.
static func advance_to_meeting(g, day: int) -> bool:
	var guard := 0
	while g.state != "over" and guard < 600 and not (g.state == "meeting" and g.w.day >= day):
		guard += 1
		match g.state:
			"approach": g.command("decline")
			"day": g.command("wait")
			"meeting": g.command("done" if g.town_quiet else "wait")
			"talk": g.command("bye")
			"nomination": g.command("vote no" if g.w.meeting.pending.get("proceeded", false) else "hear")
			"night": g.command("sleep")
			_: break
	return g.state == "meeting" and g.w.day >= day


## A case the player could file at this meeting: the target and up to `most` of the player's
## board cards that bear on them, strongest target first (Analyst: the neutral juror's ratio of
## the cards together). {} if no living person has two such cards.
static func board_case(g, most: int = 4, exclude: Array = [], need_unheld: bool = false) -> Dictionary:
	var Analyst = load("res://tools/analyst.gd")
	var view: Dictionary = WorkshopCanvas.view(g)
	var cards: Array = view.get("cards", []).filter(func(c): return str(c.get("kind", "")) in Analyst.EVIDENCE_KINDS and not c.get("profile_receipt", false))
	if need_unheld:
		# Lead with cards most of the town doesn't hold (the player's own finds), so the case has
		# something to disclose: a setup condition on the cards, not on how anyone reacts.
		var lids: Array = listeners(g, [])
		cards = cards.filter(func(c): return held_by(g, lids, str(c.id)) * 2 < lids.size()) + cards.filter(func(c): return held_by(g, lids, str(c.id)) * 2 >= lids.size())
	var best: Dictionary = {}
	for t in g.w.living():
		if t.id in exclude:
			continue
		var ids: Array = cards.filter(func(c): return Analyst._bears_on(view, c, t.id)).map(func(c): return c.id).slice(0, most)
		if ids.size() < 2:
			continue
		if need_unheld and not ids.any(func(id): return held_by(g, listeners(g, [t.id]), str(id)) * 2 < listeners(g, [t.id]).size()):
			continue
		var ev: Dictionary = Analyst.evaluate(g, view, ids, {}, t.id, Analyst.new_state(1.0))
		if not ev.get("ready", false) or ev.get("impossible", true) or float(ev.lr) <= 1.0:
			continue
		if best.is_empty() or float(ev.lr) > float(best.lr):
			best = {"target": t.id, "ids": ids, "lr": float(ev.lr)}
	return best


## How many of `lids` hold board card `cid` in their own view (their last prepared Workshop view).
static func held_by(g, lids: Array, cid: String) -> int:
	var count: int = 0
	for lid in lids:
		var view: Dictionary = g._workshop_plans.get(lid + ":good", {}).get("prepared", {}).get("view", {})
		if view.get("cards", []).any(func(c): return str(c.get("id", "")) == cid):
			count += 1
	return count


## A good gift holder who hasn't gone public tells the player their readings in private, as a
## trusted talk would: Mind.answer_gift at tier 4 (readings open), then the facts onto the board
## (GameBoard._facts, as a conversation turn does). Inorganic: the forced tier stands in for the
## trust a private talk builds, which a passive game never does; the readings and the holder are
## the deal's own. Returns the new reading cards' ids ([] if the holder told none).
static func confide(g, holder) -> Array:
	var Mind = load("res://sim/mind.gd")
	var GameBoard = load("res://game/game_board.gd")
	var before: Dictionary = board_ids(g)
	var r: Dictionary = Mind.answer_gift(g.w, holder, 4, false)  # tier 4: readings open (disclosure_gate)
	GameBoard._facts(g, r.get("facts", []))
	return new_cards(g, before).filter(func(id): return _card(g, id).get("kind", "") == "report")


## A deal's good, sober, private gift holder with at least one unshared reading naming a living
## person, or null (setup condition only).
static func confidant(g):
	for n in g.w.living_good():
		if n.claim_public or n.gift_broken() or n.is_evil():
			continue
		if n.info_log.any(func(e): return not e.get("shared", false) and _names_living(g, e)):
			return n
	return null


static func _names_living(g, e: Dictionary) -> bool:
	var d: Dictionary = e.get("data", {})
	for k in ["pair", "group", "subject", "target", "who"]:
		var v = d.get(k, null)
		for id in (v if v is Array else [v]):
			if id is String and g.w.by_id.has(id) and g.w.by_id[id].alive:
				return true
	return false


static func _card(g, cid: String) -> Dictionary:
	for c in WorkshopCanvas.view(g).get("cards", []):
		if str(c.get("id", "")) == cid:
			return c
	return {}


## A case built around cards the player was just told (`told`): the target is someone those cards
## name and bear on, and the case leads with them, then adds the player's other board cards on the
## same person (up to `most` in all). Strongest such target by the neutral juror. {} if none.
static func told_case(g, told: Array, most: int = 4, exclude: Array = []) -> Dictionary:
	var Analyst = load("res://tools/analyst.gd")
	var view: Dictionary = WorkshopCanvas.view(g)
	var cards: Array = view.get("cards", []).filter(func(c): return str(c.get("kind", "")) in Analyst.EVIDENCE_KINDS and not c.get("profile_receipt", false))
	var told_cards: Array = cards.filter(func(c): return str(c.id) in told)
	var best: Dictionary = {}
	for t in g.w.living():
		if t.id in exclude:
			continue
		var lead: Array = told_cards.filter(func(c): return Analyst._bears_on(view, c, t.id)).map(func(c): return c.id)
		if lead.is_empty():
			continue
		var rest: Array = cards.filter(func(c): return not (c.id in lead) and Analyst._bears_on(view, c, t.id)).map(func(c): return c.id)
		var ids: Array = (lead + rest).slice(0, most)
		var ev: Dictionary = Analyst.evaluate(g, view, ids, {}, t.id, Analyst.new_state(1.0))
		# A case that supports its claim (the told reading points at them), not one it argues against.
		if not ev.get("ready", false) or ev.get("impossible", true) or float(ev.lr) <= 1.0:
			continue
		if best.is_empty() or float(ev.lr) > float(best.lr):
			best = {"target": t.id, "ids": ids, "lead": lead, "lr": float(ev.lr)}
	return best


## A case's cards plus the two board cards that raise its strength most
## (greedy, by the neutral juror's likelihood ratio). [] when no card raises it: a setup
## condition on the cards, not on how anyone reacts.
static func strengthen(g, ids: Array, target: String) -> Array:
	var Analyst = load("res://tools/analyst.gd")
	var view: Dictionary = WorkshopCanvas.view(g)
	var pool: Array = view.get("cards", []).filter(func(c): return str(c.get("kind", "")) in Analyst.EVIDENCE_KINDS \
		and not c.get("profile_receipt", false) and not (c.id in ids)).map(func(c): return c.id)
	var out: Array = ids.duplicate()
	var lr: float = _lr(g, view, out, target)
	for _i in 2:
		var best: String = ""
		var best_lr: float = lr
		for cid in pool:
			if cid in out:
				continue
			var v: float = _lr(g, view, out + [cid], target)
			if v > best_lr * 1.02:
				best = cid
				best_lr = v
		if best == "":
			return []
		out.append(best)
		lr = best_lr
	return out


static func _lr(g, view: Dictionary, ids: Array, target: String) -> float:
	var Analyst = load("res://tools/analyst.gd")
	var ev: Dictionary = Analyst.evaluate(g, view, ids, {}, target, Analyst.new_state(1.0))
	if not ev.get("ready", false) or ev.get("impossible", true):
		return 0.0
	return float(ev.lr)


## Inorganic control: no NPC nominates on the given days (so no one is executed by the town),
## through the scripted case's nomination hook (sim/scripted_case.gd: a scripted day with no
## nominations left). Every other scripted hook stays as in an ordinary case, since each reads only
## its own key; the Storyteller's mode was settled at the deal. Night kills still happen.
static func hold_executions(g, days: Array) -> void:
	var noms: Dictionary = g.w.scripted.get("nominations", {})
	for d in days:
		noms[str(d)] = []
	g.w.scripted["nominations"] = noms
