## The case archive's storage (ui/archive/, Michael, Dec 23): a finished case is saved as plain data and
## its grim reveal opens again from the file, the same, with no game; its facts match the game; damaged
## and newer files cost only themselves; and the tutorial's case isn't kept.
##   godot --headless --path . --script res://tools/test_case_archive.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const Archive = preload("res://ui/archive/case_archive.gd")
const Snapshot = preload("res://ui/archive/case_snapshot.gd")
const LogImport = preload("res://ui/archive/log_import.gd")
const LOGS := "user://test_case_archive_logs"
const RevealOverlay = preload("res://ui/reveal/reveal_overlay.gd")
const DailyGuess = preload("res://ui/daily_guess.gd")
const C = preload("res://sim/content.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const DIR := "user://test_case_archive"
const NOTES := "Edda was \"home\".\nSo was I."

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

## One vote's comparison put back in the queue with its answer held, as if the case had only just ended.
## A game with no case from the player leaves none waiting, and what's under test is when the entry is
## saved, not the scoring (test_influence_cases covers that).
class Waiting extends "res://game/influence_record.gd":
	var answer: Dictionary = {}
	func _init(from) -> void:
		events = from.events
		for i in events.size():
			if events[i].kind == "ballot" and not events[i].data.comparisons.is_empty() and pending.is_empty():
				var who: String = events[i].data.comparisons.keys()[0]
				answer = events[i].data.comparisons[who]
				events[i].data.comparisons[who] = {"known": false}
				pending.append({"index": i, "job": {"voter": {"id": who}}})
	func next_comparison() -> Callable:
		return func(): return answer

## A comparison that takes a moment, so the reveal can be closed while it runs.
class Slow extends "res://game/influence_record.gd":
	func next_comparison() -> Callable:
		return func():
			OS.delay_msec(200)
			return {}
	func apply_comparison(_row: Dictionary) -> void:
		pending.pop_back()

func _init() -> void:
	_run.call_deferred()

func _step(g) -> String:
	match g.state:
		"approach": return "decline"
		"day": return "wait"
		"talk": return "bye"
		"meeting": return "done" if g.town_quiet else "wait"
		"nomination": return "vote yes" if g.w.meeting.pending.get("proceeded", false) else "hear"
		"night": return "lookout docks" if g.w.player_vigil == "" else "sleep"
	return "look"

## A game played with one guess locked in, the true Demon, to the morning after someone has died and the
## town has voted, and then run out of time there: a whole game takes twice as long, and the entry only
## needs a real one's records.
func _play(g) -> void:
	var guessed := false
	g.command("talk " + g.w.npcs[0].name)   # someone played it: a log where nobody is ever spoken to is a test's
	for i in 900:
		if g.state == "over":
			return
		if g.state == "day" and g.w.day >= 2 and g.w.living().size() < g.w.npcs.size() and g.influence.events.any(func(e): return e.kind == "ballot"):
			g.w._finish("evil", "Time ran out: the Demon survived %d days." % g.w.day)
		if g.state == "meeting" and not guessed:
			guessed = true
			var picks: Array = DailyGuess.prefill(g)
			picks[0] = {"id": g.w.demon_id, "type": g.w.by_id[g.w.demon_id].role}
			DailyGuess.apply(g, picks)
		var was: Array = [g.state, g.w.day, g.w.phase]
		g.command(_step(g))
		if g.state == "night" and was == [g.state, g.w.day, g.w.phase]:
			g.command("sleep")

func _clear() -> void:
	for f in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(DIR + "/" + f))

