## The Conspiracist (Michael, Dec 31; docs/design/reasoning_styles.md, "The Conspiracist, reworked"). For review: not in the real game until Michael has seen it.
## One person's word against somebody is a clue. Two people's word is a plot: half of what a Conspiracist suspects of the accused moves to those
## who spoke against them, more of it to whoever they trust less.
##
## - They must already suspect the accused: think them likelier to be evil than on the day they were dealt, by as much as one claim has to bring (Michael,
##   Jan 1: no plots against people they trust).
## - Each claim has to raise real suspicion by itself (BAR), and still tell against them beside everything it's weighed with (a walk their gift
##   explains is no claim).
## - Their own readings and sights, and the player's, never count, nor does what they know only from a player's case, nor the word of anyone the Demon has
##   killed.
## - A third voice joins the plot and shares what has moved. It moves no more.
## - They remember it, though a claim fades, until something is proved of the accused or a teller, or the Demon kills a teller. Then it's over, and they
##   don't think it again of the same person.
## - The player's cases are worth as much as ever. What they'd believe with none of them is worked out first, the plot shifts that, and the cases' push
##   goes back on top from there, as strength and not as points, and never against the case's own side.
##
## It works on what they act on, after everything else (Connections.refresh). The judge's own value is left as it is.
extends RefCounted

const Connections = preload("res://workshop/connections.gd")

## How much a claim must raise suspicion by itself, and beside the rest of what it's weighed with.
const BAR := 0.06
const BESIDE := 0.03
const KINDS := ["report", "sighting", "testimony"]
## No one is made surer, or less sure, than this by a plot.
const SURE := 0.97

## How many Conspiracists a town of each size has (Michael, Jan 1: two in ten). A size that isn't here has none.
const IN_TOWN := {10: 2}
## For tests and comparisons: -1 deals as IN_TOWN says. `who` names them instead.
static var count: int = int(OS.get_environment("PLOTTERS")) if OS.get_environment("PLOTTERS") != "" else -1
static var who: Array = Array(OS.get_environment("PLOTTER_IDS").split(",", false))


## Deals the style from its own draw, without regard to side: it says nothing of whose side anyone is on, and the rest of the deal doesn't move. An evil one's
## good self sees the plots (MindBase.SHADOW_SAME), and evil plays the part from that. A scripted case deals none.
static func deal(w) -> void:
	if not w.scripted.is_empty():
		return
	for id in who:
		if w.by_id.has(id):
			w.by_id[id].plotter = true
	var many: int = count if count >= 0 else int(IN_TOWN.get(w.npcs.size(), 0))
	if many <= 0 or not who.is_empty():
		return
	var r := RandomNumberGenerator.new()
	r.seed = hash("%d:conspiracists" % w.seed_value)
	var ids: Array = w.npcs.map(func(n): return n.id)
	for i in mini(many, ids.size()):
		w.by_id[ids.pop_at(r.randi_range(0, ids.size() - 1))].plotter = true


