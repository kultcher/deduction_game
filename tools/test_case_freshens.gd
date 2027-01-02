## A case freshens only what tells against its target (Michael, Dec 29: "a good case from the player must never make someone less suspicious"; sim/recency.gd,
## Connections.spoken_for). Citing one old clue against someone brought back everything weighed with it, their alibis and clearing sightings too.
##   - ages: what a case against someone did is set aside for what speaks for them, and only for them;
##   - whom a case accuses: the player's, a nominator's; a case that somebody is good accuses nobody;
##   - in a real town: citing an old night clue against somebody it speaks for never leaves them less suspected.
##   - its badge strengthens only what tells against whoever it accuses, too (Michael, Jan 1): Connections.lift_spared.
##   - and what its clues say together never counts against the person it accuses (Michael, Jan 1): Connections.cases.
##   godot --headless --path . --script res://tools/test_case_freshens.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Recency = preload("res://sim/recency.gd")
const Connections = preload("res://workshop/connections.gd")
const SharedFacts = preload("res://workshop/shared_ledger_facts.gd")
const MindNomination = preload("res://sim/mind_nomination.gd")
const Mind = preload("res://sim/mind.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_ages()
	_accused()
	_badge()
	_in_town()
	_together()
	print("A case freshens only what tells against its target: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## Two sightings of the first night, cited together with a case against Ann on Day 4.
func _ages() -> void:
	var by_id: Dictionary = {"old": {"id": "old", "learned_at": {"day": 1}}, "older": {"id": "older", "learned_at": {"day": 1}}, "new": {"id": "new", "learned_at": {"day": 4}}}
	var cited: Dictionary = {"today": 4, "card_refresh": {"old": 4}, "refresh_against": {"old": {"ann": 4}}}
	var both: Array = ["old", "older"]
	check(Recency.age_for(both, by_id, cited) == 0, "a cited clue is back on their mind")
	check(Recency.age_for(both, by_id, cited, "ann") == 3, "not for what it says in favour of the one accused")
	check(Recency.age_for(both, by_id, cited, "bob") == 0, "but for anyone else")
	var again: Dictionary = cited.duplicate(true)
	again.refresh_against.old["bob"] = 3
	check(Recency.age_for(both, by_id, again, "ann") == 1, "an earlier case against someone else still counts for them")
	again.refresh_against.old[""] = 4
	check(Recency.age_for(both, by_id, again, "ann") == 0, "and so does anyone bringing it up without accusing them")
	# A case that brings a clue of its own.
	var brought: Dictionary = {"today": 4, "card_refresh": {"new": 4}, "refresh_against": {"new": {"ann": 4}}, "brought_against": {"new": ["ann"]}}
	check(Recency.age_for(["old", "new"], by_id, brought, "ann") == 3, "a clue the case brought doesn't freshen the older ones beside it, in their favour")
	check(Recency.age_for(["new"], by_id, brought, "ann") == 0, "but it counts in full itself, even in their favour")
	var defended: Dictionary = brought.duplicate(true)
	defended.card_refresh.new = 5
	defended.refresh_against.new[""] = 5
	defended.today = 6
	check(Recency.age_for(["old", "new"], by_id, defended, "ann") == 1, "and brought up since in their defence, it does (Codex on #1705)")
	check(Recency.accused_over(["old", "new"], brought) == ["ann"], "Ann is the one accused over them")
	check(Recency.age_for(both, by_id, {"today": 4, "card_refresh": {"old": 4}}, "ann") == 0, "with no word of whom a case was against, as before")


func _accused() -> void:
	var said := func(type: String) -> Dictionary: return {"root": 1, "arguments": [{"board_number": 1, "conclusion": {"type": type, "a": "ann", "target": "ann"}}]}
	check(SharedFacts.accused_by(said.call("evil")) == ["ann"], "a case that Ann is evil accuses Ann")
	check(SharedFacts.accused_by(said.call("good")).is_empty(), "one that Ann is good accuses nobody, so it freshens everything")
	var owners: Dictionary = {"a": ["case:1"], "b": ["case:1", "hearsay"], "c": ["case:2"]}
	check(SharedFacts.brought_against(owners, {"1": said.call("evil"), "2": said.call("good")}) == {"a": ["ann"]}, "only a clue they have from nowhere but a case against Ann was brought against Ann")
	var g = Seeds.play_to_meeting(Seeds.SEEDS_FROM, 1)
	var w = g.w
	MindNomination.recall_cited(w, w.living()[0], w.living()[1].id, [], ["fact:cited"])
	check(w.living().all(func(l): return (l.shadow if l.is_evil() and l.shadow != null else l).workshop_state.refresh_against["fact:cited"] == {w.living()[1].id: w.day}), "a clue cited in a nomination is brought back against whoever it's aimed at, for everyone who hears")


## A night's clues, one cited in a graded case against Ann: what they say against her is lifted, and what they say for her isn't.
func _badge() -> void:
	var against := func(who: String, cat: String, presenter: String = "player") -> Dictionary: return {"presenter": presenter, "day": 4, "cards": ["old"], "type": "evil", "target": who, "lift_cat": cat}
	var shares := func(cases: Array, lean: Dictionary) -> Dictionary:
		var state: Dictionary = {"day": 4, "cases": cases}
		return Connections.lifted_shares(Connections.lift_shares(state), Connections.lift_spared(state), ["old", "older"], lean)
	check(shares.call([against.call("ann", "strong")], {"ann": 0.8, "bob": -0.3}) == {"ann": 1.0, "bob": 1.0}, "a badge strengthens what tells against the accused, and everything about everyone else")
	check(shares.call([against.call("ann", "strong")], {"ann": -0.8, "bob": 0.3}) == {"bob": 1.0}, "but not what speaks for the accused")
	var both: Dictionary = shares.call([against.call("ann", "strong"), against.call("bob", "moderate", "cat")], {"ann": -0.8, "bob": -0.3})
	check(is_equal_approx(both.ann, 2.0 / 3.0) and is_equal_approx(both.bob, 1.0), "another case, against somebody else, still strengthens it at its own badge")
	var good: Dictionary = against.call("ann", "strong")
	good["type"] = "good"
	check(shares.call([good], {"ann": -0.8}) == {"ann": 1.0}, "and a case that Ann is good strengthens what speaks for her")
	good["accuses"] = ["ann"]
	check(shares.call([good], {"ann": -0.8}).is_empty(), "a presentation says whom it accuses itself")


## Setup only: a good listener with an old night clue, weighed among the nights' clues, which altogether speak for somebody else alive.
func _in_town() -> void:
	var f: Dictionary = Seeds.search(4, func(g):
		for n in g.w.living_good():
			var ev: Dictionary = g._workshop_evaluations.get(n.id + ":good", {})
			for it in ev.get("proposal", {}).get("connections", {}).get("items", []):
				if float(it.get("attention", 1.0)) >= 0.9 or it.cards.size() < 2:
					continue
				if it.cards.any(func(id): return int(n.workshop_state.get("card_refresh", {}).get(str(id), -1)) == g.w.day):
					continue   # brought up since that weighing, so it's fresh already
				for t in g.w.living():
					if t != n and float(it.lean.get(t.id, 0.0)) < -0.2:
						return {"n": n, "t": t, "it": it}
		return {}, 10, Seeds.SEEDS_FROM, 30)
	check(not f.is_empty(), "a listener with faded clues that speak for somebody")
	if f.is_empty():
		return
	var w = f.g.w
	var chance := func() -> Dictionary:
		Mind.refresh_beliefs(w, f.n, " (test)")
		return f.g._workshop_evaluations[f.n.id + ":good"].proposal.connections
	var item := func(cx: Dictionary) -> Dictionary: return cx["items"].filter(func(i): return i.key == f.it.key)[0]
	var before: Dictionary = chance.call()
	var state: Dictionary = f.n.workshop_state.duplicate(true)
	Recency.refresh_cards(w, f.n, [f.it.cards[0]], [f.t.id])
	var accused: Dictionary = chance.call()
	f.n.workshop_state = state.duplicate(true)
	Recency.refresh_cards(w, f.n, [f.it.cards[0]])
	var mentioned: Dictionary = chance.call()
	print("  seed %d, %s on %s: %.4f before, %.4f cited against them, %.4f only brought up" % [f.seed, f.n.id, f.t.id, before.posterior[f.t.id], accused.posterior[f.t.id], mentioned.posterior[f.t.id]])
	check(is_equal_approx(item.call(accused).lean[f.t.id], item.call(before).lean[f.t.id]), "cited against them, what those clues say for them stays as faded as it was")
	check(float(item.call(mentioned).lean[f.t.id]) < float(item.call(before).lean[f.t.id]) - 0.01, "brought up without accusing them, it's fresh again")
	# Not that they can't end a hair lower: the same clues are fresh against other people, and suspicions add up to the evil count, so what they take on
	# comes off everyone else. A rule that left them faded for everyone did no better over ten bot games, and changed far more (Lantern, Dec 30).
	# Measured against what the mention itself took off, so it doesn't depend on how much the clues found here say (playing out differently on #1710).
	var eased: float = float(before.posterior[f.t.id]) - float(mentioned.posterior[f.t.id])
	check(eased > 0.0 and float(accused.posterior[f.t.id]) - float(mentioned.posterior[f.t.id]) > 0.5 * eased, "so accused with it they keep most of what only bringing it up would have taken off")
	# The same clue in a strong case against them: the badge doesn't strengthen what it says for them.
	var i: Dictionary = f.g._workshop_reason_ctx[f.n.id + ":good"].rctx.inputs[9]
	var strong := func(accuses: Array) -> float:
		var st: Dictionary = i.state.duplicate(true)
		st["cases"] = st.get("cases", []) + [{"key": "case:99", "presenter": "player", "day": int(st.day), "cards": [f.it.cards[0]], "type": "evil", "target": f.t.id, "targets": [f.t.id],
			"accuses": accuses, "suspicious": false, "challenges": {}, "lift_cat": "strong"}]
		return Connections.refresh(i.view, i.value, i.weigher, i.held, st).posterior[f.t.id]
	check(strong.call([f.t.id]) > strong.call([]) + 0.005, "and a strong badge on a case against them doesn't strengthen it in their favour (%.3f, and %.3f if it did)" % [strong.call([f.t.id]), strong.call([])])
	var others: Array = accused["items"].filter(func(i): return i.key == f.it.key)[0].lean.keys().filter(func(p): return p != f.t.id)
	var fresher: float = float(item.call(accused).attention) / float(item.call(before).attention)
	check(fresher > 1.0 and others.all(func(p): return absf(float(item.call(accused).lean[p]) - fresher * float(item.call(before).lean.get(p, 0.0))) < 1e-6), "for everyone else the same clues are fresh, as before")


## Setup only: a good listener with two clues against somebody that say less together than added up, as one thing explains both.
func _together() -> void:
	var f: Dictionary = Seeds.search(2, func(g):
		for n in g.w.living_good():
			var ins: Array = g._workshop_reason_ctx.get(n.id + ":good", {}).get("rctx", {}).get("inputs", [])
			if ins.size() < 10 or not ins[9].get("result", {}).has("items"):
				continue
			var i: Dictionary = ins[9]
			for t in g.w.living():
				var on: Array = i.result["items"].filter(func(it): return it.kind == "card" and t != n and float(it.lean.get(t.id, 0.0)) > 0.15)
				if on.size() < 2:
					continue
				var cards: Array = [on[0].cards[0], on[1].cards[0]]
				if float(_case(i, t.id, cards, []).cases.lean.get(t.id, 0.0)) < -0.03:
					return {"n": n, "t": t, "i": i, "cards": cards}
		return {}, 10, Seeds.SEEDS_FROM, 30)
	check(not f.is_empty(), "a listener with two clues against somebody that overlap")
	if f.is_empty():
		return
	var id: String = f.t.id
	var none: Dictionary = Connections.refresh(f.i.view, f.i.value, f.i.weigher, f.i.held, f.i.state)
	var unsaid: Dictionary = _case(f.i, id, f.cards, [])   # the same clues put together, accusing nobody
	var accused: Dictionary = _case(f.i, id, f.cards, [id])
	print("  seed %d, %s on %s: %.3f before, %.3f with a case against them, %.3f if what it says together counted" % [f.seed, f.n.id, id, none.posterior[id], accused.posterior[id], unsaid.posterior[id]])
	check(not accused.cases.lean.has(id), "put together in a case against them, the overlap doesn't count in their favour")
	check(accused.posterior[id] > unsaid.posterior[id], "so the case leaves them more suspected than it would have")
	var others: Array = unsaid.cases.lean.keys().filter(func(p): return p != id)
	check(others.all(func(p): return is_equal_approx(float(unsaid.cases.lean[p]), float(accused.cases.lean.get(p, 0.0)))), "what it says of everyone else is the same")
	# Told twice, the second adds to the first, and still never counts against its target.
	var twice: Dictionary = _case(f.i, id, f.cards, [id], 2)
	check(float(twice.cases.lean.get(id, 0.0)) >= 0.0, "and told again, it's the same")
	# What an earlier case took off somebody it didn't accuse did count, so a later case against them takes it back (Codex on #1795).
	var told := func(accuses: Array, keys: Array) -> Dictionary: return {"presenter": "player", "keys": keys, "extra": [], "challenges": {}, "accuses": accuses}
	var after := func(first: Array, second: Array = ["ann"]) -> Array:
		var state: Dictionary = Connections.case_step(Connections.case_state([]), told.call(first, ["a", "b"])).next
		return Connections.case_step(state, told.call(second, ["a", "b", "c"])).terms[1][4]
	check(after.call(["ann"]) == ["ann"] and after.call(["bob"]).is_empty(), "a second case counts the shared clues as the first one did, by whom the first accused")
	check(after.call(["ann"], ["bob"]).is_empty(), "and told again against somebody else, they still add nothing about whom the first accused")


func _case(i: Dictionary, target: String, cards: Array, accuses: Array, times: int = 1) -> Dictionary:
	var st: Dictionary = i.state.duplicate(true)
	for k in times:
		st["cases"] = st.get("cases", []) + [{"key": "case:%d" % (98 + k), "presenter": "player", "day": int(st.day), "cards": cards if k == 0 else cards.slice(0, 1), "type": "evil", "target": target, "targets": [target],
			"accuses": accuses, "suspicious": false, "challenges": {}, "lift_cat": ""}]
	return Connections.refresh(i.view, i.value, i.weigher, i.held, st)
