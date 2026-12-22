## What the player saw is heard at 0.80 + 0.20 x the listener's credibility in them (Michael,
## Dec 21), and so is what their vigil shows did not happen: someone who stayed in, or a night when
## nobody stirred. Anyone else's sighting keeps its own fade.
##   godot --headless --path . --script res://tools/test_player_sightings.gd
extends "res://tools/test_connections_cases.gd"  # for _file, which files a case as the board does

const Activity = preload("res://workshop/live_activity.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Social = preload("res://sim/social.gd")
const W = Tuning.Workshop



func _init() -> void:
	_heard()
	_role_cache()
	_kernel()
	print("Player sightings: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## A real lookout: a passive game to the first night that can have one, the player keeping watch over a
## block, and the card the game then puts on the board. quiet: a watch on which nobody stirred, else one
## that saw someone go out. {g, num, seen (whom the case will name)}, or {} if no seed in range has one.
func _night(quiet: bool) -> Dictionary:
	for seed_v in range(Seeds.SEEDS_FROM, Seeds.SEEDS_FROM + 12):
		for block in C.BLOCKS:
			var g = Game.new()
			g.detailed_logging = false
			g.new_case(seed_v, 7)
			var guard := 0
			while g.state != "over" and guard < 300 and not (g.state == "night" and g.w.day >= 1):
				guard += 1
				match g.state:   # passively, as FixtureSeeds.play_to_meeting plays
					"approach": g.command("decline")
					"meeting": g.command("done" if g.town_quiet else "wait")
					"talk": g.command("bye")
					"nomination": g.command("vote no" if g.w.meeting.pending.get("proceeded", false) else "hear")
					"night": g.command("sleep")
					_: g.command("wait")
			if g.state != "night":
				break
			g.command("lookout %s" % block)
			g.command("sleep")
			if g.w.game_over:
				continue
			var cards: Array = g.board.filter(func(c): return _is_lookout(c, quiet))
			if cards.is_empty():
				continue
			var card: Dictionary = cards[0]
			var here: Array = g.w.living().filter(func(m): return m.home_block == str(card.block)) if quiet else card.subject.map(func(i): return g.w.by_id[i])
			here = here.filter(func(m): return m.alive)
			if here.is_empty() or g.w.living_good().filter(func(m): return m != here[0]).size() < 2:
				continue
			_texts[int(card.n)] = str(card.text)
			return {"g": g, "num": int(card.n), "seen": here[0], "night": 1, "label": "seed %d, %s" % [seed_v, block]}
	return {}


## A lookout's own card for night 1, of the kind asked for.
func _is_lookout(c: Dictionary, quiet: bool) -> bool:
	if str(c.get("source", "")) != "player" or int(c.get("day", -1)) != 1 or int(c.get("phase", -1)) != C.NIGHT:
		return false
	return str(c.kind) == "vigil" if quiet else str(c.kind) == "sighting" and bool(c.get("vigil", false))


## `n`'s mind as it stands, and back again, so one real night serves several cases.
func _mind_of(n) -> Array:
	return [n.ledger.duplicate(true), n.workshop_state.duplicate(true), n.hearsay.duplicate(true), n.credibility]


func _restore(g, n, was: Array) -> void:
	n.ledger = was[0].duplicate(true)
	n.workshop_state = was[1].duplicate(true)
	n.hearsay = was[2].duplicate(true)
	n.credibility = was[3]
	g._workshop_evaluations.erase(n.id + ":good")
	g._workshop_plans.erase(n.id + ":good")


## How `n` hears the lookout's card once their beliefs are refreshed at credibility `cred`: [the weight],
## or [] when they don't hold it.
func _weight(g, n, cred: float, quiet: bool) -> Array:
	n.credibility = cred
	g._workshop_evaluations.erase(n.id + ":good")
	g.w.defer_beliefs = false
	Mind.refresh_beliefs(g.w, n, " (test)")
	var view: Dictionary = g._workshop_plans.get(n.id + ":good", {}).get("prepared", {}).get("view", {})
	return view.get("cards", []).filter(func(c): return str(c.get("source", "")) == "player" and str(c.get("kind", "")) == ("coverage" if quiet else "sighting") and int(c.get("night", -1)) == 1) \
		.map(func(c): return float(c.get("hearing_weight", 1.0)))


## The player shows one good listener what a real lookout gave, at three credibilities; then the same
## passed on by another NPC (review of #1249): never above the player's own word, and heard from both,
## the player's own word, a case since taken back included. The relay's weight is set by hand, since how
## far a listener trusts a relayer is the deal's; everything else is filed and told as the game does it.
func _heard() -> void:
	for quiet in [false, true]:
		var what: String = "nobody stirred" if quiet else "seen leaving"
		var f: Dictionary = _night(quiet)
		check(not f.is_empty(), "(fixture) a real lookout: %s (%s)" % [what, f.get("label", "none found")])
		if f.is_empty():
			continue
		var g = f.g
		var good: Array = g.w.living_good().filter(func(m): return m != f.seen)
		var n = good[0]
		var teller = good[1]
		var was: Array = _mind_of(n)
		for cred in [Tuning.Trust.CRED_MIN, 0.5, Tuning.Trust.CRED_MAX]:
			_restore(g, n, was)
			var filed: int = _file(g, "evil", f.seen.id, [f.num])
			n.credibility = cred
			GamePresentation._evaluate_deduction(g, n, g.board[filed - 1], 1.0, false)
			var want: float = W.PLAYER_SIGHTING_BASE + W.PLAYER_SIGHTING_SLOPE * cred
			var got: Array = _weight(g, n, cred, quiet)
			check(got.size() == 1 and is_equal_approx(got[0], want), "%s, credibility %.1f: heard at %.2f (%s)" % [what, cred, want, str(got)])
		for way in [["", 0.1], ["", 1.0], ["told", 0.1], ["withdrawn", 0.1]]:
			var direct: String = way[0]
			var told: float = way[1]
			_restore(g, n, was)
			var filed: int = _file(g, "evil", f.seen.id, [f.num])
			n.credibility = 0.5
			if direct != "":
				GamePresentation._evaluate_deduction(g, n, g.board[filed - 1], 1.0, false)
			Social._deliver(g.w, teller, n, {"kind": "case", "about": f.seen.id, "card": g.board[filed - 1], "from": "player", "key": "case:test"})
			var weighed: bool = false
			for eid in n.ledger:
				if str(n.ledger[eid].get("meta", {}).get("kind", "")) == "shared_case":
					n.ledger[eid].weight = told
					weighed = true
			if direct == "withdrawn":
				GamePresentation.workshop_withdraw_public(g, filed)
				check(not n.workshop_state.get("presentations", {}).has(str(filed)) and n.ledger.keys().any(func(k): return str(k).begins_with("tell:kept:%d:" % filed)),
					"passed on: the player's case is taken back, its evidence kept")
			check(weighed, "passed on: the case reached the listener through another NPC")
			var own: float = W.PLAYER_SIGHTING_BASE + W.PLAYER_SIGHTING_SLOPE * 0.5
			var want: float = own if direct != "" else minf(own, told)
			var got: Array = _weight(g, n, 0.5, quiet)
			check(got.size() == 1 and is_equal_approx(got[0], want), "%s, passed on at %.1f%s: heard at %.2f (%s)" % [what, told,
				{"": "", "told": " and told by the player too", "withdrawn": " and told by the player, who then took the case back"}[direct], want, str(got)])


## A quiet lookout heard in part and heard in full are different entries in the role-fit cache
## (review of #1249): the routes it keeps read which.
func _role_cache() -> void:
	var c: Dictionary = {"id": "v", "kind": "coverage", "source": "player", "night": 1, "block": "hill", "hearing_weight": 1.0}
	var part: Dictionary = c.duplicate()
	part["hearing_weight"] = 0.9
	var Roles = preload("res://workshop/role_constraints.gd")
	check(Roles._role_cache_card_tuples([c]) != Roles._role_cache_card_tuples([part]), "the role-fit cache tells a lookout heard in part from one heard in full")


## How far an absence rules out a walk, by how it's heard. a lives on the watched hill; the Demon
## walked that night (someone died), so a Demon a must have been out.
func _kernel() -> void:
	var people: Array = []
	var homes: Dictionary = {"a": "hill", "b": "docks", "c": "market", "d": "square", "e": "market", "f": "square", "g": "docks"}
	for id in homes:
		people.append({"id": id, "name": id, "home": homes[id], "alive": id != "g"})
	var view: Dictionary = {"people": people, "cards": [], "evil_count": 2, "day": 3, "alignment_epoch": "Original alignment", "live_activity": true,
		"world_options": {"roles": true, "identities": true, "modifiers": []},
		"timeline": Activity.History.from_events([{"kind": "demon_death", "subjects": ["g"], "at": {"day": 2, "phase": "night"}}])}
	for kind in ["coverage", "sighting"]:
		for heard in [1.0, 0.9, 0.0]:
			var c: Dictionary = {"id": "v", "fact_id": "v", "kind": kind, "source": "player", "subject": "", "subjects": [], "night": 2, "block": "hill", "role": "", "data": {},
				"excluded": [], "hearing_weight": heard, "observed_at": {"day": 2, "phase": "night"}}
			if kind == "sighting":
				c.merge({"complete": true, "subject": "b", "subjects": ["b"]}, true)
			var got: float = Activity._likelihood(view, [c], people[0], "demon") / Activity._likelihood(view, [], people[0], "demon")
			var want: float = 1.0 - heard * (1.0 - W.VIGIL_MISS)
			check(is_equal_approx(got, want), "%s heard at %.1f: a Demon living there went unseen x%.3f" % ["nobody stirred" if kind == "coverage" else "someone else left", heard, got])
