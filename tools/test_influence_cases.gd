## Real cards through the workshop, the listener refresh and a counted vote.
extends SceneTree

const Fixtures = preload("res://tools/fixture_seeds.gd")
const Lift = preload("res://game/case_lift.gd")
const Evidence = preload("res://game/influence_evidence.gd")
const Canvas = preload("res://game/workshop_canvas.gd")
const Model = preload("res://workshop/canvas_model.gd")
const Mind = preload("res://sim/mind.gd")
var failures := 0


func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1


func _script():
	var sc = preload("res://sim/script_def.gd").default_script()
	sc.forced = ["seer"]
	return sc


func _pick(g) -> Dictionary:
	for report in g.board:
		if report.kind != "info" or report.role != "seer" or report.data.get("pair", []).size() != 2:
			continue
		var pair: Array = report.data.pair
		var reading: String = Canvas.Evidence.normalize_card(report).id
		for c in g.board:
			if c.kind != "sighting" or pair[0] not in c.subject or g.w.can_nominate("player", pair[0]) != "":
				continue
			var sighting: String = Canvas.Evidence.normalize_card(c).id
			for n in g.w.living_good():
				if n.id in pair or n.id == report.source or n.role == "martyr":
					continue
				var owners: Dictionary = n.workshop_state.get("owners", {})
				if owners.has(reading) and not owners.has(sighting):
					return {"report": report, "listener": n, "pair": pair, "reading": reading, "sighting": sighting}
	return {}


func _init() -> void:
	# Setup only: six towns were enough until a careful Clerk spoke to its pair before the town (Dec 29).
	var setup := Fixtures.search(1, _pick, 7, Fixtures.SEEDS_FROM, 40, _script)
	if setup.is_empty():
		print("FAIL no listener with a known Seer pair and an unfamiliar sighting")
		quit(1)
		return
	_test_filed(setup)
	_test_badges(setup)
	_test_group(setup)
	# UI commands and reveal jobs run on separate workers. Keep the original
	# synchronous coverage above and exercise that thread boundary as well.
	var play := Thread.new()
	if play.start(_paired_ballots.bind(setup.seed)) != OK:
		check(false, "start paired ballots")
		quit(1)
		return
	var pair: Dictionary = play.wait_to_finish()
	var record = pair.record
	while not record.pending.is_empty():
		var thread := Thread.new()
		if thread.start(record.next_comparison()) != OK:
			check(false, "start delayed worker")
			break
		record.apply_comparison(thread.wait_to_finish())
	check(record.events == pair.expected, "delayed ballot margins and all event rows match exactly")
	check(record.summarize() == pair.summary, "delayed credits and recount match exactly")
	quit(1 if failures else 0)


func _paired_ballots(deal: int) -> Dictionary:
	var original = Fixtures.play_to_meeting(deal, 1, 7, _script())
	var setup := _pick(original)
	setup.g = original
	setup.seed = deal
	_test_filed(setup)
	var expected: Array = setup.g.influence.events.duplicate(true)
	var summary: Dictionary = setup.g.influence.summarize()
	var repeat = Fixtures.play_to_meeting(setup.seed, 1, 7, _script())
	var copy := _pick(repeat)
	copy.g = repeat
	repeat.influence.defer_votes = true
	_test_filed(copy)
	var record = repeat.influence
	check(not record.pending.is_empty(), "exclusive disclosures queue real comparisons")
	check(repeat.w.state_digest() == setup.g.w.state_digest(), "deferring preserves ballot state")
	# Drop all live evaluation references before delayed scoring (Michael, Dec 21).
	repeat.new_case(setup.seed, 7, _script())
	check(repeat.influence.pending.is_empty(), "new case inherits no work")
	return {"expected": expected, "summary": summary, "record": record}