## Every word on the reveal's final screen, in order.
func _words(v) -> Array:
	var out: Array = []
	for n in v._final.find_children("*", "", true, false):
		if n is Label or n is TextEdit or n is Button:
			out.append(n.text)
	return out

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	_clear()
	var g = Game.new()
	g.log_dir = LOGS
	g.detailed_logging = false
	g.good_lies = true   # so the entry and the log have the "Good townsfolk may lie" switch to keep. Evil may take a claim back
	g.new_case(3, 7)
	_play(g)
	check(g.state == "over", "the case played to its end")
	g.case_notes = NOTES
	g.influence = Waiting.new(g.influence)
	var pending: int = g.influence.pending.size()
	check(pending == 1, "a vote is still waiting to be weighed")
	var verdict: Dictionary = DailyGuess.verdict(g)
	var when := 1798000000
	var id: String = Archive.new_id("case_3_7_x", when)
	check(Archive.save(id, when, Snapshot.build(g, verdict, "default"), DIR), "the case saves")
	check(g.influence.pending.size() == pending, "saving weighs no votes itself")
	var early: Dictionary = Archive.list(DIR).cases[0]
	check(early.influence.unfinished and not Archive.reveal(id, DIR).report.waiting, "an entry saved early is whole, and never says it's still waiting")
	g.influence.summarize()
	check(Archive.save(id, when, Snapshot.build(g, verdict, "default"), DIR), "and saves again once the votes are weighed")
	var listed: Dictionary = Archive.list(DIR)
	check(listed.cases.size() == 1 and listed.damaged == 0 and not listed.cases[0].influence.unfinished, "as the same entry, now finished")
	_check_facts(g, listed.cases[0])
	_check_log(g, listed.cases[0])
	await _check_reveal(g, verdict, id)
	await _check_star(id)
	_check_files(id)
	_check_turned()
	await _check_screen()
	_clear()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(DIR))
	print("Case archive: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _check_facts(g, f: Dictionary) -> void:
	var w = g.w
	check(typeof(f.seed) == TYPE_INT and f.seed == 3 and f.population == 7 and f.storyteller == w.storyteller_setting, "seed, population and Storyteller setting")
	check(f.good_lies == true, "whether good people could lie")
	check(f.won == (w.winner == "good") and f.day == w.day and f.ending == w.end_reason, "won or lost, how and on which day")
	check(f.good_alive == w.living_good().size() and f.good_alive + f.evil_alive == w.living().size(), "how many of each side were left")
	check(f.people.size() == 7 and f.people.all(func(p): return p.role == w.by_id[p.id].role and p.evil == w.by_id[p.id].is_evil() and p.alive == w.by_id[p.id].alive), "everyone's true role")
	check(f.people.map(func(p): return p.lies).reduce(func(a, b): return a + b, 0) == g.case_summary.lies_told and g.case_summary.lies_told > 0, "every lie is counted against whoever told it (%d)" % g.case_summary.lies_told)
	check(f.notes == NOTES, "the player's notes come with it")
	check(f.bluffs.map(func(b): return b.role) == w.bluffs, "the Demon's bluffs")
	for b in f.bluffs:
		check(b.used_by.all(func(who): return w.by_id[who].is_evil() and (w.by_id[who].claimed_role == b.role or w.public_claims.any(func(pc): return pc.who == who and pc.role == b.role))), "%s: only evil who claimed it used it" % b.role)
	var script = preload("res://sim/script_def.gd").from_dict(f.script)
	check(script.to_dict() == w.case_script.to_dict(), "the script itself comes back")
	var ballots: Array = g.influence.events.filter(func(e): return e.kind == "ballot")
	check(not ballots.is_empty() and f.votes.values().reduce(func(a, b): return a + b, 0) == ballots.size(), "every vote is counted once (%s)" % f.votes)
	var seen: int = w.dlog.entries.filter(func(e): return e.type == "player_vigil" and (w.first_demon_id in e.data.seen or w.demon_id in e.data.seen)).size()
	check(f.demon_lookouts <= seen, "lookouts that saw the Demon (%d)" % f.demon_lookouts)

## The same case read back from its log: everything the log holds matches what the archive saved itself.
func _check_log(g, own: Dictionary) -> void:
	var file: String = str(g.log_paths[0]).get_file()
	var read: Dictionary = LogImport.read(LOGS + "/" + file, DIR + "_none")
	check(not read.is_empty() and read.source == "log", "a finished case's log is read")
	if read.is_empty():
		return
	for key in ["case_key", "seed", "population", "storyteller", "good_lies", "script_kind", "script", "won", "day", "ending", "good_alive", "good_total", "evil_alive", "evil_total",
			"demon", "first_demon", "nominations", "votes", "demon_lookouts", "identified", "spoiled"]:
		check(Snapshot.plain(read[key]) == own[key], "from its log: %s (%s, saved as %s)" % [key, str(read[key]).left(60), str(own[key]).left(60)])
	for key in ["name", "role", "role_text", "evil", "alive", "burden", "death_cause", "death_day", "lies"]:
		check(read.people.map(func(p): return p[key]) == own.people.map(func(p): return p[key]), "from its log: everyone's %s" % key)
	check(read.bluffs == own.bluffs, "from its log: the Demon's bluffs, and who used them (%s, saved as %s)" % [str(read.bluffs), str(own.bluffs)])
	# Injected: a line saying one of evil had given up a bluff they never used, so the check doesn't hang on what this case happens to hold.
	var liar: String = own.people.filter(func(p): return p.evil)[0].id
	var unused: Array = own.bluffs.filter(func(b): return not liar in b.used_by)
	check(not unused.is_empty(), "a bluff they never used (setup only)")
	if not unused.is_empty():
		var gave_up := FileAccess.open(LOGS + "/gave_up.jsonl", FileAccess.WRITE)
		gave_up.store_string(FileAccess.get_file_as_string(LOGS + "/" + file).strip_edges() + "\n" + JSON.stringify({"actor": liar, "data": {"was": unused[0].role}, "day": 1, "phase": 1, "target": "", "type": "claim_withdrawn"}) + "\n")
		gave_up.close()
		check(LogImport.read(LOGS + "/gave_up.jsonl").get("bluffs", []).any(func(b): return b.role == unused[0].role and liar in b.used_by), "a bluff its teller took back still counts as used")
		DirAccess.remove_absolute(ProjectSettings.globalize_path(LOGS + "/gave_up.jsonl"))
	var elsewhere: String = DIR + "_import"
	check(LogImport.unread(elsewhere, LOGS).has(file) and not LogImport.take(file, [own], elsewhere, LOGS), "a case the archive kept itself isn't taken again from its log")
	# A later attempt at the same case, kept by the archive, is no reason to skip an earlier one's log.
	for change in [{"day": own.day + 1}, {"won": not own.won}, {"votes": own.votes.merged({"hang_good": own.votes.hang_good + 1}, true)}]:
		check(not LogImport.same_attempt(own.merged(change, true), read), "nor is another attempt taken for it (%s)" % [change.keys()[0]])
	var later: Dictionary = own.duplicate(true)
	later.people[0].death_day = int(later.people[0].death_day) + 1
	check(LogImport.take(file, [later], elsewhere, LOGS, DIR + "_none") and Archive.list(elsewhere).cases.size() == 1, "an earlier attempt's log is still taken when the archive kept a later one")
	check(LogImport.take(file, [], elsewhere, LOGS, DIR + "_none") and Archive.list(elsewhere).cases.size() == 1, "one it doesn't have is")
	LogImport.mark([file], elsewhere, LOGS)
	check(not LogImport.unread(elsewhere, LOGS).has(file) and Archive.list(elsewhere).damaged == 0, "and its log isn't read twice")
	# The tutorial's case and an unfinished one, by their logs.
	var lines: PackedStringArray = FileAccess.get_file_as_string(LOGS + "/" + file).split("\n", false)
	for pair in [["tutorial", Array(lines) + ["{\"type\":\"scripted_case\",\"data\":{}}"]], ["unfinished", Array(lines).filter(func(l): return not l.contains("\"type\":\"game_over\""))],
			["a test's", Array(lines).filter(func(l): return not l.contains("\"type\":\"player_command\""))], ["damaged", ["{\"type\":", "nonsense"]]]:
		var f := FileAccess.open(LOGS + "/odd.jsonl", FileAccess.WRITE)
		f.store_string("\n".join(PackedStringArray(pair[1])))
		f.close()
		check(LogImport.read(LOGS + "/odd.jsonl").is_empty(), "%s log isn't taken" % pair[0])
	for folder in [LOGS, elsewhere]:
		for f in DirAccess.get_files_at(folder):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(folder + "/" + f))
		DirAccess.remove_absolute(ProjectSettings.globalize_path(folder))

