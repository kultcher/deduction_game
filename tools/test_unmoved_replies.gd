## A case put again that changes nothing for a listener who agrees with it (playtest 54667, case #157): it says it
## had already come to that, not that the case shifts how it sees them. The approved "present_already" lines.
##   godot --headless --path . --script res://tools/test_unmoved_replies.gd
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Live = preload("res://game/workshop_canvas.gd")
const CanvasTabs = preload("res://workshop/canvas_tabs.gd")
const GamePresentation = preload("res://game/game_presentation.gd")
const Presentations = preload("res://sim/dialogue_presentations.gd")
const Voices = preload("res://sim/dialogue_voices.gd")

var checks := 0
var fails := 0
var g

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day4.town")).g
	_ways()
	_put_again()
	print("Unmoved replies: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## On playtest 84166's Day 4 board: Kiran's Archivist reading argued against Agnes at the meeting, then again when
## she's nominated. Between the two each listener trusts the player a little less, as a day's talk can leave them, so
## the second is judged afresh and not waved off as the same reports.
func _put_again() -> void:
	var view: Dictionary = Live.view(g)
	var reading: Dictionary = view.cards.filter(func(c): return c.source == "kiran" and c.role == "archivist" and c.kind == "report")[0]
	var m = CanvasTabs._model(view, {})
	var root_id: String = m.add_premise("agnes", "evil", Vector2.ZERO)
	var id: String = "e:" + reading.id
	m.nodes[id] = {"id": id, "kind": "evidence", "card": reading.id, "at": [0.0, 0.0], "answers": {}, "reasons": {}, "citations": {}}
	m.connect_cards(id, root_id)
	var number: int = Live.file(g, m.compile(root_id))
	check(number > 0, "the case files")
	var keys: Array = [{}, {}]
	for time in 2:
		for n in g.w.living_good():
			if n.id == "agnes" or number < 1:
				continue
			var from: int = g.w.dlog.entries.size()
			var res: Dictionary = GamePresentation._evaluate_deduction(g, n, g.board[number - 1], [0.7, 0.5][time], true)
			for e in g.w.dlog.entries.slice(from):
				if e.type == "argument_stance" and e.actor == n.id and e.data.stance == "accept" and not res.lines.is_empty():
					keys[time][n.id] = str(e.data.reply_key)
					print("  %d. %s %.3f -> %.3f: %s" % [time + 1, n.id, e.data.belief_before, e.data.belief_after, res.lines[0].text])
			n.trust -= 0.02
	check("present_accept_open" in keys[0].values(), "the first time, it shifts how someone sees her (%s)" % keys[0])
	check(not keys[1].is_empty() and keys[1].values().all(func(k): return k == "present_already"), "the second, those who agree had already come to that (%s)" % keys[1])

## Each way an agreeing answer is put, moved and unmoved.
func _ways() -> void:
	var l = g.w.living_good().filter(func(n): return n.id != "agnes")[0]
	var open: Dictionary = {"agreement": 0.4, "stance": "accept", "path_kind": "reading", "assessment": {"status": "ok"},
		"case_eval": {"consistent": true, "impossible": false, "posterior": 0.5, "movement": [], "rivals": []},
		"reasoning": {"status": "provisional", "considered": ["c1"], "ignored": [], "ignored_lines": [],
			"private_checks": {"fatal": false, "objections": [], "rejected": []}}}
	var clash: Dictionary = open.duplicate(true)
	clash.reasoning.status = "inconsistent"
	var words: Dictionary = Voices.VOICES[l.id]
	for way in [[open, "present_accept_open", "evil", ""], [clash, "present_clashes_moved", "evil", ""], [open, "present_accept_open", "good", ""], [open, "present_accept_no_hang", "evil", "no_hang"]]:
		for unmoved in [false, true]:
			var text: String = str(Presentations.render_workshop_reply(g.w, l, {"type": way[2], "a": "agnes", "at": "Original alignment"}, ["agnes"], way[0],
				{"people": [], "listener": {}}, {"selected": ["c1"]}, "accept", false, true, "canonical", {}, null, way[3], {}, unmoved).text)
			var key: String = "present_already" if unmoved and way[3] == "" else way[1]
			var want: String = str(words[Presentations.clear_key(l.id, key) if way[2] == "good" else key]).replace("{target}", "Agnes")
			check(want in text, "%s, %s, %s: %s" % [way[1], way[2], "unmoved" if unmoved else "moved", text])
