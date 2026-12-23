## Asking someone where they were at a time you spent there with them (Michael, Dec 22; playtest 38229):
## they say so. Asked about people you'd already seen, they name them all the same, with no new card.
##   godot --headless --path . --script res://tools/test_you_were_there.gd
extends SceneTree
const Fixtures = preload("res://tools/fixture_seeds.gd")
const GameBoard = preload("res://game/game_board.gd")
const Mind = preload("res://sim/mind.gd")
const Voices = preload("res://sim/dialogue_voices.gd")
var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _said(r: Dictionary) -> String:
	return " ".join(PackedStringArray(r.lines.map(func(l): return str(l.get("text", "")))))

func _init() -> void:
	# A first morning with someone out somewhere and someone else out on another block.
	var deal: Dictionary = Fixtures.search_deal(func(game) -> Dictionary:
		if game.state == "approach":
			game.command("decline")
		var out: Array = game.w.living().filter(func(n): return not n.at_home() and n.loc != "")
		for a in out:
			for b in out:
				if game.w.loc_block(a.loc) != game.w.loc_block(b.loc):
					return {"there": a, "away": b}
		return {}, 10)
	check(not deal.is_empty(), "a deal with two people out on different blocks")
	if deal.is_empty():
		quit(1)
		return
	var g = deal.g
	var w = g.w
	var there = deal.there
	var away = deal.away
	var place: String = there.loc
	g.command("go " + w.loc_name(place).trim_prefix("the "))
	check(g.loc == place and w.player_visits.get(w.time_key(), []) == [place], "the town remembers where you spent the morning (%s)" % str(w.player_visits))
	g.command("wait")
	check(w.phase == 1, "then it's the afternoon")
	var line: String = Voices.VOICES[there.id]["day_you_were_there"]
	var other: String = Voices.VOICES[away.id]["day_you_were_there"]
	var r: Dictionary = Mind.answer_today(w, there, "morning", w.player_loc, {})
	check(line in _said(r) and w.loc_name(place) in _said(r), "%s was there too, and says so: %s" % [there.name, _said(r)])
	check(_said(r).find(w.loc_name(place)) < _said(r).find(line), "after saying where")
	check(not other in _said(Mind.answer_today(w, away, "morning", w.player_loc, {})), "%s was somewhere else, and doesn't: %s" % [away.name, _said(Mind.answer_today(w, away, "morning", w.player_loc, {}))])
	w.day = 2
	w.phase = 0
	check(line in _said(Mind.answer_today(w, there, "yesterday morning", "", {})), "nor is it forgotten the next day")
	check(not line in _said(Mind.answer_today(w, there, "yesterday", "", {})), "asked about the whole day, they just answer")

	# People you saw for yourself, all of them and then some of them.
	var ids: Array = w.living().filter(func(x): return x != away).map(func(x): return x.id)
	away.traits["discretion"] = 0.0
	away.traits["insight"] = 1.0
	away.beliefs = away.beliefs.filter(func(b): return b["kind"] != "saw")
	for i in 2:
		away.beliefs.append({"kind": "saw", "who": ids[i], "loc": "tavern", "block": "square", "day": 1, "phase": 2, "how": "street"})
	var names: Array = ids.slice(0, 2).map(func(id): return w.by_id[id].name)
	var mine: Array = [GameBoard.add_card(g, {"kind": "sighting", "source": "player", "subject": [ids[0]], "day": 1, "phase": 2, "block": "square", "loc": "tavern", "text": "You saw %s." % names[0]})]
	for want in [1, 0]:
		var seen: Dictionary = GameBoard.seen_pairs(g)
		var ans: Dictionary = Mind.answer_today(w, away, "yesterday evening", "", seen)
		check(names.all(func(nm): return nm in _said(ans)), "both are named, though you'd seen %s: %s" % ["one" if want == 1 else "both", _said(ans)])
		check(ans.facts.filter(func(f): return f.kind == "sighting" and not f.get("self_report", false) and not f.get("silent", false)).size() == want, "with %d new card%s" % [want, "" if want == 1 else "s"])
		mine.append(GameBoard.add_card(g, {"kind": "sighting", "source": "player", "subject": [ids[1]], "day": 1, "phase": 2, "block": "square", "loc": "tavern", "text": "You saw %s." % names[1]}))
	print("You were there: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
