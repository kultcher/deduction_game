## A case put again that changes nothing for a listener who agrees with it (playtest 54667, case #157): it says it
## had already come to that, or had already weighed it all, not that the case shifts how it sees them. Evil says the same.
##   godot --headless --path . --script res://tools/test_unmoved_replies.gd
extends SceneTree
const Frozen = preload("res://tools/fixtures/frozen_town.gd")
const Live = preload("res://game/workshop_canvas.gd")
const CanvasTabs = preload("res://workshop/canvas_tabs.gd")
const GamePresentation = preload("res://game/game_presentation.gd")
const Presentations = preload("res://sim/dialogue_presentations.gd")
const Reply = preload("res://sim/presentation_reply.gd")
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
	g = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day4.town")).g   # `_ways` set suspicions by hand
	_put_again()
	_evil()
	print("Unmoved replies: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## On playtest 84166's Day 4 board: Kiran's Archivist reading argued against Agnes at the meeting, then again when
## she's nominated. Between the two each listener trusts the player a little less, as a day's talk can leave them, so
## the second is judged afresh and not waved off as the same reports.
func _put_again() -> void:
	var number: int = _case(g, "agnes", func(c): return c.source == "kiran" and c.role == "archivist" and c.kind == "report", 1)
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
	var rival: Dictionary = open.duplicate(true)   # "one may still suspect X" (stand-in review of #1542)
	rival.reasoning.status = "rival_found"
	rival.reasoning["rival"] = {"marked": -1, "evil": 0}
	var own: Dictionary = open.duplicate(true)   # "that doesn't square with what I know"
	own.reasoning.merge({"status": "unresolved", "support_exhausted": true, "support_tested": 0}, true)
	l.suspicion = {"kiran": 0.9, "agnes": 0.1}
	# [how the case reads, the claim, its vote, had it settled on this already, the line it gives unmoved]
	for way in [[open, "evil", "", true, "present_already"], [open, "evil", "", false, "present_nothing_new"], [open, "good", "", true, "present_already"],
			[open, "good", "", false, "present_nothing_new"], [open, "evil", "no_hang", false, "present_nothing_new_no_hang"],
			[rival, "evil", "", true, "present_already"], [rival, "evil", "", false, "present_nothing_new"],
			[clash, "evil", "", true, "present_already"], [clash, "evil", "", false, ""], [own, "evil", "", true, ""]]:
		var texts: Array = [false, true].map(func(unmoved): return Presentations.render_workshop_reply(g.w, l, {"type": way[1], "a": "agnes", "at": "Original alignment"}, ["agnes"], way[0],
				{"people": [], "listener": {}}, {"selected": ["c1"]}, "accept", way[3], true, "canonical", {}, null, way[2], {}, unmoved))
		var line: String = str(words[Presentations.clear_key(l.id, way[4]) if way[1] == "good" else way[4]]).replace("{target}", "Agnes") if way[4] != "" else ""
		var moved: Array = ["shifts my read", "changes how"].filter(func(x): return x in str(texts[1].text))
		check((line == "" or line in str(texts[1].text)) and moved.is_empty() and texts[1].text != texts[0].text, "%s, %s, settled %s: %s" % [way[0].reasoning.status, way[1], way[3], texts[1].text])
		check(str(texts[1].get("vote_reply", "")) == way[2], "and how it would vote is still told the same")

## Day 3 of the same playtest: evil Agnes agrees that Edda is evil, which Agnes's good self wouldn't, and is told again.
func _evil() -> void:
	var town = Frozen.thaw(Frozen.load_file("res://tests/fixtures/playtest_84166_day3.town")).g
	var a = town.w.by_id.agnes
	var number: int = _case(town, "edda", func(c): return c.kind in ["report", "sighting"] and "edda" in [c.get("subject", "")] + c.get("subjects", []) + c.get("data", {}).get("pair", []), 2)
	var said: Array = []
	for scale in [0.7, 0.5]:
		for n in town.w.living():   # the whole room hears it, as at a meeting: what the others say bears on Agnes
			if n.id == "edda":
				continue
			var from: int = town.w.dlog.entries.size()
			var res: Dictionary = GamePresentation._evaluate_deduction(town, n, town.board[number - 1], scale, true)
			var stance: Array = town.w.dlog.entries.slice(from).filter(func(e): return e.type == "argument_stance" and e.actor == n.id)
			if n == a:
				said.append([str(stance[-1].data.stance), str(res.lines[0].text)])
			n.trust -= 0.02
			if n.shadow != null:
				n.shadow.trust -= 0.02
	check(a.is_evil() and said.all(func(x): return x[0] == "accept"), "evil Agnes agrees both times")
	var already: String = str(Voices.VOICES.agnes.present_already).replace("{target}", "Edda")
	var nothing: String = str(Voices.VOICES.agnes.present_nothing_new).replace("{target}", "Edda")
	check([already, nothing].any(func(x): return x in said[1][1]) and not [already, nothing].any(func(x): return x in said[0][1]), "and the second time says it moved nothing, in one of the two ways good souls do: %s" % [said])
	# The case changed since: a challenge added makes it another case (stand-in review of #1542).
	var one: Dictionary = town.board[number - 1].workshop_case
	var other: Dictionary = one.duplicate(true)
	other.version += 3
	check(Reply._shape(one) == Reply._shape(other), "an edit taken back leaves it the same case")
	other.reading_challenges[one.cards[0]] = {"mode": "lying", "supports": []}
	check(Reply._shape(one) != Reply._shape(other), "a challenge added since doesn't")

## A case that `who` is evil on the first `count` cards `pick` keeps. Its board number.
func _case(town, who: String, pick: Callable, count: int) -> int:
	var view: Dictionary = Live.view(town)
	var m = CanvasTabs._model(view, {})
	var root_id: String = m.add_premise(who, "evil", Vector2.ZERO)
	for c in view.cards.filter(func(c): return not c.get("testimony_only", false) and not c.get("unweighable", false) and pick.call(c)).slice(0, count):
		var id: String = "e:" + c.id
		m.nodes[id] = {"id": id, "kind": "evidence", "card": c.id, "at": [0.0, 0.0], "answers": {}, "reasons": {}, "citations": {}}
		m.connect_cards(id, root_id)
	return Live.file(town, m.compile(root_id))
