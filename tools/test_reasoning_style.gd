## Reasoning styles (sim/reasoning_style.gd; Michael, Dec 31): Empiricists count what anyone could see for more and what people claim for less,
## Believers the other way round, and it fades as people die.
##   - the deal: five in a ten-person town, two and three, whatever their side; none in a seven-person town or the tutorial; nothing else moves;
##   - a card's weight: by its sort, never for what someone knows themselves;
##   - in a real town: what each clue adds is scaled and nothing else, and leaving one out for a reason is worked out under the style too.
##   godot --headless --path . --script res://tools/test_reasoning_style.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Game = preload("res://game/game.gd")
const Style = preload("res://sim/reasoning_style.gd")
const Connections = preload("res://workshop/connections.gd")
const TutorialCase = preload("res://sim/tutorial_case.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


func _init() -> void:
	_deal()
	_weights()
	_own_sights()
	_reaches_them()
	_in_town()
	print("Reasoning styles: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _deal() -> void:
	var thirds: Dictionary = {}
	var sides: Dictionary = {}
	var right: bool = true
	var covered: bool = true
	for s in range(1, 21):
		var g = Game.new()
		g.new_case(s, 10)
		var got: Dictionary = {Style.EMPIRICIST: 0, Style.BELIEVER: 0}
		for n in g.w.npcs:
			if n.reasoning != "":
				got[n.reasoning] += 1
				sides[n.alignment] = true
			if n.shadow != null:
				covered = covered and n.shadow.reasoning == n.reasoning
		right = right and got.values().min() == 2 and got.values().max() == 3
		thirds[Style.EMPIRICIST if got[Style.EMPIRICIST] == 3 else Style.BELIEVER] = true
	check(right, "five in a ten-person town have a style, two of one and three of the other (seeds 1 to 20)")
	check(thirds.size() == 2, "and either style can have the third")
	check(sides.size() == 2, "it's dealt to good and evil alike")
	check(covered, "an evil person's good self thinks as they do")
	var ten = Game.new()
	ten.new_case(1, 10)
	var was: int = ten.w.rng.state
	Style.deal(ten.w)
	check(ten.w.rng.state == was, "the deal draws nothing from the world's own")
	var small = Game.new()
	small.new_case(1, 7)
	check(small.w.npcs.all(func(n): return n.reasoning == ""), "nobody in a seven-person town has one")
	var taught = Game.new()
	taught.new_case(TutorialCase.SEED, 7, TutorialCase.case_script(), TutorialCase.scripted())
	check(taught.w.npcs.all(func(n): return n.reasoning == ""), "nor in the tutorial")


func _weights() -> void:
	check(Style.strength(10) == 1.0 and Style.strength(9) == 1.0 and is_equal_approx(Style.strength(7), 0.5) and Style.strength(5) == 0.0 and Style.strength(3) == 0.0,
		"full with nine alive, half with seven, gone with five")
	var full: Dictionary = {"kind": Style.EMPIRICIST, "strength": 1.0, "gift": "seer"}
	var believer: Dictionary = full.merged({"kind": Style.BELIEVER}, true)
	var saw: Dictionary = {"kind": "sighting", "source": "bob"}
	var read: Dictionary = {"kind": "report", "source": "bob", "role": "dowser"}
	var walked: Dictionary = {"kind": "report", "source": "bob", "role": "lamplighter"}
	var burden: Dictionary = {"kind": "secret_claim", "source": "bob"}
	var w := func(style: Dictionary, card: Dictionary, named: Array = ["cat"]) -> float: return Style.weight(style, card, "ann", named)
	check(w.call(full, saw) == Style.liked and w.call(full, walked) == Style.liked, "an Empiricist counts a sighting, or a Lamplighter's count, for more")
	check(is_equal_approx(w.call(full, read), Style.passed_over) and is_equal_approx(w.call(full, burden), Style.passed_over), "and a reading, or a burden owned up to, for less")
	check(is_equal_approx(w.call(believer, saw), Style.passed_over) and w.call(believer, read) == Style.liked and w.call(believer, burden) == Style.liked, "a Believer the other way round")
	check(is_equal_approx(w.call(full.merged({"strength": 0.5}, true), saw), (1.0 + Style.liked) / 2.0), "half as much at half strength")
	check(w.call(full, read.merged({"source": "ann"}, true)) == 1.0, "their own reading counts as it always does")
	check(w.call(full, read, ["ann"]) == 1.0, "so does what someone else read of them")
	check(w.call(full, {"kind": "claim", "source": "bob", "role": "seer"}) == 1.0, "and a claim to their own gift")
	check(w.call(full, {"kind": "event", "source": "town"}) == 1.0 and w.call({}, saw) == 1.0, "what nobody told counts the same to all, and everything does to someone with no style")


## A night's clues are weighed in one item. What Ann saw of somebody there is never played down, nor what others saw of them, but the rest of the night still is.
func _own_sights() -> void:
	var by_id: Dictionary = {"own": {"id": "own", "kind": "sighting", "source": "ann", "subject": "bob"}, "bobs": {"id": "bobs", "kind": "alibi", "source": "bob", "subject": "bob"},
		"other": {"id": "other", "kind": "sighting", "source": "dan", "subject": "cat"}, "read": {"id": "read", "kind": "report", "role": "dowser", "source": "ann", "data": {"who": "cat"}},
		"theirs": {"id": "theirs", "kind": "report", "role": "dowser", "source": "dan", "data": {"who": "cat"}}}
	for kind in ["movement", "unit"]:
		var run: Dictionary = {"people": ["ann", "bob", "cat", "dan", "eve"], "listener": {"id": "ann", "reasoning_style": {"kind": Style.BELIEVER, "strength": 1.0, "gift": "dowser"}}}
		var night: Dictionary = {"key": "movement" if kind == "movement" else "night:1", "kind": kind, "ids": ["own", "bobs", "other"], "ctx": []}
		check(Connections.styled_share(run, by_id, night, "bob") == 1.0, "a Believer who saw Bob out takes the night's clues about Bob in full (%s)" % night.key)
		check(is_equal_approx(Connections.styled_share(run, by_id, night, "cat"), Style.passed_over) and is_equal_approx(Connections.styled_share(run, by_id, night, "eve"), Style.passed_over),
			"but not the ones about anybody else")
	var reader: Dictionary = {"people": ["ann", "bob", "cat", "dan", "eve"], "listener": {"id": "ann", "reasoning_style": {"kind": Style.EMPIRICIST, "strength": 1.0, "gift": "seer"}}}
	check(Connections.styled_share(reader, by_id, {"key": "x", "kind": "unit", "ids": ["read", "theirs"], "ctx": []}, "cat") == 1.0, "an Empiricist's own reading, weighed with someone else's, still counts in full")


## In a ten-person town, everyone's own weighing on the first day is done in the style they were dealt, evil's cover included.
func _reaches_them() -> void:
	var g = Seeds.play_to_meeting(Seeds.SEEDS_FROM, 1, 10)
	var right: bool = true
	var styled: int = 0
	var covers: int = 0
	for n in g.w.living():
		var part: Dictionary = g._workshop_reason_ctx.get(n.id + (":cover" if n.is_evil() else ":good"), {}).get("rctx", {})
		if part.is_empty() or part.inputs.size() < 10 or not part.inputs[9].has("weigher"):
			continue
		var cx: Dictionary = part.inputs[9]
		right = right and str(cx.weigher.get("reasoning_style", {}).get("kind", "")) == n.reasoning
		if n.reasoning != "":
			styled += 1
			covers += 1 if n.is_evil() else 0
			var plain: Dictionary = Connections.refresh(cx.view, cx.value, cx.weigher.merged({"reasoning_style": {}}, true), cx.held, cx.state)
			right = right and (plain.items.is_empty() or plain.posterior != cx.result.posterior)
	check(right and styled >= 4 and covers >= 1, "what each of them believes is weighed in their own style (%d of them, %d evil)" % [styled, covers])


## Setup only: a real town of seven at its second meeting (a ten-person one takes several times as long). Seven are dealt no styles, so each good
## person's own weighing is done again here as an Empiricist and as a Believer.
func _in_town() -> void:
	var g = Seeds.play_to_meeting(Seeds.SEEDS_FROM, 2)
	var tried: int = 0
	var changed: Dictionary = {}
	var kept: bool = true
	var reasons_ok: bool = true
	var verify: bool = Connections.cache_verify
	Connections.cache_verify = true
	Connections.cache_stats = {"hits": 0, "misses": 0, "wrong": 0}
	for n in g.w.living_good():
		var ctx: Dictionary = g._workshop_reason_ctx.get(n.id + ":good", {}).get("rctx", {})
		if ctx.is_empty() or ctx.inputs.size() < 10 or not ctx.inputs[9].has("weigher"):
			continue
		var cx: Dictionary = ctx.inputs[9]
		var plain: Dictionary = cx.weigher.merged({"reasoning_style": {}}, true)
		var today: Dictionary = Connections.refresh(cx.view, cx.value, plain, cx.held, cx.state)
		if today.impossible:
			continue
		tried += 1
		for kind in [Style.EMPIRICIST, Style.BELIEVER]:
			var styled: Dictionary = plain.merged({"reasoning_style": {"kind": kind, "strength": 1.0, "gift": n.role}}, true)
			var r: Dictionary = Connections.refresh(cx.view, cx.value, styled, cx.held, cx.state)
			kept = kept and r.baseline == today.baseline and r.core.seed == today.core.seed and r.core.members == today.core.members and r.core.proved == today.core.proved
			var by_id: Dictionary = {}
			for c in cx.view.cards:
				by_id[c.id] = c
			for i in range(r.items.size()):
				var it: Dictionary = r.items[i]
				var sorts: Dictionary = {}
				for id in it.cards:
					sorts[Style.sort_of(by_id[id])] = true
				if it.cards.all(func(id): return str(by_id[id].source) == n.id):
					kept = kept and it.lean == today.items[i].lean
				for p in it.lean:
					var before: float = float(today.items[i].lean.get(p, 0.0))
					kept = kept and (is_zero_approx(before) and is_zero_approx(float(it.lean[p])) or signf(before) == signf(float(it.lean[p])))
					if sorts.size() == 1 and absf(before) > 0.01:
						var way: float = signf(absf(float(it.lean[p])) - absf(before))
						changed["%s %s" % [kind, sorts.keys()[0]]] = changed.get("%s %s" % [kind, sorts.keys()[0]], []) + [way]
			# Leaving a card out, with everything it can carry over from the refresh, against weighing it all again (Connections.cache_verify).
			var cards: Array = []
			for it in r.items:
				if it.cards.size() < 6:
					cards.append_array(it.cards)
			for id in cards.slice(0, 5):
				reasons_ok = reasons_ok and not Connections.drop_card_posterior(cx.view, cx.value, styled, cx.held, cx.state, r, id).is_empty()
	check(tried >= 4, "good people weighed the second day's clues (%d)" % tried)
	check(kept, "a style changes no clue's direction, nothing they know themselves, and nothing they tie together")
	check(not changed.get("empiricist gift", []).is_empty() and changed["empiricist gift"].max() <= 0.0, "claims and readings count for no more to an Empiricist")
	check(not changed.get("believer gift", []).is_empty() and changed["believer gift"].min() >= 0.0, "and no less to a Believer")
	check(not changed.get("empiricist physical", []).is_empty() and changed["empiricist physical"].min() >= 0.0, "what was seen counts no less to an Empiricist")
	check(not changed.get("believer physical", []).is_empty() and changed["believer physical"].max() <= 0.0, "and no more to a Believer")
	check(reasons_ok and int(Connections.cache_stats.wrong) == 0, "what a clue is worth as a reason is the same however it's worked out, under a style")
	Connections.cache_verify = verify