## A good soul who lived through a vote and was later turned (Steward, Dec 28, A3): the saved entry counts the vote by the side they
## were on, the log's by the side they ended on. It's still one game. Injected: the turn itself, by the curse's own function, on a
## town with a Revenant dealt; a whole game that happened to curse the right soul would be a search for the outcome.
func _check_turned() -> void:
	var found: Dictionary = FixtureSeeds.search_deal(func(d): return {"ok": true} if d.w.npcs.any(func(n): return n.role == "revenant") else {}, 7, FixtureSeeds.SEEDS_FROM, FixtureSeeds.SEEDS_COUNT, ScriptDef.starter_script)
	check(not found.is_empty(), "a town with a Revenant (setup only)")
	if found.is_empty():
		return
	var g = Game.new()
	g.log_dir = LOGS
	g.detailed_logging = false
	g.new_case(int(found.seed), 7, ScriptDef.starter_script())
	g.command("talk " + g.w.npcs[0].name)
	var v = null
	for i in 900:
		if g.state == "over":
			break
		if g.state == "day" and v == null:
			var voted: Array = g.influence.events.filter(func(e): return e.kind == "ballot" and not e.data.evil and g.w.by_id[e.data.nominee].alive)
			if not voted.is_empty():
				v = g.w.by_id[voted[0].data.nominee]
				g.w.turn_evil(v, "voted to hang the Revenant")
				g.w._finish("evil", "Time ran out: the Demon survived %d days." % g.w.day)
		if g.state == "meeting" and not ("player" in g.w.meeting.nominators):
			g.command("nominate %s raw" % g.w.living_good()[0].name)
			continue
		g.command("vote no" if g.state == "nomination" and g.w.meeting.pending.get("proceeded", false) else _step(g))
	check(v != null and v.is_evil() and g.state == "over", "someone good lived through a vote, then turned (setup only)")
	if v == null or g.state != "over":
		return
	var id: String = Archive.new_id("turned", 1798000000)
	Archive.save(id, 1798000000, Snapshot.build(g, DailyGuess.verdict(g), "custom"), DIR)
	var own: Dictionary = Archive.list(DIR).cases[0]
	var file: String = str(g.log_paths[0]).get_file()
	var read: Dictionary = LogImport.read(LOGS + "/" + file, DIR + "_none")
	check(not read.is_empty() and Snapshot.plain(read.votes) != own.votes, "its log counts that vote by the side they ended on (%s, saved as %s)" % [read.get("votes"), own.votes])
	check(not LogImport.take(file, [own], DIR, LOGS, DIR + "_none") and Archive.list(DIR).cases.size() == 1, "and the game still isn't listed twice")
	# Players may already have the double: it's put there as the older build did.
	Archive.save("log-double", 1798000001, {"facts": read, "reveal": {}}, DIR)
	var both: Array = Archive.list(DIR).cases
	check(both.size() == 2 and LogImport.without_doubles(both).map(func(c): return c.id) == [id], "a double already there isn't shown or counted")
	check(FileAccess.file_exists(DIR + "/log-double" + Archive.ENDING), "but its file is left alone")
	Archive.set_favorite("log-double", true, DIR)
	check(LogImport.without_doubles(Archive.list(DIR).cases).size() == 2, "and one the player starred still shows")
	var alone: Array = Archive.list(DIR).cases.filter(func(c): return c.id == "log-double")
	check(LogImport.without_doubles(alone).size() == 1, "as does a log's entry with no other")
	_clear()
	for f in DirAccess.get_files_at(LOGS):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(LOGS + "/" + f))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(LOGS))

