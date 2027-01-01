## What a new player is told once (ui/first_case.gd; Michael, Dec 26): the offer of the tutorial before their first case, then four notes, each at its
## own moment, never in the tutorial, never twice, and never to someone who already has cases in Past Cases.
##   godot --headless --path . --script res://tools/test_first_case.gd
extends SceneTree

const FirstCase = preload("res://ui/first_case.gd")
const GameSettings = preload("res://ui/game_settings.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const WikiPages = preload("res://ui/wiki/wiki_pages.gd")
const DIR := "user://test_first_case"

var checks := 0
var fails := 0
var m
var f

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _initialize() -> void:
	_run.call_deferred()

func _frames(n: int = 4) -> void:
	for i in n:
		await process_frame

func _wipe() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(DIR + "/progress.cfg"))
	f._known.clear()

func _showing() -> String:
	return f._shown if f.panel != null and f.panel.visible else ""

func _case(script, count: int, seed_v: int = 4242) -> void:
	m._on_new_case_start(count, script, seed_v)
	if m.roles_win.visible:
		m.roles_win.hide()
	m._refresh_all()
	await _frames()

## Leaving the tutorial isn't having played it; finishing it, or choosing to skip it, is (Michael, Dec 28).
func _leaving_the_tutorial() -> void:
	check(m.tutorial != null and m.tutorial.active() and not GameSettings.tutorial_seen(), "(setup) partway into a first tutorial")
	m.show_main_menu()
	await _frames()
	check(m.tutorial == null and not GameSettings.tutorial_seen(), "back to the title: it doesn't count as played")
	check(m.title_screen.tutorial_button.text == m.title_screen.TUTORIAL_RECOMMENDED, "the title still recommends it")
	m.title_screen.hide()
	m.start_tutorial()
	await _frames(8)
	m.start_tutorial()
	await _frames(8)
	check(m.tutorial.active() and not GameSettings.tutorial_seen(), "nor does starting it over")
	await _case(ScriptDef.starter_script(), 7)
	check(m.tutorial == null and not GameSettings.tutorial_seen(), "nor does starting a case of their own")
	_wipe()   # as if they'd never answered the offer
	check(m.first_case.offer_tutorial(func(): pass), "so the offer comes up before that first case")
	await _frames()
	m.get_node("TutorialOffer").hide()
	await _frames()
	# Chosen from the narrator's own window.
	m.start_tutorial()
	await _frames(8)
	m.tutorial._acknowledge()
	m.tutorial.panel_skip.pressed.emit()
	await _frames()
	m.tutorial.skip_confirm.find_child("Ok", true, false).pressed.emit()
	await _frames()
	check(GameSettings.tutorial_seen(), "choosing Skip tutorial counts")
	m._end_tutorial()
	GameSettings.set_tutorial_seen(false)
	# Won, then left from the last note without its Continue. The step is jumped to: a whole tutorial is test_tutorial_walkthrough's.
	m.start_tutorial()
	await _frames(8)
	m.tutorial.goto("end")
	m.show_main_menu()
	await _frames()
	check(GameSettings.tutorial_seen(), "and so does winning it, whatever they press next")
	m.start_tutorial()
	await _frames(8)
	m.show_main_menu()
	check(GameSettings.tutorial_seen(), "someone who has played it stays so when they leave a replay")

