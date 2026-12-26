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
	check(speakers[0] == "agnes" and rows[0].room.people.map(func(a): return a.speaker) == ["bart", "constance", "edda", "greta", "fenwick"], "the accepting and partial answers share one speaker, their strongest agreer, and the room runs from the convinced to the unconvinced (%s with %s)" % [speakers[0], str(rows[0].room.people.map(func(a): return a.speaker))])
	check(speakers[1] == "dorian" and rows[1].get("room_hold", false) and rows[2].get("room_hold", false) and not rows[1].has("room"), "the rejecting answers have their own, and the strip stays up through every full answer")
	var chimes: Array = out.filter(func(s): return s is Dictionary and s.get("bundled", false))
	check(chimes.size() == 5 and chimes.all(func(c): return not ("says their piece" in c.text)), "the log keeps each chime-in as said, not the full answer it stands in for")
	var by: Dictionary = {}
	for c in chimes:
		by[c.speaker] = c.text
	check(by["greta"] == "Maybe. I've questions yet." and not ("," in by["constance"]) and by["fenwick"] == "A pretty tale, and no more!", "a chime-in says where they stand on the case (%s / %s / %s)" % [by["greta"], by["constance"], by["fenwick"]])
	check(rows[0].room.people[0].own == by["bart"], "hovering a small portrait shows what they said")
	check(out.any(func(s): return s is Dictionary and s.has("facts") and not s.has("speaker")), "a chime-in's fact still goes on the board")

	# A listener whose vote the case changed speaks for their group, even over a stronger agreer
	# (Michael, Dec 18): Bart, not Agnes, for the accepting side; Fenwick, not Dorian, for the rest.
	var changed: Array = entries.map(func(e): return e.duplicate(true))
	changed[1]["vote_changed"] = true
	changed[5]["vote_changed"] = true
	var ch_rows: Array = Bundles.arrange(changed, "hollis").filter(func(s): return s is Dictionary and s.has("speaker") and not s.get("bundled", false))
	var ch_speakers: Array = ch_rows.map(func(s): return s.speaker)
	check(ch_speakers.size() == 3 and ch_speakers[0] == "bart" and ch_speakers[1] == "fenwick" and ch_speakers.back() == "hollis", "changed minds speak for their groups (%s)" % str(ch_speakers))
	# With no one changed, the strongest agreer still speaks (unchanged from Dec 6).
	check(speakers[0] == "agnes", "and with no vote changed, the strongest agreer speaks as before")
	# Someone unconvinced says whom they suspect instead, whoever the speaker named (Greta,
	# playtest 73881: named by the speaker she sat under, she'd said she agreed).
	var alt: Array = [
		_e("agnes", 0.3, "reject", "present_alt_reject_solo", 0.0, 0.5, 0),
		_e("bart", 0.2, "reject", "present_alt_reject_solo", 0.0, 0.5, 1),
		_e("constance", 0.2, "reject", "present_alt_reject_solo", 0.0, 0.5, 2),
	]
	alt[0].lines[0]["reply_suspects"] = ["bart"]
	alt[1].lines[0]["reply_suspects"] = ["edda"]
	alt[2].lines[0]["reply_suspects"] = ["hollis"]
	var alt_chimes: Dictionary = {}
	for c in Bundles.arrange(alt, "hollis").filter(func(s): return s is Dictionary and s.get("bundled", false)):
		alt_chimes[c.speaker] = c.text
	check(alt_chimes.get("bart", "") == "Don't see it. I'd say Edda." and alt_chimes.get("constance", "") == "I cannot call that warranted.", "an unconvinced chime-in names another suspect, never the case's target (%s)" % str(alt_chimes))

	# Where they stand comes from what they believe, not only how far the case moved them
	# (playtest 73881: those who already wanted Bart hanged read as rejecting the case).
	var stand: Callable = func(stance, delta, held, holds): return Bundles.room_kind({"stance": stance, "delta": delta, "held": held, "holds": holds})
	check(stand.call("reject", 0.0, true, true) == "already", "unmoved but already believing it: already agreed")
	check(stand.call("accept", 0.0, true, true) == "already" and stand.call("accept", 0.2, false, true) == "convinced", "an accepting answer: already agreed if unmoved, otherwise convinced")
	check(stand.call("partial", 0.03, false, false) == "partly", "moved a little and not yet believing: partly")
	check(stand.call("reject", -0.1, true, true) == "partly", "still believing it but shaken by it: partly")
	check(stand.call("reject", 0.0, false, false) == "unconvinced" and stand.call("reject", -0.1, false, false) == "unconvinced", "unmoved or pushed away, and not believing it: unconvinced")

	# Suspicion only speaks to a claim about alignment, and an evil listener's departure from
	# their good cover stands as said (Codex on #898).
	var WP = preload("res://game/workshop_presentation.gd")
	check(WP.room_standing("evil", 0.5, 0.6) == {"held": true, "holds": true}, "an accusation is held when suspicion is high")
	check(WP.room_standing("good", 0.5, 0.1) == {"held": false, "holds": true}, "a clearing case is held when suspicion is low")
	check(WP.room_standing("notdemon", 0.6, 0.7) == {"held": false, "holds": false}, "suspicion says nothing about 'not the Demon'")
	var masked: Dictionary = WP.room_standing("evil", 0.6, 0.7, true)
	masked["stance"] = "reject"
	masked["delta"] = 0.0
	check(Bundles.room_kind(masked) == "unconvinced", "an evil listener rejecting a case against a teammate reads as rejecting it")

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

	# Everyone has a place in the strip: no cap, and one stance gives one full answer.
	var many: Array = []
	for i in range(8):
		many.append(_e(["agnes", "bart", "constance", "dorian", "edda", "fenwick", "greta", "isolde"][i], 0.8, "accept", "present_accept_open", 0.1, 0.5, i))
	var big: Dictionary = Bundles.arrange(many, "nobody", "The room")[0]
	check(Bundles.arrange(many, "nobody").filter(func(s): return s is Dictionary and s.has("speaker") and not s.get("bundled", false)).size() == 1, "one stance, one full answer")
	check(big.room.people.size() == 7 and big.room.heading == "The room", "the strip has the heading and everyone else (%d)" % big.room.people.size())
	# How they'd vote, when it parts from what they make of the case (Michael, Dec 22).
	var agrees: Dictionary = _e("bart", 0.5, "accept", "Full.", 0.2, 0.5, 1, {"vote_reply": "no_hang"})
	var refuses: Dictionary = _e("odette", 0.5, "reject", "Full.", 0.0, 0.5, 2, {"vote_reply": "would_hang"})
	check(Bundles.chime(agrees, 0) == "Agreed. Wouldn't hang them." and Bundles.room_kind(agrees) == "convinced", "one who agrees but wouldn't hang says both, among the convinced")
	check(Bundles.chime(refuses, 0) == "It seems thin to me. I'd hang them anyway." and Bundles.room_kind(refuses) == "unconvinced", "one who turns it down but would hang says both, among the unconvinced")
	check(Bundles.chime(_e("bart", 0.5, "accept", "Full.", 0.2, 0.5, 1), 0) == "Aye.", "without it, the line is the usual one")
	for v in preload("res://sim/dialogue_voices.gd").VOICES:
		for key in ["chime_no_hang", "chime_would_hang"]:
			check(str(preload("res://sim/dialogue_voices.gd").VOICES[v].get(key, "")).length() in range(12, 48), "%s has a short %s" % [v, key])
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
	var reps: Array = said.filter(func(e): return e.has("room"))
	var bundled: Array = said.filter(func(e): return e.get("bundled", false)).map(func(e): return e.speaker)
	var agreed: Array = reps[0].room.people.map(func(a): return a.speaker) if reps.size() == 1 else []
	agreed.sort()
	bundled.sort()
	check(reps.size() == 1 and agreed == bundled, "one strip, showing exactly the bundled log lines (%s)" % str(agreed))
	check(str(reps[0].room.heading) == "On the claim about %s:" % t.name, "the strip's heading names the case (%s)" % str(reps[0].room.heading))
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

	# The stage: a bundled line isn't brought forward; the strip stays up through the answer to
	# the case and goes with the next thing said.
	var stage = Stage.new()
	root.add_child(stage)
	var people: Array = [{"speaker": "bart", "name": "Bart", "text": "Aye.", "own": "Aye."}]
	stage.push([{"k": "speech", "speaker": "agnes", "name": "Agnes", "text": "I believe it.", "room": {"heading": "On the claim about Howell:", "people": people}},
		{"k": "speech", "speaker": "bart", "name": "Bart", "text": "Aye.", "bundled": true},
		{"k": "speech", "speaker": "hollis", "name": "Howell", "text": "Lies.", "room_hold": true},
		{"k": "speech", "speaker": "dorian", "name": "Desmond", "text": "On to other things."}])
	check(stage.current.get("speaker", "") == "agnes" and stage.waiting() == 2, "the stage brings forward the full answers only")
	check(stage.room_panel.visible and stage.room_row.get_child_count() == 1 and stage.room_row.get_child(0).tooltip_text == "Bart: Aye." and stage.room_heading.text == "On the claim about Howell:", "and draws the room, with what each said on hover")
	check(not stage.bubble.is_ancestor_of(stage.room_panel), "the strip isn't in the speaker's window")
	check(is_equal_approx(stage.room_panel.anchor_left, 0.5) and is_equal_approx(stage.room_panel.anchor_right, 0.5) and stage.room_panel.grow_horizontal == Control.GROW_DIRECTION_BOTH, "the strip is centred and grows both ways")
	stage.room = {"heading": "x", "people": [{"speaker": "bart", "name": "Bart", "text": "Aye."}, {"speaker": "edda", "name": "Edda", "text": "I'm not convinced. I think it's Merritt, as I have said."}]}
	stage._fill_room()
	var widths: Array = stage.room_row.get_children().filter(func(b): return not b.is_queued_for_deletion()).map(func(b): return b.get_child(1).custom_minimum_size.x)
	check(widths.size() == 2 and is_equal_approx(widths[0], widths[1]) and widths[0] >= stage.ROOM_TEXT_FLOOR, "every column in the strip is one width, so the portraits are evenly spaced (%s)" % str(widths))
	# At a larger UI scale the view is narrow (125% and 150%: about 580x530 and 500x386): the strip holds
	# everyone inside it, with every word, and leaves room for the speech (Michael, Dec 22: "check that
	# they fit the strip at every UI scale").
	var holder := Control.new()
	root.add_child(holder)
	stage.reparent(holder)
	stage.votes_for = func() -> String: return "7 to put Lian on the block instead of Constance; 6 to tie (no one will be executed)."
	stage.set_status("Town Speaks")
	var crowd: Array = []
	for c in ["agnes", "bart", "constance", "dorian", "edda", "fenwick", "hollis", "isolde"]:
		# Each person's own longest short answer.
		var longest: String = ""
		var voice: Dictionary = preload("res://sim/dialogue_voices.gd").VOICES[c]
		for k in voice:
			if str(k).begins_with("chime_") and str(voice[k]).replace("{name}", "Constance").length() > longest.length():
				longest = str(voice[k]).replace("{name}", "Constance")
		crowd.append({"speaker": c, "name": c, "text": longest, "own": longest})
	for view in [Vector2(974, 721), Vector2(582, 530), Vector2(500, 386)]:
		holder.size = view
		stage.room = {"heading": "On the claim about Lian:", "people": crowd}
		stage._fill_room()
		for i in 3:
			await process_frame
		var strip: Rect2 = stage.room_panel.get_rect()
		var shown: Array = (stage.room_grid if stage.narrow() else stage.room_row).get_children().filter(func(b): return not b.is_queued_for_deletion())
		var words: Array = shown.map(func(b): return b.get_child(1))
		check(shown.size() == crowd.size() and Rect2(Vector2.ZERO, view).encloses(strip), "at %s everyone's in the strip, inside the view (%s)" % [view, strip])
		check(words.all(func(l): return l.get_visible_line_count() == l.get_line_count()), "with every word")
		var talk: Rect2 = stage.bubble.get_rect()
		check(talk.size.y >= 80.0 and talk.end.y <= strip.position.y and stage.status_pill.get_rect().end.y <= talk.position.y + 1.0, "and the speech has its room between (%s)" % talk)
		check(stage.controls.get_rect().position.y >= talk.end.y - 1.0 and stage.controls.get_children().filter(func(c): return c.visible).all(func(c): return stage.controls.position.y + c.position.y + c.size.y <= strip.position.y + 1.0), "with the buttons on one line under it")
	stage.votes_for = Callable()
	stage.room = stage.current.room
	stage._fill_room()
	stage.advance()
	stage.advance()
	check(stage.current.get("speaker", "") == "hollis" and stage.room_panel.visible, "the strip holds through the next full answer")
	stage.advance()
	stage.advance()
	check(stage.current.get("speaker", "") == "dorian" and not stage.room_panel.visible and is_equal_approx(stage.bubble.anchor_bottom, 0.68), "and goes with the next speaker, the window back in its place")
	stage.queue_free()
	print("Response bundles: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)