func _check_reveal(g, verdict: Dictionary, id: String) -> void:
	var host := Control.new()
	root.add_child(host)
	var live = RevealOverlay.open(host, g, verdict, Callable(), true)
	live.show_final()
	var words: Array = _words(live)
	var steps: Array = Snapshot.plain(live.plan.steps)
	var score: Array = live.verdict_score()
	host.remove_child(live)
	live.free()
	var closed := [0]
	var v = RevealOverlay.open_saved(host, Archive.reveal(id, DIR), func(): closed[0] += 1, true)
	check(v.g == null and not v.scoring(), "the saved reveal has no game, and nothing to weigh")
	check(v.plan.steps == steps, "the saved reveal turns over the same people, in the same order, with the same lines")
	for i in steps.size():
		check(v.index == i and v._moments.text == "\n".join(PackedStringArray(steps[i].moments)), "%s's card plays" % steps[i].name)
		v.card.skip_to_end()
		v.next()
	check(v._score_page != null, "then the score it was saved with")
	v._score_page.find_child("OpenGrimoire", true, false).pressed.emit()
	check(v._final != null and _words(v) == words, "its final screen says every word the first one did")
	check(v.verdict_score() == score, "and scores the guesses the same")
	v._final.find_child("WatchAgain", true, false).pressed.emit()
	check(v._final == null and v.index == 0, "Watch again starts it over")
	v.show_final()
	v._final.find_child("Close", true, false).pressed.emit()
	check(closed[0] == 1, "and it closes")
	host.free()

