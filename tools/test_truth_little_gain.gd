## Truth when the lie gains little (Michael, Dec 18; docs/notes/smarter_evil_surveys.md section 1.5):
## a fresh made-up reading that's safe for the team but barely moves the town against evil's frame is
## swapped for one of its gift's readings that evil knows to be true, when that one is safe too
## (FabricationCheck._truth_instead, believed_true).
##   godot --headless --path . --script res://tools/test_truth_little_gain.gd
## The deal is a passive 10-NPC game at a meeting, found with FixtureSeeds (setup only: an evil soul
## bluffing the Seer in public with no rival claimant, and three living good souls). The readings checked are ones an evil Seer bluffer
## could make (a pair of good souls), stamped as evil's fabrications are; the alternatives are given
## as its bluff rule would give them.
extends SceneTree

const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const FabricationCheck = preload("res://sim/fabrication_check.gd")
const Evil = preload("res://sim/evil.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1

func _seer(w, pair: Array, yes: bool) -> Dictionary:
	var e: Dictionary = {"data": {"pair": pair.duplicate(), "yes": yes}, "text": "I looked at %s: %s" % [w._names(pair), "one of them reads as the Demon" if yes else "neither is the Demon"]}
	return Evil._stamp_fake(w, e, "seer", false)

func _init() -> void:
	var found: Dictionary = {}
	for day in [2, 3]:
		found = FixtureSeeds.search(day, func(g):
			# An evil soul already bluffing the Seer in public, with no one else claiming it.
			var evil: Array = g.w.living().filter(func(m): return m.is_evil() and m.claim_public and m.claimed_role == "seer" and str(g.w.evil_plan["bluffs"].get(m.id, "")) == "seer")
			var rivals: bool = evil.size() > 0 and g.w.living().any(func(m): return m != evil[0] and m.claim_public and m.claimed_role == "seer")
			var goods: Array = g.w.living_good()
			return {"n": evil[0].id, "goods": goods.map(func(m): return m.id)} if not evil.is_empty() and not rivals and goods.size() >= 3 else {}, 10)
		if not found.is_empty():
			break
	check(not found.is_empty(), "a 10-NPC deal with evil bluffing the Seer in public, unchallenged, and three living good souls")
	if found.is_empty():
		_done()
		return
	var w = found.g.w
	var n = w.by_id[str(found.n)]
	var gs: Array = found.goods
	var pair: Array = [gs[0], gs[1]]
	var frame: String = str(gs[2])  # evil's target here: someone the reading doesn't touch

	# What evil takes to be true, from who it knows is evil.
	check(FabricationCheck.believed_true(w, _seer(w, pair, false)) == 1 and FabricationCheck.believed_true(w, _seer(w, pair, true)) == 0,
		"a Seer 'neither is the Demon' on two good souls is true to evil, 'one of them is' false")
	check(FabricationCheck.believed_true(w, _seer(w, [n.id, w.demon_id], true)) == 1, "'one of them is' with the Demon in the pair is true")
	var dows: Dictionary = Evil._stamp_fake(w, {"data": {"group": [n.id, gs[0], gs[1]], "count": 1, "block": "square"}, "text": ""}, "dowser", false)
	check(FabricationCheck.believed_true(w, dows) == 1, "a Dowser count of the evil in a crowd is true when it matches the team")
	check(FabricationCheck.believed_true(w, Evil._stamp_fake(w, {"data": {}, "text": ""}, "lamplighter", false)) == -1, "a gift evil can't check from who is evil: it can't say")

	# The lie gains little against the frame: evil tells the true reading its rule offers instead.
	var lie: Dictionary = _seer(w, pair, true)
	var truth: Dictionary = _seer(w, pair, false)
	var r: Dictionary = FabricationCheck.vet(w, n, lie, func(): return [{"entry": truth, "why": "gives the other answer"}], frame)
	check(str(r.outcome) == "truth" and not bool(r.entry.data.yes), "a lie that does little against %s is swapped for the truth (%s)" % [frame, str(r.outcome)])
	check(w.dlog.entries.any(func(e): return str(e.get("data", {}).get("use", "")) == "truth_little_gain"), "and its reason is logged")

	# With no true reading among its rule's others, the lie stands.
	var lie2: Dictionary = _seer(w, pair, true)
	var other_lie: Dictionary = _seer(w, [gs[0], gs[2]], true)
	var r2: Dictionary = FabricationCheck.vet(w, n, lie2, func(): return [{"entry": other_lie, "why": "looks at others"}], frame)
	check(str(r2.outcome) == "ok" and bool(r2.entry.data.yes), "with no true reading to tell, the lie stands (%s)" % str(r2.outcome))

	# A true reading that points straight at a teammate isn't told: the lie stands.
	var lie4: Dictionary = _seer(w, pair, true)
	var r4: Dictionary = FabricationCheck.vet(w, n, lie4, func(): return [{"entry": _seer(w, [gs[0], w.demon_id], true), "why": "names the Demon"}], frame)
	check(str(r4.outcome) != "truth", "a truth that points straight at its Demon isn't told (%s)" % str(r4.outcome))

	# The lie stands when it shields a teammate: "neither X nor the Demon is the Demon" does nothing to
	# the frame, but the truth would leave the Demon more suspected (Michael, Dec 21; Steward A1).
	var cover: Dictionary = _seer(w, [gs[0], w.demon_id], false)
	var r6: Dictionary = FabricationCheck.vet(w, n, cover, func(): return [{"entry": _seer(w, pair, false), "why": "gives the other answer"}], frame)
	check(str(r6.outcome) == "ok" and w.demon_id in r6.entry.data.pair, "a lie that shields the Demon is kept (%s)" % str(r6.outcome))
	check(w.dlog.entries.any(func(e): return str(e.get("data", {}).get("use", "")) == "lie_shields" and str(e["data"].get("shields", "")) == w.demon_id), "and why is logged")

	# Nor one that clears someone its earlier readings implicated (its frame memory; Codex on #1111).
	# Injected: the memory is set by hand, as if an earlier told reading had implicated gs[0].
	n.bluff_frame[frame] = [gs[0]]
	var lie5: Dictionary = _seer(w, pair, true)
	var r5: Dictionary = FabricationCheck.vet(w, n, lie5, func(): return [{"entry": _seer(w, pair, false), "why": "gives the other answer"}], frame)
	check(str(r5.outcome) != "truth", "a truth that clears someone its story implicated isn't told (%s)" % str(r5.outcome))
	n.bluff_frame.erase(frame)

	# A recheck never swaps a lie already made for the truth.
	var lie3: Dictionary = _seer(w, pair, true)
	var r3: Dictionary = FabricationCheck.vet(w, n, lie3, func(): return [{"entry": _seer(w, pair, false), "why": "gives the other answer"}], frame, true)
	check(str(r3.outcome) != "truth", "a recheck keeps the lie it already made")
	_done()

func _done() -> void:
	print("Truth when the lie gains little: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
