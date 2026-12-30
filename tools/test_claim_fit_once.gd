## How a night's cards fit a claim by someone they name is counted once (Michael, Dec 30; Connections.interaction). The nights are read beside those claims
## already, so a case that cites both was adding it again: in seed 300009, Finnegan's own Warden claim excused them being out twice.
## In real towns (7-person, played passively to the day-3 meeting; the search asks only for a listener whose nights are one group and hold a card naming
## somebody who has claimed a gift, never for what they make of it):
##   - a case of just that card and that claim adds nothing on anybody, where it did before;
##   - leaving a card out (reasons) gives what a fresh weighing would, with such a case stored.
##   - and the same with a case that cites something in the core, which is weighed with all of it (Codex on #1720).
##   godot --headless --path . --script res://tools/test_claim_fit_once.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Connections = preload("res://workshop/connections.gd")
const Jury = preload("res://workshop/jury.gd")
const RA = preload("res://workshop/reason_attribution.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	var most_before := 0.0
	var most_after := 0.0
	var pairs := 0
	var drops := 0
	var off := 0.0
	for s in range(Seeds.SEEDS_FROM, Seeds.SEEDS_FROM + 30):
		if pairs >= 6:
			break
		var g = Seeds.play_to_meeting(s, 3)
		if g == null:
			continue
		for n in g.w.living_good():
			g.w.workshop_refresh.call(n)
			var ins: Array = g._workshop_reason_ctx.get(n.id + ":good", {}).get("rctx", {}).get("inputs", [])
			if ins.size() < 10 or not ins[9].get("result", {}).has("items"):
				continue
			var cx: Dictionary = ins[9]
			var found: Array = _pair(cx)
			if found.is_empty():
				continue
			pairs += 1
			var state: Dictionary = cx.state.duplicate(true)
			state["cases"] = [{"key": "c:test", "presenter": "player", "day": int(state.get("day", -1)), "cards": found, "challenges": {}, "type": "evil", "target": "", "targets": []}]
			for once in [false, true]:
				Connections.claim_fit_once = once
				var res: Dictionary = Connections.refresh(cx.view, cx.value, cx.weigher, cx.held, state)
				var most := 0.0
				for p in res.cases.lean:
					most = maxf(most, absf(float(res.cases.lean[p])))
				if once:
					most_after = maxf(most_after, most)
					for cid in cx.held:
						var fast: Dictionary = Connections.drop_card_posterior(cx.view, cx.value, cx.weigher, cx.held, state, res, cid)
						var fresh: Dictionary = Connections._drop_card_fixed_core(cx.view, cx.value, cx.weigher, cx.held, state, res, cid, {}, true)
						drops += 1
						for p in fresh:
							off = maxf(off, absf(float(fast.get(p, -1.0)) - float(fresh[p])))
				else:
					most_before = maxf(most_before, most)
			if pairs >= 6:
				break
	print("  %d pairs; the most such a case added: %.4f before, %.6f now; %d cards left out" % [pairs, most_before, most_after, drops])
	check(pairs > 0, "listeners who hold a night card and a claim by someone it names")
	check(most_before > 0.01, "the two were counted again as a case")
	check(most_after < 1e-6, "now the case adds nothing for how they fit")
	check(drops > 0 and off < 1e-9, "leaving a card out matches a fresh weighing (%.12f)" % off)
	_with_the_core()
	print("How a claim fits the nights is counted once: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


## A night card and a claim by somebody it names, neither in the core: what's known at first hand is weighed as one set with them. [] if there's none.
func _pair(cx: Dictionary) -> Array:
	var nights: Array = cx.result["items"].filter(func(it): return it.key == "movement")
	var core: Dictionary = cx.result.get("core", {})
	var inside: Array = core.get("seed", []) + core.get("members", [])
	if nights.is_empty() or "movement" in inside:
		return []
	var by_id: Dictionary = {}
	for c in cx.view.cards:
		by_id[c.id] = c
	for it in cx.result["items"]:
		if it.cards.size() != 1 or it.key in inside or by_id[it.cards[0]].kind != "claim" or not it.cards[0] in nights[0].ctx or not it.ctx.is_empty():
			continue
		for id in nights[0].cards:
			if str(by_id[it.cards[0]].source) in RA._mentions(by_id[id]):
				return [it.cards[0], id]
	return []


## A case of one core card and one night card, in towns where the core holds or reads a claim the nights are read beside. Leaving out each night card that
## changes which claims those are has to match a fresh weighing.
func _with_the_core() -> void:
	var drops := 0
	var off := 0.0
	for s in range(Seeds.SEEDS_FROM, Seeds.SEEDS_FROM + 40):
		if drops >= 6:
			break
		var g = Seeds.play_to_meeting(s, 3)
		if g == null:
			continue
		for n in g.w.living_good():
			g.w.workshop_refresh.call(n)
			var ins: Array = g._workshop_reason_ctx.get(n.id + ":good", {}).get("rctx", {}).get("inputs", [])
			if ins.size() < 10 or not ins[9].get("result", {}).has("items"):
				continue
			var cx: Dictionary = ins[9]
			var inside: Array = cx.result.core.get("seed", []) + cx.result.core.get("members", [])
			var nights: Array = cx.result["items"].filter(func(it): return it.key == "movement")
			var core_items: Array = cx.result["items"].filter(func(it): return it.key in inside)
			if nights.is_empty() or "movement" in inside or core_items.size() < 2:
				continue
			var reads: Array = []
			for it in core_items:
				reads.append_array((it.cards + it.ctx).filter(func(id): return id in nights[0].ctx))
			if reads.is_empty():
				continue
			var by_id: Dictionary = {}
			for c in cx.view.cards:
				by_id[c.id] = c
			for claim in reads:
				var who: String = str(by_id[claim].get("source", ""))
				var naming: Array = nights[0].cards.filter(func(id): return JSON.stringify(by_id[id]).contains("\"%s\"" % who))
				if naming.size() != 1 or nights[0].cards.size() < 2:
					continue
				for it in core_items:
					if claim in it.cards + it.ctx:
						continue   # the case itself touches only another core item
					var cited: String = nights[0].cards.filter(func(id): return id != naming[0])[0]
					var state: Dictionary = cx.state.duplicate(true)
					state["cases"] = [{"key": "c:core", "presenter": "player", "day": int(state.get("day", -1)), "cards": [it.cards[0], cited], "challenges": {}, "type": "evil", "target": "", "targets": []}]
					var res: Dictionary = Connections.refresh(cx.view, cx.value, cx.weigher, cx.held, state)
					var fast: Dictionary = Connections.drop_card_posterior(cx.view, cx.value, cx.weigher, cx.held, state, res, naming[0])
					var fresh: Dictionary = Connections._drop_card_fixed_core(cx.view, cx.value, cx.weigher, cx.held, state, res, naming[0], {}, true)
					drops += 1
					for p in fresh:
						off = maxf(off, absf(float(fast.get(p, -1.0)) - float(fresh[p])))
					break
	print("  %d such cards left out, off by %.9f" % [drops, off])
	check(drops > 0, "cases weighed with a core that reads such a claim")
	check(off < 1e-9, "leaving a night card out matches a fresh weighing there too (%.12f)" % off)
