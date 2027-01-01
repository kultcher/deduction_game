## Two clearer replies to a case against someone (Michael, Dec 22): a listener that agrees but still
## wouldn't hang them says so (present_accept_no_hang), and so does one that turns the case down but meant
## to hang them already (present_reject_would_hang). WorkshopPresentation._vote_beside_answer reads the
## vote as a dry run, before and after the case, and changes nothing but the words.
## The deal is a real one found by setup alone; the listener's suspicion is set by hand to put its vote on
## either side of the line.
##   godot --headless --path . --script res://tools/test_case_reply_vote.gd
extends SceneTree

const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const Presentations = preload("res://sim/dialogue_presentations.gd")
const Dialogue = preload("res://sim/dialogue.gd")
const Voices = preload("res://sim/dialogue_voices.gd")
const WP = preload("res://game/workshop_presentation.gd")
const Mind = preload("res://sim/mind.gd")
const Bundles = preload("res://game/response_bundles.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)


func _init() -> void:
	_run()
	print("Case replies and the vote: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _run() -> void:
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var goods: Array = g.w.living_good().filter(func(n): return Dialogue.has_voice(n.id) and n.role != "martyr" and n.secret_mod == "")
		var evils: Array = g.w.living().filter(func(n): return n.is_evil() and Dialogue.has_voice(n.id))
		return {"l": goods[0], "t": goods[1], "o": goods[2], "e": evils[0]} if goods.size() >= 3 and not evils.is_empty() else {}, 10)
	check(not found.is_empty(), "a deal with three ordinary good souls and a voiced evil one (setup only)")
	if found.is_empty():
		return
	var g = found.g
	var w = g.w
	w.day = 3
	var l = found.l
	var t = found.t
	var conc := {"type": "evil", "a": t.id, "at": "Original alignment"}
	var ask := func(n, stance: String, before: bool, c: Dictionary = conc, targets: Array = [t.id]) -> String:
		return WP._vote_beside_answer(g, n, c, targets, stance, before)

	l.suspicion[t.id] = 0.0
	check(not bool(WP._hang_vote(g, l, conc, [t.id]).get("yes", true)), "a listener who thinks well of them wouldn't hang them")
	var rng = w.rng.state
	var log_n: int = w.dlog.entries.size()
	check(ask.call(l, "accept", false) == "no_hang", "it agrees but wouldn't hang them: says so")
	check(ask.call(l, "accept", false, conc, []) == "no_hang", "a filed case (no targets) reads the conclusion's subject")
	check(ask.call(l, "reject", true) == "", "it turns the case down and wouldn't hang them: nothing to add")
	check(ask.call(l, "partial", false) == "", "moved partway: the partial replies already say how it would vote")
	check(ask.call(l, "accept", false, {"type": "good", "a": t.id}) == "", "a case defending them: never")
	check(ask.call(l, "accept", false, conc, [t.id, found.o.id]) == "", "a case about two people: never")
	check(ask.call(l, "accept", false, {"type": "evil", "a": l.id}, [l.id]) == "", "a case about itself: never")
	check(w.rng.state == rng and w.dlog.entries.size() == log_n, "asking leaves the random stream and the log alone")

	l.suspicion[t.id] = 1.0
	check(bool(WP._hang_vote(g, l, conc, [t.id]).get("yes", false)), "a listener sure of them would hang them")
	check(ask.call(l, "reject", true) == "would_hang", "it turns the case down but meant to hang them already: says so")
	check(ask.call(l, "reject", false) == "", "but not if it didn't mean to before the case")
	check(ask.call(l, "accept", true) == "", "it agrees and would hang them: nothing to add")

	# Someone it would sooner hang is on the block: more evidence isn't what's missing.
	l.suspicion[found.o.id] = 1.0
	w.meeting["block"] = found.o.id
	var held: Dictionary = {}
	var alone: bool = false
	for i in range(20, 100, 2):  # a suspicion of the subject that hangs them, but for the block
		l.suspicion[t.id] = i / 100.0
		w.meeting["block"] = ""
		alone = bool(WP._hang_vote(g, l, conc, [t.id]).get("yes", false))
		w.meeting["block"] = found.o.id
		held = WP._hang_vote(g, l, conc, [t.id])
		if alone and not bool(held.get("yes", true)):
			break
	check(alone and not bool(held.get("yes", true)) and held.get("parts", {}).has("prefers_block"), "with someone else on the block it holds back from a hanging it would vote for (%s)" % str(held.get("parts", {})))
	check(ask.call(l, "accept", true) == "", "held back only by the block: never \"not enough to hang them\"")
	w.meeting["block"] = ""

	# Evil speaks as its good self would, and a bare evil mind says neither.
	var e = found.e
	check(ask.call(e, "accept", false) == "" and ask.call(e, "reject", true) == "", "a bare evil mind says neither")
	var cover: Array = []
	Mind.shadow_eval(w, e, func(sh):
		sh.suspicion[t.id] = 0.0
		cover.append(ask.call(sh, "accept", false))
		sh.suspicion[t.id] = 1.0
		cover.append(ask.call(sh, "reject", true)))
	check(cover == ["no_hang", "would_hang"], "through its cover it says what a good soul would: %s" % str(cover))

	_lines(w, l, t, conc)


## The line spoken, in every voice's own words, and never beside a vote clause of its own.
func _lines(w, l, t, conc: Dictionary) -> void:
	var assessment: Dictionary = {"agreement": 0.4, "stance": "accept", "path_kind": "reading", "assessment": {"status": "ok"},
		"case_eval": {"consistent": true, "impossible": false, "posterior": 0.5, "movement": [], "rivals": []},
		"reasoning": {"status": "provisional", "considered": ["c1"], "ignored": [], "ignored_lines": [],
			"private_checks": {"fatal": false, "objections": [], "rejected": []}}}
	for c in [["accept", "no_hang", "present_accept_no_hang"], ["accept", "", "present_accept_open"],
			["reject", "would_hang", "present_reject_would_hang"], ["reject", "", "present_unmoved"]]:
		var r: Dictionary = Presentations.render_workshop_reply(w, l, conc, [t.id], assessment, {"people": [], "listener": {}},
			{"selected": ["c1"]}, c[0], false, false, "canonical", {}, null, c[1])
		var want: String = str(Voices.VOICES[l.id][c[2]]).replace("{target}", t.name)
		check(str(r.get("vote_reply", "")) == c[1], "%s, %s: the short answer is told the same" % [c[0], c[1] if c[1] != "" else "plain"])
		check(str(r.reply_key) == c[2] and want in str(r.text), "%s, %s: %s" % [c[0], c[1] if c[1] != "" else "plain", r.text])
	var solid: Dictionary = assessment.duplicate(true)
	solid.reasoning.status = "entailed_in_attention"
	var rs: Dictionary = Presentations.render_workshop_reply(w, l, conc, [t.id], solid, {"people": [], "listener": {}}, {"selected": ["c1"]}, "accept", false, false, "canonical", {}, null, "no_hang")
	check(str(rs.reply_key) == "present_accept_no_hang" and not "{" in str(rs.text), "a strong case it accepts but won't hang on: %s" % rs.text)
	# Someone who ran out of tries at fitting it all together (Quill's #1313) says how they'd vote too.
	var lost: Dictionary = assessment.duplicate(true)
	lost.reasoning.status = "unresolved"
	for c in [["accept", "no_hang", "present_accept_no_hang"], ["accept", "", "present_accept_open"],
			["reject", "would_hang", "present_reject_would_hang"], ["reject", "", "present_unmoved"]]:
		var rl: Dictionary = Presentations.render_workshop_reply(w, l, conc, [t.id], lost, {"people": [], "listener": {}}, {"selected": ["c1"]}, c[0], false, false, "canonical", {}, null, c[1])
		check(str(rl.reply_key) == c[2], "out of tries, %s, %s: %s" % [c[0], c[1] if c[1] != "" else "plain", rl.text])
	# After another clause it still counts; where the reply keeps other words, it doesn't.
	var circ: Dictionary = assessment.duplicate(true)
	circ.path_kind = "pattern"
	var rc: Dictionary = Presentations.render_workshop_reply(w, l, conc, [t.id], circ, {"people": [], "listener": {}}, {"selected": ["c1"]}, "accept", false, false, "canonical", {}, null, "no_hang")
	check(str(rc.reply_key) == "present_circumstantial_only" and str(rc.get("vote_reply", "")) == "no_hang", "said after \"only circumstantial\": %s" % rc.text)
	var ra: Dictionary = Presentations.render_workshop_reply(w, l, conc, [t.id], assessment, {"people": [], "listener": {}}, {"selected": ["c1"]}, "reject", true, false, "canonical", {}, null, "would_hang")
	check(str(ra.reply_key) == "present_already" and str(ra.get("vote_reply", "")) == "", "someone who believed it already says so instead: %s" % ra.text)
	# A case that clashes with what they know, or with itself, but still moved them: the full reply says it clashes, and the short one that
	# they wouldn't hang them, not plain agreement (playtest 54238: Edda's "That's the size of it", then her vote against hanging Jory).
	for status in ["unresolved", "inconsistent"]:
		var clash: Dictionary = assessment.duplicate(true)
		clash.reasoning.status = status
		clash.reasoning.support_exhausted = true
		clash.reasoning.support_tested = 0
		for vote in ["no_hang", ""]:
			var rk: Dictionary = Presentations.render_workshop_reply(w, l, conc, [t.id], clash, {"people": [], "listener": {}}, {"selected": ["c1"]}, "accept", false, false, "canonical", {}, null, vote)
			check(str(rk.reply_key) == {"unresolved": "present_clashes_own", "inconsistent": "present_conflict_weighing"}[status] and str(rk.get("vote_reply", "")) == vote, "%s, %s: %s" % [status, vote if vote != "" else "plain", rk.text])
			var short: String = Bundles.chime({"id": l.id, "stance": "accept", "vote_reply": str(rk.get("vote_reply", ""))}, 0, t.id)
			check((short == str(Voices.VOICES[l.id]["chime_no_hang"])) == (vote != ""), "and in the strip: %s" % short)
	# A case that tells against itself, naming someone else or nobody: they say how they'd vote last of all, after their reason, and only when they'd still
	# hang its subject (Michael, Dec 27; playtest 76676, Nisha on Constance).
	var against: Dictionary = assessment.duplicate(true)
	against.agreement = -0.5
	against.reasoning.status = "counterexample_found"
	against.reasoning.support_exhausted = true
	var o = w.living().filter(func(x): return not x.id in [l.id, t.id])[0]
	for named in [true, false]:
		against.case_eval.rivals = [{"id": o.id, "shift": 0.4, "posterior": 0.8}] if named else []
		var key: String = "present_points_elsewhere" if named else "present_weighs_against"
		var ending: String = str(Voices.VOICES[l.id]["present_still_would_hang"]).replace("{target}", t.name)
		for vote in ["would_hang", ""]:
			var rn: Dictionary = Presentations.render_workshop_reply(w, l, conc, [t.id], against, {"people": [], "listener": {}}, {"selected": ["c1"]}, "reject", false, false, "canonical", {}, null, vote,
				{"kind": "movement", "cards": [], "up": false})
			var first: String = str(Voices.VOICES[l.id][key]).replace("{target}", t.name).replace("{rival}", o.name)
			check(str(rn.reply_key) == key and first in str(rn.text) and str(rn.text).ends_with(ending) == (vote != "") and (ending in str(rn.text)) == (vote != "") and str(rn.get("vote_reply", "")) == vote,
				"%s, %s: %s" % [key, vote if vote != "" else "plain", rn.text])