## Starred from Past Cases, a case keeps its reveal, which opens from there and comes back.
func _check_star(id: String) -> void:
	var before: String = JSON.stringify(Archive.reveal(id, DIR))
	check(Archive.set_favorite(id, true, DIR) and Archive.list(DIR).cases[0].favorite and JSON.stringify(Archive.reveal(id, DIR)) == before and before.length() > 1000, "a star leaves the reveal as it was")
	check(not FileAccess.file_exists("%s/%s%s.tmp" % [DIR, id, Archive.ENDING]), "and nothing half-written beside it")
	Archive.set_favorite(id, false, DIR)
	# A save that stopped before its new file was moved into place (Windows takes the old one away first).
	var path: String = ProjectSettings.globalize_path("%s/%s%s" % [DIR, id, Archive.ENDING])
	var whole: String = FileAccess.get_file_as_string(path)
	DirAccess.rename_absolute(path, path + ".tmp")
	check(Archive.list(DIR).cases.map(func(c): return c.id) == [id] and JSON.stringify(Archive.reveal(id, DIR)) == before and not FileAccess.file_exists(path + ".tmp"), "a case left only as its new file is put back")
	for text in [whole.left(whole.length() / 2), whole.get_slice("\n", 0) + "\n", whole.trim_suffix("\n")]:
		var cut := FileAccess.open("%s/cut%s.tmp" % [DIR, Archive.ENDING], FileAccess.WRITE)
		cut.store_string(text)
		cut.close()
		check(Archive.list(DIR).cases.size() == 1 and not FileAccess.file_exists("%s/cut%s" % [DIR, Archive.ENDING]), "a cut-off one isn't")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("%s/cut%s.tmp" % [DIR, Archive.ENDING]))
	var host := Control.new()
	host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(host)
	var v = load("res://ui/archive/archive_screen.gd").open(host, DIR, true, DIR + "_none")
	await process_frame
	var watch: Button = v._list.get_child(0).find_child("WatchReveal", true, false)
	watch.grab_focus()
	watch.pressed.emit()
	await process_frame
	var shown = v.get_node_or_null("GrimReveal")
	check(shown != null and not v._sheets.visible, "Past Cases opens the saved reveal")
	if shown != null:
		shown._close()
	for i in 3:
		await process_frame
	check(v._sheets.visible and v.get_node_or_null("GrimReveal") == null and root.gui_get_focus_owner() == watch, "and comes back to the case it was opened from")
	host.queue_free()
	await process_frame

