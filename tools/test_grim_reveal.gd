## The grim reveal, stage 1 (ui/reveal/reveal_plan.gd, ui/reveal/reveal_overlay.gd): plays
## passive games to their end and checks the reveal's order (deaths in order, the Demon last,
## a final-three game's last hanging last), its key moments and fakeouts, the verdict (the last
## guesses locked in a daily window, whether the case ended at a meeting or overnight; no
## end-of-game seal, Michael Nov 21), and the overlay's flow.
##   godot --headless --path . --script res://tools/test_grim_reveal.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const RevealPlan = preload("res://ui/reveal/reveal_plan.gd")
const RevealOverlay = preload("res://ui/reveal/reveal_overlay.gd")
const DailyGuess = preload("res://ui/daily_guess.gd")
const C = preload("res://sim/content.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

## A passive game played to its end. At the first meeting the player locks in, in the daily
## window, the true Demon (so the verdict has something right in it) and a good person as a Minion.
func _play(seed_v: int, size: int) -> Game:
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.detailed_logging = false
	g.new_case(seed_v, size)
	var guessed := false
	var guard := 0
	while g.state != "over" and guard < 600:
		guard += 1
		if g.state == "meeting" and not guessed:
			guessed = true
			var demon = g.w.npcs.filter(func(n): return C.is_demon(n.role))[0]
			var good = g.w.living_good()[0]
			var picks: Array = DailyGuess.prefill(g)
			picks[0] = {"id": demon.id, "type": demon.role}
			if picks.size() > 1:
				picks[1] = {"id": good.id, "type": ""}
				g.set_meta("good_pick", good.id)
			DailyGuess.apply(g, picks)
		var cmd: String = "look"
		match g.state:
			"approach": cmd = "decline"
			"day": cmd = "wait"
			"talk": cmd = "bye"
			"meeting": cmd = "done" if g.town_quiet else "wait"
			"nomination": cmd = "vote no" if g.w.meeting.pending.get("proceeded", false) else "hear"
			"night": cmd = "sleep"
		g.command(cmd)
	return g

func _init() -> void:
	await process_frame
	var at_meeting: Game = null
	var overnight: Game = null
	for seed_v in range(1, 40):
		var g = _play(seed_v, 7)
		if not g.w.game_over:
			continue
		# The good soul guessed as a Minion must still be good at the end, or the guess is right
		# after all (a Revenant's curse can turn it) and there's no wrong guess to check.
		if g.has_meta("good_pick") and g.w.by_id[g.get_meta("good_pick")].is_evil():
			continue
		if _ended_at_meeting(g):
			# A game with a good soul who has room for a death line, for _check_martyr (the acting
			# layer, Dec 16, moved which games end at a meeting and how full their souls' lines are).
			if at_meeting == null and not _martyr_candidates(g).is_empty():
				at_meeting = g
		elif overnight == null:
			overnight = g
		if at_meeting != null and overnight != null:
			break
	check(at_meeting != null, "found a passive game that ended at a meeting")
	check(overnight != null, "found a passive game that ended overnight")
	for g in [at_meeting, overnight]:
		if g == null:
			continue
		_check_plan(g)
	if at_meeting != null:
		_check_martyr(at_meeting)
		_check_overlay(at_meeting, DailyGuess.verdict(at_meeting))
		await _check_pending_report(at_meeting)
	if overnight != null:
		check(not RevealPlan.is_final_three(overnight.w), "an ending on a night kill isn't a final-three hanging, even on the hanging's day (Codex on #499)")
		var v: Dictionary = DailyGuess.verdict(overnight)
		check(v.values().any(func(x): return x != "?"), "after an overnight ending, the last locked guesses stand as the verdict")
	print("Grim reveal (stage 1): %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)

func _check_plan(g: Game) -> void:
	var w = g.w
	var verdict: Dictionary = DailyGuess.verdict(g)
	var plan: Dictionary = RevealPlan.build(g, verdict)
	var ids: Array = plan.steps.map(func(s): return s.npc)
	var tag: String = "seed %d" % w.seed_value
	var history: Array = g.influence.events
	check(history[-1].kind == "final" and history[-1].data.cast.size() == w.living().size()
		and history.filter(func(e): return e.kind == "final").size() == 1, "%s: one final living cast after the outcome" % tag)
	check(ids.size() == w.npcs.size() and ids.all(func(id): return ids.count(id) == 1), "%s: everyone is revealed once" % tag)
	var dead_order: Array = []
	for e in w.dlog.entries:
		if e["type"] in ["kill", "execution"] and not (e["target"] in dead_order):
			dead_order.append(e["target"])
	var last: String = RevealPlan.last_hanged(w)
	var final_three: bool = plan.final_three
	if final_three:
		check(ids[-1] == last, "%s: in a final-three game the last hanging is revealed last" % tag)
	else:
		check(C.is_demon(w.by_id[ids[-1]].role), "%s: the Demon is revealed last" % tag)
	var shown_dead: Array = ids.filter(func(id): return id in dead_order and id != last and not C.is_demon(w.by_id[id].role))
	var expect: Array = dead_order.filter(func(id): return id in shown_dead)
	check(shown_dead == expect, "%s: deaths and hangings come in the order they happened" % tag)
	var fakes: Array = []
	for i in range(plan.steps.size()):
		if plan.steps[i].fakeout_role != "":
			fakes.append(i)
	check(fakes.size() <= RevealPlan.FAKE_MAX and not (0 in fakes), "%s: at most two fakeouts, never on the first person (got %s)" % [tag, str(fakes)])
	check(not range(fakes.size() - 1).any(func(k): return fakes[k + 1] == fakes[k] + 1), "%s: never two fakeouts in a row" % tag)
	for i in fakes:
		var n = w.by_id[plan.steps[i].npc]
		check(plan.steps[i].fakeout_role != n.role, "%s: a fakeout lands first on a false role" % tag)
	check(RevealPlan.build(g, verdict).steps.map(func(s): return s.fakeout_role) == plan.steps.map(func(s): return s.fakeout_role),
		"%s: the same case gives the same fakeouts" % tag)
	check(plan.steps.all(func(s): return s.moments.size() <= RevealPlan.MAX_MOMENTS), "%s: at most two key moments a person" % tag)
	var dead_with_moment: bool = plan.steps.all(func(s): return not s.dead or not s.moments.is_empty())
	check(dead_with_moment, "%s: everyone who died has at least one key moment" % tag)
	var demon_step = plan.steps.filter(func(s): return C.is_demon(w.by_id[s.npc].role))[0]
	check(demon_step.get("guess_correct", false) and demon_step.guess == RevealPlan.GUESS_LINE % C.role_name(demon_step.role),
		"%s: the player's right Demon guess shows, marked right (got '%s')" % [tag, demon_step.guess])
	var wrong = plan.steps.filter(func(s): return s.guess != "" and not s.evil)
	check(not wrong.is_empty() and wrong.all(func(s): return not s.get("guess_correct", true)), "%s: a wrong guess is marked wrong" % tag)
	check(plan.steps.all(func(s): return s.align_text == (RevealPlan.ALIGN_EVIL if s.evil else RevealPlan.ALIGN_GOOD)), "%s: each card's alignment text matches" % tag)

## Living good souls (never Marked) with room for a death line, fewest moments first.
func _martyr_candidates(g: Game) -> Array:
	var goods: Array = g.w.npcs.filter(func(x): return not x.is_evil() and x.alive and x.secret_mod != "marked" and RevealPlan.key_moments(g, x).size() < RevealPlan.MAX_MOMENTS)
	goods.sort_custom(func(a, b): return RevealPlan.key_moments(g, a).size() < RevealPlan.key_moments(g, b).size())
	return goods

## Codex on #499: a Martyr who died in another's place isn't reported as hanged.
func _check_martyr(g: Game) -> void:
	# Someone good with room for a death line: at most one key moment of their own while alive
	# (a fixed seed's game moves as beliefs change; Lantern, Nov 21).
	# The fewest moments first, and never a Marked soul (its burden is a moment of its own once
	# it's dead), so the death line has room whatever the deal.
	var goods: Array = _martyr_candidates(g)
	if goods.is_empty():
		goods = g.w.npcs.filter(func(x): return not x.is_evil() and x.secret_mod != "marked")
		goods.sort_custom(func(a, b): return RevealPlan.key_moments(g, a).size() < RevealPlan.key_moments(g, b).size())
	var n = goods[0]
	var keep = [n.alive, n.death_cause, n.death_day]
	n.alive = false
	n.death_cause = "martyr"
	n.death_day = 2
	var ms: Array = RevealPlan.key_moments(g, n)
	# The Martyr takes their place in the death order from the "martyr" entry (actor = the Martyr).
	g.w.dlog.entries.insert(0, {"type": "martyr", "actor": n.id, "target": "", "day": 2, "phase": "", "data": {}, "reason": ""})
	check(RevealPlan.death_sequence(g.w)[0] == n.id, "a Martyr's sacrifice counts in the order of deaths (Codex on #499)")
	g.w.dlog.entries.remove_at(0)
	check(ms.has(RevealPlan.MOMENT_MARTYR % "second day") and not ms.any(func(x): return x.begins_with("Hanged")), "a Martyr's death reads as dying in another's place (got %s)" % str(ms))
	n.alive = keep[0]
	n.death_cause = keep[1]
	n.death_day = keep[2]
	# Codex on #499: a made-up daytime reading (the Augur's, at evening) is dated by day.
	# The soul with the most room for the line once its own made-up readings are set aside: the
	# dating is what's checked, and a Changeling's worn faces and a false claim can fill an evil
	# soul's two (the acting layer, Dec 16, moved which game this is). The log's order is restored.
	var entries: Array = g.w.dlog.entries
	var original: Array = entries.duplicate()
	var fakes: Array = entries.filter(func(e): return e["type"] == "fake_info")
	for e in fakes:
		entries.erase(e)
	var liar = null
	var room: int = 1 << 20
	for x in g.w.npcs:
		var used: int = RevealPlan.key_moments(g, x).size()
		if used < room:
			room = used
			liar = x
	entries.append({"type": "fake_info", "actor": liar.id, "target": "", "day": 2, "phase": "Evening", "data": {}, "reason": ""})
	check(RevealPlan.key_moments(g, liar).has(RevealPlan.MOMENT_FABRICATED % "second day"), "a made-up evening reading is dated by day (got %s)" % str(RevealPlan.key_moments(g, liar)))
	entries.pop_back()
	entries.append({"type": "fake_info", "actor": liar.id, "target": "", "day": 2, "phase": "Night", "data": {}, "reason": ""})
	check(RevealPlan.key_moments(g, liar).has(RevealPlan.MOMENT_FABRICATED % "second night"), "a made-up night reading is dated by night")
	entries.clear()
	entries.append_array(original)
	# Codex on #499: a poisoned reading is matched by its own recorded cause, not by day number,
	# so a daytime gift poisoned the night before reads as poisoned; a Marked misread doesn't.
	var reader = g.w.npcs.filter(func(x): return not x.is_evil() and x.secret_mod == "")[0]
	var mark = [reader.secret_mod, reader.turned_day]
	var kept: Array = entries.filter(func(e): return e["actor"] == reader.id and e["type"] in ["info", "think", "fake_info"] or (e["type"] == "poison" and e["target"] == reader.id))
	for e in kept:
		entries.erase(e)
	entries.append({"type": "poison", "actor": "x", "target": reader.id, "day": 2, "phase": "Night", "data": {}, "reason": ""})
	entries.append({"type": "info", "actor": reader.id, "target": "", "day": 3, "phase": "Morning", "data": {"true": false, "why": "poisoned"}, "reason": ""})
	check(RevealPlan.key_moments(g, reader).has(RevealPlan.MOMENT_POISONED % "third day"), "a poisoned daytime reading reads as poisoned (got %s)" % str(RevealPlan.key_moments(g, reader)))
	entries.pop_back()
	entries.append({"type": "info", "actor": reader.id, "target": "", "day": 2, "phase": "Night", "data": {"true": false, "why": "a Marked soul reads as evil"}, "reason": ""})
	var ms2: Array = RevealPlan.key_moments(g, reader)
	check(not ms2.any(func(x): return x.ends_with("That reading was false.")), "a Marked misread isn't blamed on the poisoning (got %s)" % str(ms2))
	entries.pop_back()
	entries.pop_back()
	entries.append_array(kept)

func _check_overlay(g: Game, verdict: Dictionary) -> void:
	var host = Control.new()
	root.add_child(host)
	var v = RevealOverlay.open(host, g, verdict)
	check(v.get_node_or_null("Stage/Card") != null and v.index == 0, "the overlay opens on the first person's card")
	check(v.get_node("Stage/Lead").text == v.plan.lead.text, "the lead line shows")
	check(v.find_child("TownRow", true, false).get_child_count() == g.w.npcs.size(), "the town row shows every portrait")
	var reveal_portrait: Texture2D = v.card.portrait.texture
	check(reveal_portrait != null and reveal_portrait.get_size() == Vector2(1024, 1536) and reveal_portrait.resource_path.begins_with("res://assets/art/portraits_paper/"), "the reveal uses the full-size papercraft portrait, not the small face stretched")
	# Limner's screenshots: the key moments start below the card's paper sheet, not under it.
	var sheet = v.get_node("Stage/Sheet")
	check(v.get_node("Stage/Moments").anchor_top > sheet.anchor_bottom, "the key moments sit below the paper sheet")
	# The Dec 19 scale pass: Skip is light text on the dark shade (it took the plaque's ink and
	# barely showed), and Next keeps its own height rather than filling the strip.
	var skip_btn: Button = v.find_child("Skip", true, false)
	var next_btn: Button = v.find_child("Next", true, false)
	check(skip_btn.get_theme_color("font_color") == preload("res://ui/theme.gd").color("text"), "Skip to the end is light text on the dark shade")
	check(next_btn.size_flags_vertical == Control.SIZE_SHRINK_CENTER and skip_btn.size_flags_vertical == Control.SIZE_SHRINK_CENTER, "Skip and Next sit centred in the strip at their own height")
	# And a long tooltip measures its wrapped height, so it isn't placed off the window.
	var ftl = preload("res://ui/formatted_text_label.gd").new()
	host.add_child(ftl)
	var long_tip: String = "Burden: something that weighs on a townsperson, on top of their gift. The script lists the possible burdens and how many are in play. A hidden burden's holder doesn't know they carry it."
	var tip = ftl._make_custom_tooltip(long_tip)
	check(tip != null and tip.custom_minimum_size.y > 40.0, "a long tooltip reserves its wrapped height")
	if tip != null:
		tip.free()
	# Codex on #499: a click on the reveal (not a button) reaches the overlay and moves it on.
	var click = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	var was: int = v.index
	v.card.skip_to_end()
	v._gui_input(click)
	check(v.index == was + 1, "a click on the reveal moves on to the next person")
	check(v._stage.mouse_filter == Control.MOUSE_FILTER_PASS and v.card.mouse_filter != Control.MOUSE_FILTER_STOP, "the stage and the card pass clicks up to the overlay")
	var guard := 0
	while v._score_page == null and guard < 100:
		guard += 1
		v.next()
	check(v._score_page != null and not v._stage.visible, "Next through everyone reaches the score")
	(v._score_page.find_child("OpenGrimoire", true, false) as Button).pressed.emit()
	check(v._final != null and not v._stage.visible, "and the score leads to the final screen")
	var grid = v._final.find_child("TruthGrid", true, false)
	check(grid != null and grid.get_child_count() == 5 * (g.w.npcs.size() + 1), "the final screen lists every person's truth")
	var influence = v._final.find_child("YourInfluence", true, false)
	check(influence != null and not influence.rows.is_empty(), "the town tab includes daily influence observations")
	if influence != null:
		var detail = influence.find_child("InfluenceLedger", true, false)
		var more = influence.find_child("InfluenceDetails", true, false)
		check(not detail.visible, "the ledger starts collapsed")
		more.button_pressed = true
		check(detail.visible, "details expand in place")
		influence.buttons[0].pressed.emit()
		check(influence.selected == 0 and "Day 1" in influence.day_detail.text, "select a day on both graphs")
	var score: Array = v.verdict_score()
	check(score[0] >= 1 and score[1] == g.w.npcs.filter(func(n): return n.is_evil()).size(), "the summary counts the evil named rightly (got %s)" % str(score))
	check(v._final.find_child("Every lie", true, false) != null and v._final.find_child("Who told whom what", true, false) != null, "the detail views are tabs on the final screen")
	(v._final.find_child("WatchAgain", true, false) as Button).pressed.emit()
	check(v._stage.visible and v.index == 0, "Watch again starts the reveal over")
	(v.find_child("Skip", true, false) as Button).pressed.emit()
	check(v._score_page != null and v._final == null and not v._stage.visible, "Skip goes straight to the score")
	var reduced = RevealOverlay.open(host, g, verdict, Callable(), true)
	check(reduced.card.reduced_motion, "the reduced-motion setting reaches the card")

## Whether the case ended at a meeting: no kill after the last frozen theory.
func _ended_at_meeting(g) -> bool:
	var last_snap: int = -1
	var entries: Array = g.w.dlog.entries
	for i in range(entries.size()):
		if entries[i]["type"] == "prediction_snapshot":
			last_snap = i
	if last_snap < 0:
		return false
	for i in range(last_snap + 1, entries.size()):
		if entries[i]["type"] == "kill":
			return false
	return true



# Isolate overlay scheduling from solver timing. Two placeholder tasks let the test
# control when the report is ready. test_influence_cases covers the actual worker arithmetic.
class QueuedReport extends "res://game/influence_record.gd":
	func next_comparison() -> Callable:
		var row: Dictionary = pending.back()
		return func(): return row

	func apply_comparison(row: Dictionary) -> void:
		assert(pending.back() == row)
		pending.pop_back()


# Close never waits (Michael, Dec 21). The slow task stands in for a long comparison.
class SlowReport extends QueuedReport:
	func next_comparison() -> Callable:
		var row: Dictionary = pending.back()
		return func():
			OS.delay_msec(600)
			return row


func _check_close(g: Game, host: Control, done) -> void:
	var record := SlowReport.new()
	record.events = done.events
	record.pending = [{"task": 1}, {"task": 2}]
	g.influence = record
	var closed := [0]
	var overlay = RevealOverlay.open(host, g, DailyGuess.verdict(g), func(): closed[0] += 1, true)
	overlay.show_final()
	overlay._process(0.0)
	check(overlay.scoring(), "the reveal says it's still comparing votes")
	var t := Time.get_ticks_msec()
	overlay._final.find_child("Close", true, false).pressed.emit()
	check(Time.get_ticks_msec() - t < 200, "Close returns at once while a comparison runs")
	check(overlay.get_children().all(func(c): return not (c is CanvasItem) or not c.visible), "the reveal is gone from the screen")
	check(overlay.is_inside_tree() and overlay.mouse_filter == Control.MOUSE_FILTER_STOP and closed[0] == 0,
		"clicks are kept from the town until the comparison ends")
	overlay._close()   # a second press changes nothing
	for i in 400:
		await process_frame
		if not is_instance_valid(overlay):
			break
		OS.delay_msec(5)
	check(not is_instance_valid(overlay) and closed[0] == 1, "then it goes, once")
	check(record.pending.size() == 1, "the finished comparison is kept and the rest wait for a reopening")
	record.pending.clear()
	overlay = RevealOverlay.open(host, g, DailyGuess.verdict(g), func(): closed[0] += 1, true)
	overlay.show_final()
	check(not overlay.scoring(), "nothing left to compare")
	overlay._final.find_child("Close", true, false).pressed.emit()
	check(overlay.is_queued_for_deletion() and closed[0] == 2, "with nothing running, Close just closes")


func _check_pending_report(g: Game) -> void:
	await process_frame
	var host := Control.new()
	root.add_child(host)
	var record := QueuedReport.new()
	record.events = g.influence.events
	g.influence = record
	var summary := record.summarize()
	record.pending = [{"task": 1}, {"task": 2}]
	var overlay = RevealOverlay.open(host, g, DailyGuess.verdict(g), Callable(), true)
	overlay.show_final()
	var early = overlay._influence
	check(overlay._final.find_child("TruthGrid", true, false) != null and early != null and early.waiting,
		"immediate skip shows the town, with the influence panel open and waiting on the votes")
	check(record.pending.size() == 2, "opening the panel doesn't finish the queue on the main thread")
	overlay._process(0.0)
	host.remove_child(overlay)
	overlay.free()
	check(record.pending.size() == 1, "closing joins only the running comparison")
	overlay = RevealOverlay.open(host, g, DailyGuess.verdict(g))
	overlay.show_final()
	overlay.start()
	overlay.show_final()
	for i in 120:
		await process_frame
		if not overlay.is_processing():
			break
	check(record.pending.is_empty() and overlay._influence != null and not overlay._influence.waiting
		and overlay._final.is_ancestor_of(overlay._influence),
		"reopening and watching again attach the completed report")
	check(record.summarize() == summary, "watching again preserves the report")
	await _check_close(g, host, record)
	host.queue_free()