func _test_filed(setup: Dictionary) -> void:
	var g = setup.g
	var target: String = setup.pair[0]
	var n = setup.listener
	var view := Canvas.view(g)
	var model = Model.new(view)
	var root: String = model.selected
	model.nodes[root].conclusion = {"type": "evil", "target": target, "at": view.alignment_epoch}
	for fact in [setup.reading, setup.sighting]:
		model.connect_cards("e:" + fact, root)
	var number := Canvas.file(g, model.compile(root), 0)
	check(number > 0, "file a case citing the report and sighting")
	if number <= 0:
		return
	g.command("nominate %s #%d" % [target, number])
	var events: Array = g.influence.events
	var heard := events.filter(func(e):
		return e.kind == "presentation" and e.data.card == number and e.data.listener == n.id)
	check(heard.size() == 1 and heard[0].data.subject == target and heard[0].data.venue == "nomination"
		and setup.reading in heard[0].data.selected and heard[0].data.newly_endorsed == [setup.sighting],
		"only the unfamiliar sighting is fresh for this listener")
	check(events.any(func(e): return e.kind == "nomination" and e.data.card == number and e.data.nominee == target),
		"nomination identifies the same filed case")
	_check_vote(g, n, target)
	if g.influence.defer_votes:
		return
	var rows: Array = events.filter(func(e): return e.kind == "ballot")
	if rows.size() == 1:
		var row: Dictionary = rows[0].data.comparisons.get(n.id, {})
		var dropped: Array = row.get("removed", [])
		check(setup.reading not in dropped and (setup.sighting in dropped) == (n.workshop_state.owners.get(setup.sighting, []).size() == 1),
			"drop the sighting only while the player remains its sole source")
	var owner := "case:" + str(number)
	var owners: Dictionary = n.workshop_state.owners
	check(owner in owners.get(setup.reading, []) and owners[setup.reading].size() > 1
		and owner in owners.get(setup.sighting, []), "the report retains its independent source alongside the case")


func _check_vote(g, n, target: String) -> void:
	var events: Array = g.influence.events
	check(g.state == "nomination", "nomination accepted")
	if g.state != "nomination":
		return
	g.command("hear")
	g.command("vote no")
	var votes := events.filter(func(e): return e.kind == "ballot")
	check(votes.size() == 1 and votes[0].data.nominee == target, "count the ballot after presentation")
	if votes.size() != 1 or g.influence.defer_votes:
		return
	var b: Dictionary = votes[0].data
	var row: Dictionary = b.comparisons.get(n.id, {})
	check(row.get("known", false) and row.actual == (n.id in b.yes)
		and is_equal_approx(row.actual_margin, b.voter_parts[n.id].margin)
		and row.changed == (row.actual != (row.margin >= 0)),
		"verified comparison for the listener who heard the case")
	var credited: Array = g.influence.summarize().votes.filter(func(v): return v.listener == n.id)
	check(credited.size() == int(row.get("changed", false)), "count a crossing at most once")


## Isolate the nomination memory at the comparison boundary. Use real board
## cards and a deliberately different original grade so a stale badge fails.
func _test_badges(setup: Dictionary) -> void:
	var single := {"key": "nomination:test", "target": setup.pair[0], "day": setup.g.w.day,
		"type": "evil", "cards": [setup.reading]}
	var mixed := single.duplicate(true)
	mixed.cards.append(setup.sighting)
	var expected := Lift.grade_nomination(setup.g, single)
	check(expected.complete and expected.cat != "", "juror can grade the surviving report")
	mixed["lift_cat"] = "weak" if expected.cat == "strong" else "strong"
	var unchanged := {"cards": [setup.reading], "lift_cat": "moderate"}
	var memory := {"nominations": [mixed, unchanged.duplicate(true), {"cards": [setup.sighting]}]}
	var before := Lift._cache.duplicate(true)
	Evidence.trim_nominations(setup.g, memory, [setup.sighting])
	check(memory.nominations.size() == 2 and memory.nominations[1] == unchanged,
		"drop empty nominations and preserve intact badges")
	check(mixed.cards == single.cards and mixed.lift_cat == expected.cat and Lift._cache == before,
		"regrade the surviving grounds without warming the live badge cache")


func _test_group(setup: Dictionary) -> void:
	# Replay the deal so the filed presentation cannot supply either movement.
	var g = Fixtures.play_to_meeting(setup.seed, 1, 7, _script())
	var n = g.w.by_id[setup.listener.id]
	var group: Array = setup.pair.map(func(id): return g.w.by_id[id])
	var before := Mind.suspicion_view(n)
	Mind.hear_group_case(g.w, n, group, g.board[setup.report.n - 1])
	var heard: Array = g.influence.events.filter(func(e): return e.kind == "presentation")
	check(heard.size() == 2, "one direct group presentation records two subjects")
	for id in setup.pair:
		var rows := heard.filter(func(e): return e.data.subject == id and e.data.listener == n.id)
		check(rows.size() == 1 and setup.reading in rows[0].data.selected
			and rows[0].data.before == before.get(id, 0.0) and rows[0].data.after == Mind.susp(n, id),
			"individual movement for " + id)
	# A raw nomination leaves the prior group presentation as the only player case.
	g.command("nominate %s raw" % setup.pair[0])
	_check_vote(g, n, setup.pair[0])
