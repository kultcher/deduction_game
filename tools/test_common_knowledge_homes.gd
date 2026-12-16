## Common knowledge (Michael, Dec 15: NPCs know common knowledge from the start): every mind
## holds the town's home and work cards from setup (WorkshopBridge._town_profile), while the
## player's own view still gets them only as profile receipts it unlocks. The deal comes from
## FixtureSeeds.search_deal: a fresh 10-NPC deal with a good mind and an evil mind's cover.
extends SceneTree

const Bridge = preload("res://game/workshop_bridge.gd")
const Shared = preload("res://workshop/shared_ledger.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks = 0
var fails = 0

func _init() -> void:
	call_deferred("_run")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error("FAIL: " + label)

func _run() -> void:
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var good: Array = g.w.living_good()
		var covers: Array = g.w.npcs.filter(func(n): return n.is_evil() and n.shadow != null)
		return {"minds": [good[0], covers[0].shadow]} if not good.is_empty() and not covers.is_empty() else {}, 10)
	_check(not found.is_empty(), "a 10-NPC deal with a good mind and an evil cover mind exists")
	if found.is_empty():
		print("Common knowledge homes: %d checks, %d failures" % [checks, fails])
		quit(1)
		return
	var g = found.g
	var ids: Array = g.w.npcs.map(func(p): return p.id)
	# Every mind, a good one and an evil one's cover mind alike, holds both cards for everyone.
	var minds: Array = found.minds
	for m in minds:
		var input: Dictionary = Bridge.capture(g, [], m.id, "private", m)
		for kind in ["home", "work"]:
			var held: Dictionary = {}
			for r in input.evidence:
				if str(r.get("kind", "")) == kind and r.id in input.private_evidence:
					for s in r.get("subjects", r.get("subject", [])):
						held[str(s)] = true
			_check(ids.all(func(id): return held.has(id)), "%s holds a %s card for every townsperson" % [m.id, kind])
		var plan = Shared.prepare(input, {}, m.ledger, {}, [])
		var ctx: Dictionary = {}
		for c in plan.get("prepared", {}).get("view", {}).get("cards", []):
			if str(c.get("kind", "")) == "context":
				ctx[str(c.get("context_kind", ""))] = int(ctx.get(str(c.get("context_kind", "")), 0)) + 1
		_check(int(ctx.get("home", 0)) == ids.size() and int(ctx.get("work", 0)) == ids.size(),
			"%s's belief view reads them as home and work context (%s)" % [m.id, str(ctx)])
	# A home that changes after setup gives the current card, not a stale one the judge would
	# reject (test_meeting_flow moves a home after setup: the stale card blocked the solve).
	var mover = g.w.npcs[0]
	var other_blocks: Array = g.w.npcs.map(func(p): return p.home_block).filter(func(b): return b != mover.home_block)
	if not other_blocks.is_empty():
		mover.home_block = other_blocks[0]
		var m0 = minds[0]
		var moved: Dictionary = Bridge.capture(g, [], m0.id, "private", m0)
		var plan2 = Shared.prepare(moved, {}, m0.ledger, {}, [])
		var issues: Array = plan2.get("issues", [])
		_check(not issues.any(func(i): return "home card" in str(i)), "a moved home raises no invalid-home-card issue (%s)" % str(issues))
	# The player's own view is unchanged: profile receipts reach it only when unlocked.
	var mine: Dictionary = Bridge.capture(g, [], "", "private")
	_check(not mine.evidence.any(func(r): return str(r.get("kind", "")) in ["home", "work"]), "the player's view gains no town profile cards")
	print("Common knowledge homes: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