## Applies the plots to one refresh. `result` is Connections.refresh's; comes back with `posterior` moved and "plots" to remember.
static func apply(view: Dictionary, value: Dictionary, weigher: Dictionary, held: Array, state: Dictionary, result: Dictionary) -> Dictionary:
	var kept: Dictionary = state.get("plots", {}).duplicate(true)
	var out: Dictionary = result.duplicate()
	out["plots"] = kept
	if result.get("impossible", false) or not result.has("items"):
		return out
	# 1. What they'd believe had the player put nothing to them.
	var bare: Dictionary = _without_player(view, value, weigher, held, state, result)
	# 2. The claims, from there.
	var living: Array = view.people.map(func(p): return str(p.id)).filter(func(p): return not _dead(view).has(p))
	var killed: Dictionary = _killed(view)
	var day: int = int(state.get("day", -1))
	var now: Dictionary = bare.result.posterior
	var settled := func(p: String) -> bool:
		var x: float = float(now.get(p, 0.5))
		return x <= Connections.FIXED or x >= 1.0 - Connections.FIXED
	for t in kept:
		var plot: Dictionary = kept[t]
		if str(plot.get("over", "")) != "":
			continue
		var gone: Array = plot.tellers.keys().filter(func(p): return killed.has(p))
		if not gone.is_empty():
			plot["over"] = "killed:" + str(gone[0])
		else:
			for p in [t] + plot.tellers.keys():
				if settled.call(p):
					plot["over"] = "proof:%s:%s" % [p, "evil" if float(now.get(p, 0.0)) > 0.5 else "good"]
					break
	var claims: Dictionary = _claims(view, value, weigher, bare, living, killed)
	for t in claims:
		if kept.has(t):
			if str(kept[t].get("over", "")) == "":
				for p in claims[t]:
					if not kept[t].tellers.has(p) and not settled.call(p):
						kept[t].tellers[p] = claims[t][p]
					elif kept[t].tellers.has(p):
						kept[t].tellers[p]["cards"] = Connections._union(kept[t].tellers[p].cards, claims[t][p].cards)
			continue
		var tellers: Dictionary = {}
		for p in claims[t]:
			if not settled.call(p):
				tellers[p] = claims[t][p]
		if tellers.size() >= 2 and not settled.call(t) and float(now.get(t, 0.0)) >= float(result.get("prior", {}).get(t, 0.0)) + BAR:
			kept[t] = {"day": day, "tellers": tellers, "over": ""}
	# 3. The shift, all at once: someone accused by one plot may be a teller in another.
	var moved: Dictionary = now.duplicate()
	var any := false
	for t in kept:
		if str(kept[t].get("over", "")) != "" or not t in living or not now.has(t):
			continue
		var to: Array = kept[t].tellers.keys().filter(func(p): return p in living and now.has(p))
		if to.is_empty():
			continue
		any = true
		var half: float = float(now[t]) / 2.0
		var doubt: Dictionary = {}
		var total := 0.0
		for p in to:
			doubt[p] = maxf(0.05, 1.0 - float(weigher.get("npc_trust", {}).get(p, 0.5)))
			total += doubt[p]
		moved[t] = float(moved[t]) - half
		for p in to:
			moved[p] = float(moved.get(p, 0.0)) + half * float(doubt[p]) / total
	if not any:
		return out
	# 4. The player's cases, back on top.
	var post: Dictionary = result.posterior.duplicate()
	for p in post:
		if is_equal_approx(float(moved.get(p, post[p])), float(now.get(p, post[p]))):
			continue
		var x: float = clampf(float(moved[p]), 1.0 - SURE, SURE)
		if bare.own:
			x = _push(x, _cases_push(float(result.posterior[p]), float(now[p]), _sides(bare.cases, p)))
		post[p] = clampf(x, 1.0 - SURE, SURE)
	out.posterior = post
	out["before_plots"] = result.posterior
	return out


static func _push(p: float, strength: float) -> float:
	return Connections.chance(Connections.logit(p) + strength)


## What the cases did, in log-odds, never against the side they argue.
static func _cases_push(with_: float, without: float, side: int) -> float:
	var s: float = Connections.logit(with_) - Connections.logit(without)
	return maxf(s, 0.0) if side > 0 else (minf(s, 0.0) if side < 0 else s)


## 1 when the player's cases only accuse `p`, -1 when they only speak for them, 0 for neither or both.
static func _sides(cases: Array, p: String) -> int:
	var sides: Dictionary = {}
	for c in cases:
		if p in Connections.case_targets(c):
			sides[-1 if str(c.get("type", "")) in ["good", "marked"] else 1] = true
	return sides.keys()[0] if sides.size() == 1 else 0


## The same refresh with the player's cases taken out: their push, the clues only they brought, what they freshened, and the player's word.
static func _without_player(view: Dictionary, value: Dictionary, weigher: Dictionary, held: Array, state: Dictionary, result: Dictionary) -> Dictionary:
	var cases: Array = state.get("cases", []).filter(func(c): return str(c.get("presenter", "")) == "player")
	var words: bool = not state.get("words", {}).is_empty()
	if cases.is_empty() and not words:
		return {"own": false, "cases": [], "result": result, "held": held}
	var st: Dictionary = state.duplicate()
	st["cases"] = state.get("cases", []).filter(func(c): return str(c.get("presenter", "")) != "player")
	st["brought"] = {}
	st.erase("words")
	var wg: Dictionary = weigher.duplicate()
	wg["recency"] = _unfreshened(weigher.get("recency", {}), cases)
	var left: Array = held.filter(func(id): return not state.get("brought", {}).has(id))
	return {"own": true, "cases": cases, "result": Connections.refresh(view, value, wg, left, st), "held": left}


