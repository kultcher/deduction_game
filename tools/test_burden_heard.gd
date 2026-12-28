## A Burden given up before the town is remembered by everyone who hears it (Michael, Dec 27; playtest 76676: Howell gave up their love for Greta at
## the meeting, everyone trusted them less, and nobody kept the confession, so it didn't explain Howell's night out until the player's case carried it).
##   godot --headless --path . --script res://tools/test_burden_heard.gd
extends SceneTree

const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Burdens = preload("res://sim/burdens.gd")
const Mind = preload("res://sim/mind.gd")
const Tuning = preload("res://sim/tuning.gd")
const LiveEvidence = preload("res://workshop/live_evidence.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

## The confession of `o` that `l` holds (evil: its good self), or {}.
func _held(l, o) -> Dictionary:
	var mind = l.shadow if l.is_evil() and l.shadow != null else l
	for k in mind.ledger:
		var card = mind.ledger[k].get("meta", {}).get("workshop_card", {})
		if card is Dictionary and str(card.get("kind", "")) == "secret" and str(card.get("content", {}).get("owner", "")) == o.id:
			return card
	return {}

func _saw(l, o, night: int) -> bool:
	return l.beliefs.any(func(b): return str(b.get("kind", "")) == "saw" and not b.get("fake", false) and str(b.get("who", "")) == o.id and int(b.get("day", -1)) == night and int(b.get("phase", -1)) == 3)

## A real Unrequited, alive and good like their love, whom someone good saw out on a night before the meeting. The setup only.
func _pick(g) -> Dictionary:
	var w = g.w
	for o in w.living_good():
		if o.secret_mod != "unrequited" or o.silenced or o.dialogue_memory.get("unrequited_spell_broken", false) or not w.by_id[o.beloved].alive:
			continue
		for night in range(0, w.day):
			if FixtureSeeds.was_out(w, o, night):
				for l in w.living_good():
					if l != o and l.id != o.beloved and _saw(l, o, night):
						return {"ok": true, "o": o, "l": l, "night": night}
	return {}

func _init() -> void:
	var f: Dictionary = FixtureSeeds.search(2, _pick, 10)
	check(not f.is_empty(), "a town where someone saw the Unrequited out at night")
	if f.is_empty():
		quit(1)
		return
	var w = f.g.w
	var o = f.o
	var l = f.l
	print("seed %d: %s, seen by %s on night %d" % [f.seed, o.id, l.id, f.night])
	check(w.living().all(func(m): return m == o or _held(m, o).is_empty()), "nobody holds the confession before it's made")
	Mind.refresh_beliefs(w, l, "before")
	var before: float = float(l.suspicion[o.id])
	# Set by hand: how sure they are of the one they love, so that the spell breaks now. How it comes to that isn't what's tested.
	o.suspicion[o.beloved] = Tuning.Meeting.ACCUSE_SUSPICION_PIVOT + 0.01
	var told: Dictionary = Burdens.spell_breaks(w, o)
	check(not told.is_empty(), "the spell breaks")
	var minds: Array = w.living().filter(func(m): return m != o)
	check(minds.all(func(m): return not _held(m, o).is_empty()), "everyone there holds the confession, evil's good selves too")
	var card: Dictionary = _held(l, o)
	check(str(card.get("content", {}).get("beloved", "")) == o.beloved and bool(card.get("content", {}).get("spell_broken", false)), "with whom they loved, and that it's over")
	Mind.refresh_beliefs(w, l, "after")
	var after: float = float(l.suspicion[o.id])
	check(after < before, "whoever saw them out suspects them less for it (%.2f, then %.2f)" % [before, after])
	# The player's board gets the same card, so a case that carries it isn't news to them.
	load("res://game/game_board.gd")._facts(f.g, [told.fact])
	check(LiveEvidence.normalize_card(f.g.board[-1]).id == card.get("id", ""), "and it's the same card as on the player's board")
	print("test_burden_heard: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
