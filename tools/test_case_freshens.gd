## A case freshens only what tells against its target (Michael, Dec 29: "a good case from the player must never make someone less suspicious"; sim/recency.gd,
## Connections.spoken_for). Citing one old clue against someone brought back everything weighed with it, their alibis and clearing sightings too.
##   - ages: what a case against someone did is set aside for what speaks for them, and only for them;
##   - whom a case accuses: the player's, a nominator's; a case that somebody is good accuses nobody;
##   - in a real town: citing an old night clue against somebody it speaks for never leaves them less suspected.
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
	_in_town()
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
	var others: Array = accused["items"].filter(func(i): return i.key == f.it.key)[0].lean.keys().filter(func(p): return p != f.t.id)
	var fresher: float = float(item.call(accused).attention) / float(item.call(before).attention)
	check(fresher > 1.0 and others.all(func(p): return absf(float(item.call(accused).lean[p]) - fresher * float(item.call(before).lean.get(p, 0.0))) < 1e-6), "for everyone else the same clues are fresh, as before")
