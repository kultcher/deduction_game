## What the player saw is heard at 0.80 + 0.20 x the listener's credibility in them (Michael,
## Dec 21), and so is what their vigil shows did not happen: someone who stayed in, or a night when
## nobody stirred. Anyone else's sighting keeps its own fade.
##   godot --headless --path . --script res://tools/test_player_sightings.gd
extends "res://tools/test_connections_cases.gd"  # for _file, which files a case as the board does

const Activity = preload("res://workshop/live_activity.gd")
const Social = preload("res://sim/social.gd")
const W = Tuning.Workshop



func _init() -> void:
	_heard()
	_passed_on()
	_role_cache()
	_kernel()
	print("Player sightings: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## A real deal (seed 3, 10 people): the player shows one good listener what a vigil gave, in the
## card shapes the game writes (game_day_night.gd), at three credibilities.
func _heard() -> void:
	for cred in [Tuning.Trust.CRED_MIN, 0.5, Tuning.Trust.CRED_MAX]:
		for quiet in [false, true]:
			var g = Game.new()
			g.detailed_logging = false
			g.new_case(3, 10)
			var n = g.w.living_good()[0]
			var seen = g.w.living_good()[1]
			g.w.day = 2
			g.w.phase = C.MORNING
			var card: Dictionary = {"kind": "vigil", "source": "player", "subject": [], "block": seen.home_block, "day": 1, "phase": C.NIGHT, "text": "nobody stirred"} if quiet \
				else {"kind": "sighting", "source": "player", "subject": [seen.id], "block": seen.home_block, "day": 1, "phase": C.NIGHT, "vigil": true, "text": "seen leaving"}
			var num: int = GameBoard.add_card(g, card)
			_texts[num] = card.text
			n.credibility = cred
			var filed: int = _file(g, "evil", seen.id, [num])
			GamePresentation._evaluate_deduction(g, n, g.board[filed - 1], 1.0, false)
			n.credibility = cred
			g._workshop_evaluations.erase(n.id + ":good")
			g.w.defer_beliefs = false
			Mind.refresh_beliefs(g.w, n, " (test)")
			var view: Dictionary = g._workshop_plans.get(n.id + ":good", {}).get("prepared", {}).get("view", {})
			var got: Array = view.get("cards", []).filter(func(c): return str(c.get("source", "")) == "player" and str(c.get("kind", "")) == ("coverage" if quiet else "sighting") and int(c.get("night", -1)) == 1)
			var want: float = W.PLAYER_SIGHTING_BASE + W.PLAYER_SIGHTING_SLOPE * cred
			check(got.size() == 1 and is_equal_approx(float(got[0].get("hearing_weight", 1.0)), want),
				"%s, credibility %.1f: heard at %.2f (%s)" % ["nobody stirred" if quiet else "seen leaving", cred, want, str(got.map(func(c): return c.get("hearing_weight", "in full")))])


## Passed on by another NPC (review of #1249): never above the player's own word, and heard from
## both, the player's own word. The case is filed and relayed the way the game does it.
func _passed_on() -> void:
	for quiet in [true, false]:
		for told in [0.1, 1.0]:
			for direct in ["", "told", "withdrawn"]:   # by the player too; and the case then taken back
				if direct != "" and (told == 1.0 or (direct == "told" and not quiet)):
					continue  # a strong relay can't pull the player's own word down; the sighting repeats the quiet case
				var g = Game.new()
				g.detailed_logging = false
				g.new_case(3, 7)
				var good: Array = g.w.living_good()
				var n = good[0]
				var seen = good[1]
				var teller = good[2]
				g.w.day = 2
				g.w.phase = C.MORNING
				var card: Dictionary = {"kind": "vigil", "source": "player", "subject": [], "block": seen.home_block, "day": 1, "phase": C.NIGHT, "text": "nobody stirred"} if quiet \
					else {"kind": "sighting", "source": "player", "subject": [seen.id], "block": seen.home_block, "day": 1, "phase": C.NIGHT, "vigil": true, "text": "seen leaving"}
				var num: int = GameBoard.add_card(g, card)
				_texts[num] = card.text
				var filed: int = _file(g, "evil", seen.id, [num])
				n.credibility = 0.5
				if direct != "":
					GamePresentation._evaluate_deduction(g, n, g.board[filed - 1], 1.0, false)
				Social._deliver(g.w, teller, n, {"kind": "case", "about": seen.id, "card": g.board[filed - 1], "from": "player", "key": "case:test"})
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
				n.credibility = 0.5
				g._workshop_evaluations.erase(n.id + ":good")
				g.w.defer_beliefs = false
				Mind.refresh_beliefs(g.w, n, " (test)")
				var view: Dictionary = g._workshop_plans.get(n.id + ":good", {}).get("prepared", {}).get("view", {})
				var got: Array = view.get("cards", []).filter(func(c): return str(c.get("source", "")) == "player" and str(c.get("kind", "")) == ("coverage" if quiet else "sighting") and int(c.get("night", -1)) == 1)
				var own: float = W.PLAYER_SIGHTING_BASE + W.PLAYER_SIGHTING_SLOPE * 0.5
				var want: float = own if direct != "" else minf(own, told)
				check(got.size() == 1 and is_equal_approx(float(got[0].get("hearing_weight", 1.0)), want),
					"%s, passed on at %.1f%s: heard at %.2f (%s)" % ["nobody stirred" if quiet else "seen leaving", told, {"": "", "told": " and told by the player too", "withdrawn": " and told by the player, who then took the case back"}[direct], want, str(got.map(func(c): return c.get("hearing_weight", "in full")))])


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