func _run() -> void:
	GameSettings._test_settings_path = DIR + "/settings.cfg"
	DirAccess.make_dir_recursive_absolute(DIR)
	GameSettings.set_tutorial_seen(false)
	m = load("res://ui/main.tscn").instantiate()
	m.show_script_at_start = false
	m.reduced_motion = true
	root.add_child(m)
	await _frames()
	f = m.first_case
	check(not f.on and f.panel == null, "headless, nothing shows unless a test asks")
	f.path = DIR + "/progress.cfg"
	f.archive_dir = DIR + "/archive"
	f.on = true
	_wipe()

	# Someone with cases behind them has nothing to be told.
	DirAccess.make_dir_recursive_absolute(DIR + "/archive")
	var Archive = preload("res://ui/archive/case_archive.gd")
	var Snapshot = preload("res://ui/archive/case_snapshot.gd")
	Archive.save("old", 1, Snapshot.build(m.g, preload("res://ui/daily_guess.gd").verdict(m.g), "default"), DIR + "/archive")
	check(Archive.list(DIR + "/archive").cases.size() == 1, "(setup) one case in Past Cases")
	check(FirstCase.NOTES.all(f.seen) and f.seen("offer"), "a player with Past Cases gets no notes and no offer")
	_wipe()
	for name in DirAccess.get_files_at(DIR + "/archive"):
		DirAccess.remove_absolute(DIR + "/archive/" + name)
	check(not FirstCase.NOTES.any(f.seen), "a new player is due all four")

	# The offer, before the first case.
	var ncs = m.new_case_screen
	ncs.open(false, false, true)
	ncs.open_page("starter")
	var dealt = m.g
	ncs.start_btn.pressed.emit()
	await _frames()
	var offer = m.get_node_or_null("TutorialOffer")
	check(offer != null and m.g == dealt and ncs.visible, "Start asks first, and starts nothing yet")
	offer.hide()
	await _frames()
	ncs.start_btn.pressed.emit()
	await _frames()
	offer = m.get_node_or_null("TutorialOffer")
	check(offer != null, "closed without an answer, it asks again")
	offer.find_child("StartCase", true, false).pressed.emit()
	await _frames()
	check(m.g != dealt and m.g.w.case_script.is_starter() and not ncs.visible, "\"Start this case\" starts it")
	check(f.seen("offer"), "and isn't asked again")

	# Minions, at the very start. This player never met the Poisoner.
	m._refresh_all()
	await _frames()
	check(_showing() == "minions" and f.minions_text() == FirstCase.MINIONS % [FirstCase.MINIONS_ONE, ""], "the minions note opens the case (%s)" % f.minions_text())
	f._next()
	check(_showing() == "" and f.seen("minions"), "Continue puts it away for good")
	await _case(ScriptDef.starter_script(), 7)
	check(_showing() == "", "and it isn't in the next case")

	# Its other forms.
	f.met_poisoner()
	check(f.minions_text() == FirstCase.MINIONS_STARTER, "Lesser Evils after the tutorial: Michael's own words")
	await _case(ScriptDef.default_script(), 10)
	check(f.minions_text() == FirstCase.MINIONS % [FirstCase.MINIONS_MORE % 2, FirstCase.MINIONS_MET], "two Minions in play, one maybe the Poisoner (%s)" % f.minions_text())
	var one = ScriptDef.default_script()
	one.minions = ["poisoner"]
	m.g.w.case_script = one
	check(f.minions_text() == "", "one kind of Minion: no note")

	# Traces, on the first morning after a murder. Setup only: a deal whose Demon isn't kept from its first kill.
	var dead := false
	for seed_v in range(4242, 4262):
		await _case(ScriptDef.starter_script(), 7, seed_v)
		var g = m.g
		for i in 40:
			if g.w.day >= 2 and g.state == "day":
				break
			if _showing() == "traces":
				check(false, "no traces note before a murder (day %d, %s)" % [g.w.day, g.state])
			if g.state == "meeting":   # the town has its say first; then the meeting can close
				g.command("wait")
				while g.meeting_streaming():
					g.testimony_step()
			g.command({"approach": "decline", "talk": "bye", "meeting": "done", "nomination": "vote no", "night": "sleep"}.get(g.state, "wait"))
			while g.meeting_streaming():
				g.testimony_step()
			f.check()
		dead = g.w.day == 2 and g.w.npcs.any(func(n): return n.death_cause == "demon")
		if dead:
			break
		check(_showing() != "traces", "a first night with nobody killed brings no traces note (case %d)" % seed_v)
	check(dead, "(setup) someone was killed on the first night (%d)" % m._case_seed)
	f.clear()
	m.pacing_open = true
	f.check()
	check(_showing() == "", "it waits for the cutscene")
	m.pacing_open = false
	await _frames()
	check(_showing() == "traces", "then the traces note comes up")
	var pages = WikiPages.new([], false)
	for words in [FirstCase.TRACES, FirstCase.BURDENS, FirstCase.MINIONS_STARTER]:
		for link in RegEx.create_from_string("\\]\\(([^)]+)\\)").search_all(words):
			check(not pages.page(link.get_string(1)).is_empty(), "%s is a page of the Diabologue" % link.get_string(1))
	check(not "[" in f._text.get_parsed_text() and "Trace" in f._text.get_parsed_text(), "its links read as words (%s)" % f._text.get_parsed_text())
	f._next()

	# Burdens: only what the player has heard. A claim is told to one person first, so it's set as Burdens.claim would leave it.
	var w = m.g.w
	var who = w.living_good()[0]
	w.burden_claims["marked"] = [who.id]
	f.check()
	check(_showing() == "", "a burden claimed to someone else says nothing to the player")
	w.burden_claims["marked:public"] = [who.id]
	f.check()
	check(_showing() == "burdens", "claimed before the town, its note comes up")
	f._next()

	# The first daily guess.
	m.daily_guess_open = false
	m.daily_guess_off_for = null
	m.open_daily_guess(Callable())
	await _frames()
	check(m.has_node("DailyGuess") and _showing() == "guess", "the guess note comes with the first guess")
	m.get_node("DailyGuess")._finish(false)
	await _frames()
	check(_showing() == "" and f.seen("guess"), "and goes with it")

	# Again, from Settings; and never in the tutorial.
	f.show_again()
	check(not FirstCase.NOTES.any(f.seen) and f.seen("offer"), "Settings brings the four back, not the offer")
	m.start_tutorial()
	await _frames(8)
	f.check()
	check(_showing() == "" and f.queue.is_empty(), "the tutorial has its own window: none of these")
	await _leaving_the_tutorial()
	print("First case: %d checks, %d failures" % [checks, fails])
	for file in ["progress.cfg", "settings.cfg"]:
		DirAccess.remove_absolute(DIR + "/" + file)
	DirAccess.remove_absolute(DIR + "/archive")
	DirAccess.remove_absolute(DIR)
	GameSettings._test_settings_path = ""
	quit(1 if fails else 0)
