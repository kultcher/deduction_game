## Summarised meeting answers (Michael, Nov 19; capped Dec 6): at most three answers in full, the
## target's included. Everyone else chimes in under one of them, with a small portrait and a
## short agreement line (one point of difference when there is one), at most five and "+N more".
## A full speaker is its group's strongest agreer, and the text log shows the chime-ins as said.
##   godot --headless --path . --script res://tools/test_response_bundles.gd
extends SceneTree

const GameMeeting = preload("res://game/game_meeting.gd")
const GameBoard = preload("res://game/game_board.gd")
const Game = preload("res://game/game.gd")
const Bundles = preload("res://game/response_bundles.gd")
const Stage = preload("res://ui/courtroom_stage.gd")
const C = preload("res://sim/content.gd")

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	call_deferred("_run")

func _e(id: String, agreement: float, stance: String, reply: String, delta: float, trust: float, seat: int, extra: Dictionary = {}) -> Dictionary:
	var line: Dictionary = {"speaker": id, "name": id.capitalize(), "text": "%s says their piece." % id.capitalize(), "statement": "x", "reply_key": reply}
	var e: Dictionary = {"id": id, "name": id.capitalize(), "lines": [line], "facts": [], "agreement": agreement, "stance": stance, "delta": delta, "trust": trust, "seat": seat}
	e.merge(extra, true)
	return e