func _check_files(id: String) -> void:
	var path: String = DIR + "/" + id + Archive.ENDING
	print("one case's file: %d KB, %d KB of it facts" % [FileAccess.get_file_as_bytes(path).size() / 1024, FileAccess.get_file_as_string(path).get_slice("\n", 0).length() / 1024])
	for pair in [["broken", "{\"id\": \"brok"], ["empty", ""], ["odd", "[1, 2]"], ["bare", "{\"id\": \"bare\", \"people\": []}"], ["typed", FileAccess.get_file_as_string(path).get_slice("\n", 0).replace("\"played_at\":", "\"played_at\":\"soon\",\"was\":")], ["newer", "{\"schema\": %d, \"id\": \"newer\", \"played_at\": 1, \"people\": []}" % (Snapshot.SCHEMA + 1)], ["half", FileAccess.get_file_as_string(path).get_slice("\n", 0).replace(id, "half")]]:
		var f := FileAccess.open("%s/%s%s" % [DIR, pair[0], Archive.ENDING], FileAccess.WRITE)
		f.store_string(pair[1])
		f.close()
	var listed: Dictionary = Archive.list(DIR)
	check(listed.damaged == 5 and listed.newer == 1 and listed.cases.size() == 2, "damaged files and a newer build's cost only themselves (%d damaged, %d newer, %d read)" % [listed.damaged, listed.newer, listed.cases.size()])
	check(Archive.reveal("half", DIR).is_empty() and not Archive.reveal(id, DIR).is_empty(), "a case whose reveal is lost still counts, and says it has none")
	check(FileAccess.file_exists(DIR + "/broken" + Archive.ENDING), "a damaged file is left where it is")
	check(not Archive.save("x", 1, {"facts": {}, "reveal": {}}) and Archive.list().cases.is_empty(), "a headless run never touches the player's own archive")
	_clear()

## The real screen: a finished case is kept once, and the tutorial's isn't. The case is ended by hand:
## when the screen saves is under test, and a full game is played above.
func _check_screen() -> void:
	var m = load("res://ui/main.tscn").instantiate()
	m.reduced_motion = true
	root.add_child(m)
	await process_frame
	m.title_screen.hide()
	m.show_script_at_start = false
	m.archive_dir = DIR
	for tutorial in [true, false]:
		m._new_case()
		if tutorial:
			m._notes_key = ""   # as the tutorial's case leaves it (main.gd, _new_case)
		m._refresh_all()
		check(Archive.list(DIR).cases.is_empty(), "nothing is kept while it's being played")
		m.g.w.game_over = true
		m.g.w.winner = "good"
		m.g.w.end_reason = "The Demon's host was executed."
		m.g.state = "over"
		var slow := Slow.new()
		slow.events = m.g.influence.events
		slow.pending = [{"waiting": 1}]
		m.g.influence = slow
		m.reveal_seen_for = m.g   # its reveal is tested above
		m._refresh_all()
		m._refresh_all()
		check(Archive.list(DIR).cases.size() == (0 if tutorial else 1), "the tutorial's case isn't kept" if tutorial else "a finished case is kept, once")
	check(Archive.list(DIR).cases[0].influence.unfinished, "with a vote still to weigh")
	m.open_reveal()
	var reveal = m.get_node("GrimReveal")
	await process_frame
	await process_frame
	check(reveal._comparison != null, "a comparison runs behind the reveal")
	reveal._close()
	for i in 200:
		await process_frame
		if m.get_node_or_null("GrimReveal") == null:
			break
		OS.delay_msec(5)
	await process_frame
	check(not Archive.list(DIR).cases[0].influence.unfinished, "closing the reveal while it runs still saves its result")
	m._archive_case(true)
	check(Archive.list(DIR).cases.size() == 1, "saving it again after the reveal keeps the one entry")
	m.notes_dir = DIR + "_notes"
	m.notes_edit.text = "Hindsight."
	m._on_notes_changed()
	check(Archive.list(DIR).cases.size() == 1 and Archive.list(DIR).cases[0].notes == "Hindsight.", "notes written after the end reach its entry")
	preload("res://ui/case_notes_store.gd").save_notes(m._notes_key, "", m.notes_dir)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.notes_dir))
	m._new_case()
	m._refresh_all()
	check(Archive.list(DIR).cases.size() == 1, "an unfinished case isn't kept")
	for i in 3:
		await process_frame
	m.queue_free()
	await process_frame