static func _unfreshened(recency: Dictionary, cases: Array) -> Dictionary:
	if recency.is_empty():
		return recency
	var out: Dictionary = recency.duplicate(true)
	for c in cases:
		var whom: Array = Connections.case_targets(c)
		whom.sort()
		var key: String = ",".join(PackedStringArray(whom))
		for id in c.get("cards", []):
			var again: Dictionary = out.get("refresh_against", {}).get(str(id), {})
			if int(again.get(key, -1)) != int(c.get("day", -2)):
				continue
			again.erase(key)
			if again.is_empty():
				out.refresh_against.erase(str(id))
				out.get("card_refresh", {}).erase(str(id))
			else:
				out.card_refresh[str(id)] = again.values().max()
	return out


static func _dead(view: Dictionary) -> Dictionary:
	return view.get("timeline", {}).get("deaths", {})


static func _killed(view: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for e in view.get("timeline", {}).get("events", []):
		if str(e.get("kind", "")) == "demon_death":
			for p in e.get("subjects", []):
				out[str(p)] = true
	return out


## Who has spoken against whom: {accused: {teller: {"cards", "kind", "role", "up"}}}: every claim of theirs that counts, and the heaviest one's kind, gift and weight.
static func _claims(view: Dictionary, value: Dictionary, weigher: Dictionary, bare: Dictionary, living: Array, killed: Dictionary) -> Dictionary:
	var me: String = str(weigher.get("id", ""))
	var by_id: Dictionary = {}
	for c in view.cards:
		by_id[c.id] = c
	var people: Array = view.people.map(func(p): return str(p.id))
	var held: Array = bare.held.filter(func(id): return by_id.has(id))
	held.sort()
	var item_of: Dictionary = {}
	for it in bare.result.get("items", []):
		if str(it.kind) != "day":
			for id in it.cards:
				item_of[id] = it
	var run: Dictionary = {}
	var out: Dictionary = {}
	for id in held:
		var c: Dictionary = by_id[id]
		var said: String = str(c.get("source", ""))
		var teller: String = str(c.get("relay_source", "")) if str(c.get("relay_source", "")) != "" else said
		if not str(c.get("kind", "")) in KINDS or c.get("quoted", false) or c.get("player_word", false) or said == "player" \
				or not teller in people or teller == me or killed.has(teller):
			continue
		var named: Array = Connections._names(by_id, [id], people).filter(func(p): return p != said and p != teller and p != me and p in living)
		if named.is_empty():
			continue
		if run.is_empty():
			run = Connections.begin(view, value, weigher)
			run["by_id"] = by_id
			if run.impossible:
				return {}
		var near: Array = named + [said, teller]
		# Read beside the gifts and burdens claimed by its teller and those it names.
		var ctx: Array = held.filter(func(x): return by_id[x].kind == "context" or (by_id[x].kind in ["claim", "secret_claim"] and (str(by_id[x].get("subject", "")) in near or str(by_id[x].get("source", "")) in near)))
		var up: Dictionary = _rise(run, [id] + ctx, ctx, named)
		var it: Dictionary = item_of.get(id, {})
		for p in up:
			if float(up[p]) < BAR:
				continue
			if it.get("cards", []).size() > 1:
				var all: Array = Connections._union(it.cards, it.ctx)
				if float(_rise(run, all, all.filter(func(x): return x != id), [p]).get(p, 0.0)) < BESIDE:
					continue
			if not out.has(p):
				out[p] = {}
			var was: Dictionary = out[p].get(teller, {"cards": [], "up": 0.0})
			if float(was.up) < float(up[p]):
				was.merge({"kind": str(c.kind), "role": str(c.get("role", "")), "up": snappedf(float(up[p]), 0.001)}, true)
			was.cards.append(id)
			out[p][teller] = was
	return out


static func _rise(run: Dictionary, with_: Array, without: Array, named: Array) -> Dictionary:
	var a: Dictionary = Connections.lean(run, with_)
	var b: Dictionary = Connections.lean(run, without)
	var out: Dictionary = {}
	if a.impossible or b.impossible:
		return out
	for p in named:
		out[p] = float(a.chance.get(p, run.baseline.get(p, 0.0))) - float(b.chance.get(p, run.baseline.get(p, 0.0)))
	return out
