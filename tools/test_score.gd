## The case's score (game/score.gd) and the sheet that shows it (Michael, Dec 24; docs/design/scoring.md): what earns
## points and what doesn't, that nothing is taken away, that working it out leaves the game alone, where the sheet comes
## in the reveal, and what Past Cases keeps.
##   godot --headless --path . --script res://tools/test_score.gd
extends SceneTree
const Seeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")
const Score = preload("res://game/score.gd")
const DailyGuess = preload("res://ui/daily_guess.gd")
const RevealPlan = preload("res://ui/reveal/reveal_plan.gd")
const Snapshot = preload("res://ui/archive/case_snapshot.gd")
const RevealOverlay = preload("res://ui/reveal/reveal_overlay.gd")
const ArchiveScreen = preload("res://ui/archive/archive_screen.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

## A fresh ten-person deal with two Minions, a Scion not among them (a hanged Demon ends it), nobody Marked or Martyr.
func _deal(scion: bool = false) -> Dictionary:
	return Seeds.search_deal(func(g):
		var w = g.w
		var minions: Array = w.minion_ids.map(func(id): return w.by_id[id])
		if minions.size() != 2 or w.living_with_role("martyr") != null or (w.living_with_role("scion") != null) != scion:
			return {}
		return {"w": w, "minions": minions, "good": w.living_good().filter(func(n): return n.secret_mod == "")}, 10, Seeds.SEEDS_FROM, 200)

func _rows(sheet: Dictionary) -> Dictionary:
	var out := {}
	for group in sheet.groups:
		for r in group.rows:
			out[r.id] = out.get(r.id, 0) + r.points
	return out

func _how(sheet: Dictionary, id: String) -> String:
	for group in sheet.groups:
		for r in group.rows:
			if r.id == id:
				return r.how
	return ""

func _sheet(g) -> Dictionary:
	return Score.build(g, DailyGuess.locked(g), DailyGuess.demon_changes_left(g), DailyGuess.locked_day(g))

func _run() -> void:
	var over = _won()
	_lost()
	_scion()
	_turned()
	_demon_kind()
	if over != null:
		await _screens(over)
	print("Score: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## Returns the finished game, for the screens.
func _won():
	var f: Dictionary = _deal()
	check(not f.is_empty(), "a ten-person deal with two Minions")
	if f.is_empty():
		return null
	var g = f.g
	var w = f.w
	# Day 3 by hand: a Minion hanged on day 2, a good soul killed, then the Demon hanged.
	w.day = 2
	w.phase = C.EVENING
	w.execute(f.minions[0].id, {"by": "player"})
	w.kill(f.good[0].id) if w.has_method("kill") else _bury(f.good[0])
	w.day = 3
	var other: String = f.minions[1].role
	var wrong: String = w.case_script.minions.filter(func(r): return r != other)[0]
	check(DailyGuess.apply(g, [{"id": w.demon_id, "type": w.demon().role}, {"id": f.minions[0].id, "type": f.minions[0].role}, {"id": f.minions[1].id, "type": wrong}]), "the guesses lock")
	w.execute(w.demon_id, {"by": "player"})
	check(w.game_over and w.winner == "good", "hanging the Demon ends it")
	var before: String = JSON.stringify([w.dlog.entries.size(), w.rng.state, g.influence.events.size(), w.npcs.map(func(n): return [n.trust, n.alive])])
	var sheet: Dictionary = _sheet(g)
	check(before == JSON.stringify([w.dlog.entries.size(), w.rng.state, g.influence.events.size(), w.npcs.map(func(n): return [n.trust, n.alive])]), "working out the score leaves the game as it was")
	var got: Dictionary = _rows(sheet)
	var living: int = w.living_good().size()
	check(got.get("demon_hanged", 0) == 100 and got.get("minion_hanged", 0) == 20, "the Demon and one Minion hanged")
	check(got.get("good_alive", 0) == 5 * living and living > 0, "each good soul living")
	check(got.get("named_demon", 0) == 30 and got.get("named_minion", 0) == 15 and got.get("named_evil", 0) == 8, "the Demon named, a Minion named, and another named evil as the wrong kind")
	check(got.get("changes_unused", 0) == 10, "both changes of Demon unused")
	check(not got.has("ward_held") and not got.has("last_day") and not got.has("good_judgement"), "no ward, no last day, and no vote cast to judge")
	check(not sheet.has("missed"), "and nothing says what wasn't earned")
	check(sheet.total == got.values().reduce(func(a, b): return a + b, 0) and sheet.groups.all(func(x): return x.got > 0 and x.rows.all(func(r): return r.points > 0)), "the total is the sum of its rows, and every row adds (%d)" % sheet.total)
	w.ward_saves.append({"target": f.good[1].id, "night": 2})   # as the night records a kill the player's ward stopped
	check(_rows(_sheet(g)).get("ward_held", 0) == 15, "a ward that stopped a kill")
	w.ward_saves.append({"target": f.good[1].id, "night": 3})
	check(_how(_sheet(g), "ward_held") == "It saved %s" % f.good[1].name and _rows(_sheet(g)).get("ward_held", 0) == 30, "two for the same person name them once")
	w.ward_saves.pop_back()
	for n in w.npcs:
		n.talked_day = 1
		g.known_haunts[n.id] = n.haunts.duplicate()
	var kind: Dictionary = _rows(_sheet(g))
	check(kind.get("man_about_town", 0) == 5 and kind.get("lay_of_the_land", 0) == 5, "everyone spoken with, and everyone's haunts known")
	f.good[2].talked_day = -1
	check(not _rows(_sheet(g)).has("man_about_town"), "one person missed: no")
	# Injected ballots: what the town would have voted isn't the point, only which way the player went.
	g.influence.events.append({"kind": "ballot", "data": {"player_yes": true, "evil": true}})
	check(_rows(_sheet(g)).get("good_judgement", 0) == 5, "a vote to hang, and only ever for evil")
	g.influence.events.append({"kind": "ballot", "data": {"player_yes": true, "evil": false}})
	check(not _rows(_sheet(g)).has("good_judgement"), "one vote to hang a good soul: no")
	g.influence.events.resize(g.influence.events.size() - 2)
	for n in w.living():
		n.trust = 0.9
	check(_rows(_sheet(g)).get("well_liked", 0) == 5, "a town that's fond of you")
	g.prediction_spoiled = true
	var spoiled: Dictionary = _rows(_sheet(g))
	check(not spoiled.has("named_demon") and not spoiled.has("changes_unused") and spoiled.has("demon_hanged"), "the hidden grimoire opened: no points for guesses")
	g.prediction_spoiled = false
	return g

func _bury(n) -> void:
	n.alive = false
	n.death_cause = "demon"
	n.death_day = 2

func _lost() -> void:
	var f: Dictionary = _deal()
	if f.is_empty():
		return
	var w = f.w
	w.day = 2
	w.phase = C.EVENING
	w.execute(f.minions[0].id, {"by": "player"})
	DailyGuess.apply(f.g, [{"id": w.demon_id, "type": w.demon().role}, {"id": f.good[0].id, "type": ""}, {"id": "", "type": ""}])
	for n in w.living_good():
		_bury(n)
	w._check_parity()
	check(w.game_over and w.winner == "evil", "a loss")
	var got: Dictionary = _rows(_sheet(f.g))
	check(got.get("named_demon", 0) == 30 and got.get("minion_hanged", 0) == 20, "a loss still scores the Demon named and a Minion hanged")
	check(not got.has("demon_hanged") and not got.has("good_alive") and not got.has("last_day"), "and nothing that needs a win")
	check(not got.has("named_evil") and not got.has("named_minion"), "a good soul named as a Minion earns nothing, and costs nothing")

## A Scion that rose: it was the Minion it was dealt as, and it's the Demon now.
func _scion() -> void:
	var f: Dictionary = _deal(true)
	check(not f.is_empty(), "a deal with a Scion")
	if f.is_empty():
		return
	var w = f.w
	var first: String = w.demon_id
	var sc = w.living_with_role("scion")
	w.day = 2
	w.phase = C.EVENING
	w.execute(first, {"by": "player"})
	check(w.demon_id == sc.id and not w.game_over, "the Scion rises")
	var others: Array = f.minions.filter(func(m): return m.id != sc.id)
	DailyGuess.apply(f.g, [{"id": first, "type": w.by_id[first].role}, {"id": sc.id, "type": "scion"}, {"id": others[0].id, "type": others[0].role}])
	var got: Dictionary = _rows(_sheet(f.g))
	check(got.get("named_demon", 0) == 30 and got.get("named_minion", 0) == 30, "the first Demon still counts as the Demon named, and the Scion as the Minion it was")
	check(not got.has("minion_hanged"), "the first Demon hanged isn't a Minion hanged")
	var step: Dictionary = RevealPlan.step_for(f.g, sc, DailyGuess.verdict(f.g))
	check(step.guess_correct, "and the final screen agrees about the Scion")

## The right Demon, on a script with two kinds: the exact kind, the other kind, and no kind said.
func _demon_kind() -> void:
	var f: Dictionary = _deal()
	var w = f.w
	w.day = 2
	var mine: String = w.demon().role
	var other: String = "breathstealer" if mine != "breathstealer" else "demon"
	w.case_script.demons = [mine, other]   # injected: the deal's own script may hold one kind
	for x in [[mine, "named_demon", 30, true], [other, "named_evil", 8, false], ["", "named_evil", 8, true]]:
		if f.g.has_meta(DailyGuess.META_LOCKED):
			f.g.remove_meta(DailyGuess.META_LOCKED)
		DailyGuess.apply(f.g, [{"id": w.demon_id, "type": x[0]}, {"id": "", "type": ""}, {"id": "", "type": ""}])
		var sheet: Dictionary = _sheet(f.g)
		var step: Dictionary = RevealPlan.step_for(f.g, w.demon(), DailyGuess.verdict(f.g))
		check(_rows(sheet).get(x[1], 0) == x[2] and step.guess_correct == x[3], "the Demon named as %s: %d (%s), and the final screen agrees" % [x[0] if x[0] != "" else "no kind in particular", x[2], _how(sheet, x[1])])

## Turned by the Revenant's curse, or freed of it: what counts is what they were when the guess was locked.
func _turned() -> void:
	var f: Dictionary = _deal()
	var w = f.w
	var soul = f.good[0]
	w.day = 3
	DailyGuess.apply(f.g, [{"id": w.demon_id, "type": w.demon().role}, {"id": soul.id, "type": ""}, {"id": "", "type": ""}])
	# Injected: the curse's own marks, as World._turn and the totem's burning set them. [turned, freed, still turned, evil then]
	for x in [[3, -1, true, false], [2, -1, true, true], [2, 4, false, true], [1, 3, false, false]]:
		soul.turned_day = x[0]
		soul.freed_day = x[1]
		soul.turned = x[2]
		soul.alignment = "evil" if x[2] else "good"
		var named: bool = _rows(_sheet(f.g)).has("named_evil")
		var step: Dictionary = RevealPlan.step_for(f.g, soul, DailyGuess.verdict(f.g))
		check(named == x[3] and step.guess_correct == x[3], "turned on day %d%s, named on day 3: %s, on both screens" % [x[0], ", freed on day %d" % x[1] if x[1] >= 0 else "", "right" if x[3] else "wrong"])

func _enter() -> void:
	for down in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = KEY_ENTER
		ev.physical_keycode = KEY_ENTER
		ev.pressed = down
		root.push_input(ev)
		await process_frame
	await process_frame

func _screens(g) -> void:
	g.state = "over"
	var saved: Dictionary = Snapshot.build(g, DailyGuess.verdict(g), "default")
	var total: int = _sheet(g).total
	check(saved.facts.score == {"total": total, "version": Score.VERSION}, "Past Cases keeps the score and which rules it was scored by")
	var host := Control.new()
	host.size = Vector2(1920, 1080)
	root.add_child(host)
	var v = RevealOverlay.open(host, g, DailyGuess.verdict(g), Callable(), true)
	(v.find_child("Skip", true, false) as Button).pressed.emit()
	await process_frame
	check(v._score_page != null and v._final == null and not v._stage.visible, "Skip goes to the score, not past it")
	check((v.find_child("Total", true, false) as Label).text == str(total), "with the total at once under reduced motion")
	check(not v.find_child("WhyLost", true, false).visible, "and no guess at why a case was lost")
	(v.find_child("OpenGrimoire", true, false) as Button).pressed.emit()
	await process_frame
	check(v._final != null and v._score_page == null, "then the final screen")
	(v._final.find_child("BackToScore", true, false) as Button).pressed.emit()
	await process_frame
	check(v._score_page != null and v._final == null, "and back")
	(v._score_page.find_child("WatchAgain", true, false) as Button).pressed.emit()
	await process_frame
	check(v._stage.visible and v._score_page == null and v.index == 0, "Watch again starts over")
	for i in range(v.plan.steps.size() * 2 + 2):
		if v._stage.visible:
			v.next()
	check(v._score_page != null, "after the last person comes the score")
	# The keyboard goes with the pages: Enter on each one's own button, by real key events.
	await _enter()
	check(v._final != null, "Enter on the score opens the grimoire")
	(v._final.find_child("BackToScore", true, false) as Button).grab_focus()
	await _enter()
	check(v._score_page != null, "Enter on Back to the score goes back")
	(v._score_page.find_child("WatchAgain", true, false) as Button).grab_focus()
	await _enter()
	check(v._stage.visible and v.index == 0, "Enter on Watch again starts over")
	check(root.gui_get_focus_owner() == v._next, "with the keyboard on Next")
	v.card.skip_to_end()   # a card still turning takes the first Enter to land
	await _enter()
	check(v.index == 1, "so the next Enter goes on")
	v.queue_free()
	var kept = RevealOverlay.open_saved(host, saved.reveal, Callable(), true)
	kept.show_score()
	check(kept._score_page != null and (kept.find_child("Total", true, false) as Label).text == str(total), "a saved case shows the score it was saved with")
	kept.queue_free()
	var older: Dictionary = saved.reveal.duplicate(true)
	older.erase("score")
	var old = RevealOverlay.open_saved(host, older, Callable(), true)
	check((old.find_child("Skip", true, false) as Button).text == RevealOverlay.SKIP_NO_SCORE, "a case from before scoring skips to the end")
	old.show_score()
	check(old._final != null and old._score_page == null and old._final.find_child("BackToScore", true, false) == null, "with no score shown")
	old.queue_free()
	var entry := func(facts: Dictionary) -> Control:
		var screen = ArchiveScreen.new()
		var c: Dictionary = facts.duplicate(true)
		c.merge({"id": "x", "played_at": 0, "favorite": false})
		var made: Control = screen._entry(c)
		screen.free()
		return made
	var with: Control = entry.call(saved.facts)
	check(with.find_child("Score", true, false) != null, "its entry in Past Cases shows the score")
	with.free()
	var bare: Dictionary = saved.facts.duplicate(true)
	bare.erase("score")
	var without: Control = entry.call(bare)
	check(without.find_child("Score", true, false) == null, "an older one's shows none")
	without.free()
	host.queue_free()
	await process_frame