func _run() -> void:
	check(Bundles.movement_band(0.2) == "rose_lot" and Bundles.movement_band(0.08) == "rose" and Bundles.movement_band(0.0) == "still" and Bundles.movement_band(-0.1) == "fell", "four movement bands")
	var entries: Array = [
		_e("agnes", 0.80, "accept", "present_accept_open", 0.10, 0.5, 0),
		_e("bart", 0.70, "accept", "present_accept_open", 0.09, 0.6, 1),
		_e("constance", 0.75, "accept", "present_accept_open", 0.07, 0.4, 2),
		_e("dorian", 0.20, "reject", "present_unmoved", 0.0, 0.5, 3),
		_e("edda", 0.75, "accept", "present_accept_open", 0.20, 0.5, 4),   # moved a lot: its own bundle
		_e("fenwick", 0.10, "reject", "present_unmoved", 0.0, 0.5, 5),
		_e("greta", 0.5, "partial", "present_partial", 0.02, 0.5, 6, {"facts": [{"kind": "x"}]}),  # a fact: alone
		_e("hollis", 0.0, "reject", "present_false_self", 0.0, 0.5, 7),     # the target: last
	]
	var out: Array = Bundles.arrange(entries, "hollis")
	var rows: Array = out.filter(func(s): return s is Dictionary and s.has("speaker") and not s.get("bundled", false))
	var speakers: Array = rows.map(func(s): return s.speaker)
	check(speakers.size() == 3 and speakers.back() == "hollis", "three answers in full, the target's last (%s)" % str(speakers))
	check(speakers[0] == "agnes" and rows[0].agree.map(func(a): return a.speaker) == ["bart", "constance", "edda", "greta"], "the accepting and partial answers share one speaker, their strongest agreer (%s with %s)" % [speakers[0], str(rows[0].agree.map(func(a): return a.speaker))])
	check(speakers[1] == "dorian" and rows[1].agree.map(func(a): return a.speaker) == ["fenwick"], "the rejecting answers have their own, the strongest agreer among them")
	var chimes: Array = out.filter(func(s): return s is Dictionary and s.get("bundled", false))
	check(chimes.size() == 5 and chimes.all(func(c): return not ("says their piece" in c.text)), "the log keeps each chime-in as said, not the full answer it stands in for")
	var by: Dictionary = {}
	for c in chimes:
		by[c.speaker] = c.text
	check(by["greta"].ends_with(Bundles.TAG_DOUBTS + ".") and not ("," in by["constance"]), "a lower stance adds a doubt; an answer like the speaker's adds nothing (%s / %s)" % [by["greta"], by["constance"]])
	check(rows[0].agree[0].own == by["bart"], "hovering a small portrait shows what they said")
	check(out.any(func(s): return s is Dictionary and s.has("facts") and not s.has("speaker")), "a chime-in's fact still goes on the board")

	# Naming a different suspect: one point of difference, the name.
	var alt: Array = [
		_e("agnes", 0.3, "reject", "present_alt_reject_solo", 0.0, 0.5, 0),
		_e("bart", 0.2, "reject", "present_alt_reject_solo", 0.0, 0.5, 1),
		_e("constance", 0.2, "reject", "present_alt_reject_solo", 0.0, 0.5, 2),
	]
	alt[0].lines[0]["reply_suspects"] = ["dorian"]
	alt[1].lines[0]["reply_suspects"] = ["edda"]
	alt[2].lines[0]["reply_suspects"] = ["dorian"]
	var alt_out: Array = Bundles.arrange(alt, "hollis")
	var alt_chimes: Dictionary = {}
	for c in alt_out.filter(func(s): return s is Dictionary and s.get("bundled", false)):
		alt_chimes[c.speaker] = c.text
	check(alt_chimes.get("bart", "").ends_with("except I think it's Edda.") and not ("," in alt_chimes.get("constance", "x,")), "a different suspect is the point of difference; the same one adds nothing (%s)" % str(alt_chimes))

	# Only suspects count, role by role (Codex on #806): a different Marked person isn't a
	# different suspect, and the same two people with the roles swapped are.
	var roles: Array = [
		_e("agnes", 0.3, "reject", "present_alt_reject", 0.0, 0.5, 0),
		_e("bart", 0.2, "reject", "present_alt_reject", 0.0, 0.5, 1),
		_e("constance", 0.2, "reject", "present_alt_reject", 0.0, 0.5, 2),
	]
	roles[0].lines[0]["reply_suspects"] = ["dorian", "edda"]
	roles[0].lines[0]["reply_named"] = ["dorian", "edda", "fenwick"]
	roles[1].lines[0]["reply_suspects"] = ["dorian", "edda"]
	roles[1].lines[0]["reply_named"] = ["dorian", "edda", "greta"]
	roles[2].lines[0]["reply_suspects"] = ["edda", "dorian"]
	var role_chimes: Dictionary = {}
	for c in Bundles.arrange(roles, "hollis").filter(func(s): return s is Dictionary and s.get("bundled", false)):
		role_chimes[c.speaker] = c.text
	check(not ("," in role_chimes.get("bart", "x,")) and role_chimes.get("constance", "").ends_with("except I think it's Edda."),
		"a different Marked person adds nothing; swapped roles name the other Demon (%s)" % str(role_chimes))

	# With all three stances, accepting and partial answers share a speaker: an accepting one,
	# even when its agreement score is lower (an evil listener's reads 0; Codex on #806).
	var mixed: Array = [
		_e("agnes", 0.9, "partial", "present_partial", 0.1, 0.5, 0),
		_e("bart", 0.0, "accept", "present_accept_open", 0.1, 0.5, 1),
		_e("constance", 0.1, "reject", "present_unmoved", 0.0, 0.5, 2),
		_e("dorian", 0.0, "reject", "present_false_self", 0.0, 0.5, 3),
	]
	var mixed_rows: Array = Bundles.arrange(mixed, "dorian").filter(func(s): return s is Dictionary and s.has("speaker") and not s.get("bundled", false))
	check(mixed_rows[0].speaker == "bart", "the accepting answer speaks for the shared group (%s)" % mixed_rows[0].speaker)

	# At most five small portraits, the rest counted.
	var many: Array = []
	for i in range(8):
		many.append(_e(["agnes", "bart", "constance", "dorian", "edda", "fenwick", "greta", "isolde"][i], 0.8, "accept", "present_accept_open", 0.1, 0.5, i))
	var big: Dictionary = Bundles.arrange(many, "nobody")[0]
	check(Bundles.arrange(many, "nobody").filter(func(s): return s is Dictionary and s.has("speaker") and not s.get("bundled", false)).size() == 1, "one stance, one full answer")
	check(big.agree.size() == 5 and int(big.agree_more) == 2, "five portraits and \"+2 more\" (%d, %d)" % [big.agree.size(), int(big.get("agree_more", 0))])
	check(Bundles.agreement_line("bart", 0) == "Aye." and Bundles.agreement_line("bart", 1) == "Same.", "agreement lines alternate in the speaker's voice")

	# A real meeting: every listener's answer is said once, as a representative, a bundled log
	# line, or alone.
	var g = Game.new()
	g.log_dir = "user://test_logs"
	g.detailed_logging = false
	g.new_case(692, 10)
	if g.state == "approach":
		g.command("decline")
	g.w.day = 2
	g.w.phase = C.EVENING
	g.stream_meeting = false
	GameMeeting._start_meeting(g)
	var t = g.w.living_good()[0]
	var cards: Array = g.board.filter(func(c): return c.get("kind", "") in ["sighting", "info", "claim"]).map(func(c): return int(c.n)).slice(0, 2)
	var ded: int = GameBoard.file_deduction(g, {"type": "evil", "a": t.id}, cards)
	g.command("present %d" % ded)
	var said: Array = g.last_events.filter(func(e): return e.get("k", "") == "speech")
	var ids: Array = said.map(func(e): return e.speaker)
	var living: Array = g.w.living().filter(func(n): return not n.silenced).map(func(n): return n.id)
	var each_once: bool = living.all(func(id): return ids.count(id) >= 1)
	check(g.presented_today and each_once, "every listener's answer is in the log (%d answers for %d listeners)" % [said.size(), living.size()])
	var reps: Array = said.filter(func(e): return not e.get("agree", []).is_empty())
	var agreed: Array = []
	for r in reps:
		agreed.append_array(r.agree.map(func(a): return a.speaker))
	var bundled: Array = said.filter(func(e): return e.get("bundled", false)).map(func(e): return e.speaker)
	agreed.sort()
	bundled.sort()
	var more: int = 0
	for r in reps:
		more += int(r.get("agree_more", 0))
	check(agreed.all(func(id): return bundled.has(id)) and agreed.size() + more == bundled.size(), "those shown agreeing, plus the \"+N more\", are exactly the bundled log lines (%s, +%d)" % [str(agreed), more])
	var full_ids: Array = said.filter(func(e): return not e.get("bundled", false)).map(func(e): return e.speaker)
	var distinct: Array = []
	for id in full_ids:
		if not distinct.has(id):
			distinct.append(id)
	check(distinct.size() <= 3, "at most three answer in full in a real meeting (%s)" % str(distinct))
	check(not bundled.has(t.id), "the target never agrees in a row")
	# An evil listener giving its good self's answer bundles like anyone: speaking alone would
	# single it out (Codex, #373).
	var evil_ids: Array = g.w.living().filter(func(n): return n.is_evil() and not n.silenced).map(func(n): return n.id)
	var evil_in_rows: Array = evil_ids.filter(func(id): return bundled.has(id) or reps.any(func(r): return r.speaker == id))
	check(not evil_ids.is_empty() and not evil_in_rows.is_empty(), "evil listeners answering as their good selves join the bundles (%s of %s)" % [str(evil_in_rows), str(evil_ids)])

	# Named as a suspect by the answer it joins, a chime-in doesn't agree (Greta, playtest 73881).
	var rep: Dictionary = _e("jory", 0.8, "reject", "present_unmoved", 0.0, 0.5, 0)
	rep.lines[0]["reply_suspects"] = ["odette", "greta"]
	var named: String = Bundles.chime(_e("greta", 0.2, "reject", "present_unmoved", 0.0, 0.5, 1), rep, 0)
	check(named == Bundles.CHIME_NAMED, "someone the answer names doesn't say they agree (got %s)" % named)
	check(Bundles.chime(_e("agnes", 0.2, "reject", "present_unmoved", 0.0, 0.5, 2), rep, 0) != Bundles.CHIME_NAMED, "someone else chimes in as usual")

	# The stage: a bundled line isn't brought forward; the row is drawn under the speaker.
	var stage = Stage.new()
	root.add_child(stage)
	stage.push([{"k": "speech", "speaker": "agnes", "name": "Agnes", "text": "I believe it.", "agree": [{"speaker": "bart", "name": "Bart", "text": "Aye.", "own": "Aye."}]},
		{"k": "speech", "speaker": "bart", "name": "Bart", "text": "Aye.", "bundled": true}])
	check(stage.current.get("speaker", "") == "agnes" and stage.waiting() == 0, "the stage brings forward the representative only")
	check(stage.agree_row.visible and stage.agree_row.get_child_count() == 1 and stage.agree_row.get_child(0).tooltip_text == "Bart: Aye.", "and draws who agreed, with what they said on hover")
	stage.queue_free()
	print("Response bundles: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
