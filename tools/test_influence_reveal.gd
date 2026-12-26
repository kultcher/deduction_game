## Deterministic presentation fixtures, without a solver or any invented deal.
extends SceneTree

const Report = preload("res://ui/reveal/influence_report.gd")
const PanelUI = preload("res://ui/reveal/influence_panel.gd")
const Record = preload("res://game/influence_record.gd")
var failures := 0


func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1


func _words(node: Node) -> String:
	return "\n".join(node.find_children("*", "Label", true, false).map(func(l): return l.text))


## The panel opens while votes are still being compared (Michael, Dec 21): only the votes and
## the stories wait, and filling them in leaves everything else alone.
func _check_waiting(report: Dictionary) -> void:
	var early := report.duplicate(true)
	early["waiting"] = true
	var panel := PanelUI.new()
	panel.build(early)
	var toggle: Button = panel.find_child("InfluenceDetails", true, false)
	var ledger: Control = panel.find_child("InfluenceLedger", true, false)
	var stories: Control = panel.find_child("InfluenceStories", true, false)
	var said := _words(panel)
	check(PanelUI.WEIGHING in said and PanelUI.WEIGHING_STORIES in said and not (report.stories[0] in said),
		"while waiting, the votes and stories say so and show no result")
	check("1 mind changed" in said and panel.plots.size() == 2 and panel.buttons.size() == 2,
		"what doesn't need the votes is already there")
	check(toggle.disabled and toggle.tooltip_text == PanelUI.WEIGHING_DETAILS and ledger.get_child_count() == 0,
		"the details are greyed, with the reason")
	check(stories.custom_minimum_size.y == PanelUI.STORIES_HELD, "the stories' space is held")
	panel.select_day(0)
	var plots: Array = panel.plots.duplicate()
	panel.fill(report, false)
	said = _words(panel)
	check(not (PanelUI.WEIGHING in said) and report.stories.all(func(s): return s in said) and "1 vote swayed" in said,
		"the finished votes and stories replace the waiting lines")
	check(panel.selected == 0 and panel.plots == plots and stories.custom_minimum_size.y == PanelUI.STORIES_HELD,
		"the chosen day, the charts and the held space stay")
	check(not toggle.disabled and toggle.tooltip_text == preload("res://ui/term_defs.gd").TIPS.reveal_details and ledger.get_child_count() == report.details.size() + 2,
		"the details open up")
	var fresh := PanelUI.new()
	fresh.build(report)
	fresh.select_day(0)
	check(_words(fresh) == said, "a filled panel reads the same as one that never waited")
	fresh.free()
	panel.free()
	var quiet := report.duplicate(true)
	quiet.stories = []
	panel = PanelUI.new()
	panel.build(early)
	panel.fill(quiet, false)
	check(panel.find_child("InfluenceStories", true, false).visible, "with no story to tell, the held space still doesn't collapse")
	panel.free()


func _init() -> void:
	var names := {"d": "Desmond", "m": "Merritt", "a": "Agnes", "b": "Bart"}
	var dawn := {"cast": {"d": {"role": "demon", "evil": true}, "m": {"role": "scion", "evil": true},
		"a": {"role": "seer", "evil": false}, "b": {"role": "warden", "evil": false}},
		"listeners": {
			"a": {"rapport": 0.2, "credibility": 0.4, "suspicion": {"a": 1.0, "b": 0.6, "d": 0.4, "m": 0.2}},
			"b": {"rapport": 0.8, "credibility": 0.6, "suspicion": {"a": 0.3, "d": 0.2, "m": 0.7}}}}
	var log := Record.new()
	var w := {"day": 1}
	log.add(w, "dawn", dawn)
	var early := Report.point(dawn, names)
	check(early.innocent == "b" and early.values.innocent == 0.6, "self-ratings do not pick the leading innocent")
	check(is_equal_approx(early.values.d, 0.3) and is_equal_approx(early.values.m, 0.45)
		and early.values.rapport == 0.5, "separate Demon, Minion and rapport means")
	var known := {"known": true, "changed": true, "actual": true, "without": false, "margin": -0.03, "neutral_margin": -0.01}
	log.add(w, "ballot", {"nominee": "a", "evil": false, "eligible": ["b"], "comparisons": {"b": known},
		"count": 2, "threshold": 2, "player_yes": true})
	log.add(w, "presentation", {"day": 1, "subject": "a", "claim": "evil", "before": 0.3, "after": 0.5,
		"evil": false, "listener": "b", "card": 22, "venue": "meeting", "key": "22"})
	dawn.listeners.b.suspicion.a = 0.8
	log.add(w, "meeting_close", dawn)
	log.resolution(w, "a", {})
	w.day = 2
	dawn.cast.erase("a")
	dawn.listeners.erase("a")
	log.add(w, "dawn", dawn)
	log.add(w, "decline", {"implicit": false})
	log.add(w, "decline", {"implicit": true})
	log.add(w, "answer", {"listener": "b", "moves": []})
	log.add(w, "clemency", {"by": "d", "nominee": "m"})
	dawn.listeners.clear()
	log.add(w, "final", dawn)
	var frozen := [{"day": 1, "guesses": {"d": {"guess": "demon"}}}, {"day": 2, "guesses": {}}]
	var events := log.events.duplicate(true)
	var report := Report.describe(log.events, log.summarize(), names, frozen, "d", [{"night": 1, "target": "b"}])
	check(report.days.size() == 2 and report.days[0].innocent == "a" and report.days[0].samples.dawn.innocent == "b",
		"one point per day retains who led at each phase")
	check(report.days[0].death and report.days[0].public_case and report.days[1].values.is_empty()
		and not report.days[1].samples.dawn.values.has("innocent"), "event marks and missing populations")
	check(report.counts == [0, 1, 0, 0] and report.people == 1 and report.closer == 0,
		"harmful movement and a vote against an innocent count")
	check(report.stories.size() == 3 and "Agnes" in report.stories[0] and "case #22" in report.stories[1],
		"the decisive vote and most persuasive case lead")
	check("ward saved Bart" in str(report.details) and "Clemency" in str(report.details)
		and "1 answered" in report.questions and "1 declined" in report.questions and "1 passed over" in report.questions,
		"ward, Clemency and the three answer outcomes survive the story cap")
	check("let that theory go" in Report.milestone(frozen, "d", names) and Report.milestone([], "d", names) == "",
		"abandoned theory differs from silence")
	check(events == log.events, "display data leaves the record untouched")
	var panel := PanelUI.new()
	panel.build(report)
	panel.select_day(0)
	check("Agnes" in panel.day_detail.text and "Dawn" in panel.buttons[0].tooltip_text,
		"selected day and phase detail are available")
	panel.free()
	_check_waiting(report)
	quit(1 if failures else 0)
