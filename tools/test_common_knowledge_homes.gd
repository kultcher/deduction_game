## Common knowledge (Michael, Dec 15: NPCs know common knowledge from the start): every mind
## holds the town's home and work cards from setup (WorkshopBridge._town_profile), while the
## player's own view still gets them only as profile receipts it unlocks. Any deal shows it:
## every game mints one home and one work receipt per townsperson at setup, so no particular
## seed is needed.
extends SceneTree

const Game = preload("res://game/game.gd")
const Bridge = preload("res://game/workshop_bridge.gd")
const Shared = preload("res://workshop/shared_ledger.gd")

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
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(692, 10)
	var ids: Array = g.w.npcs.map(func(p): return p.id)
	# Every mind, a good one and an evil one's cover mind alike, holds both cards for everyone.
	var minds: Array = [g.w.living_good()[0]]
	for n in g.w.npcs:
		if n.is_evil() and n.shadow != null:
			minds.append(n.shadow)
			break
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
	# The player's own view is unchanged: profile receipts reach it only when unlocked.
	var mine: Dictionary = Bridge.capture(g, [], "", "private")
	_check(not mine.evidence.any(func(r): return str(r.get("kind", "")) in ["home", "work"]), "the player's view gains no town profile cards")
	print("Common knowledge homes: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
