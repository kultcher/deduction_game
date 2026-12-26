## Past Cases (ui/archive/archive_screen.gd, case_record.gd; Michael, Dec 23): the record's figures, only
## the first attempt at a case counting, the list with its filters and stars, each case's details, and
## the title screen's button, Play again and the reveal from a file.
##   godot --headless --path . --script res://tools/test_past_cases.gd
extends SceneTree

const Archive = preload("res://ui/archive/case_archive.gd")
const Record = preload("res://ui/archive/case_record.gd")
const LogImport = preload("res://ui/archive/log_import.gd")
const Screen = preload("res://ui/archive/archive_screen.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const C = preload("res://sim/content.gd")
const DIR := "user://test_past_cases"
const LOGS := "user://test_past_cases_logs"
const DAY := 86400
const START := 1797500000
const OTHER_SCRIPT := "Some Other Script"

var checks = 0
var fails = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

## A saved case's facts, written by hand: the archive's own format is under test elsewhere
## (test_case_archive), and the figures need results a handful of real games wouldn't give.
## `people` is [[id, role, fate, lies]...], fate "" for alive, "k2" killed on night 2, "h3" hanged on day 3.
static func facts(seed_v: int, won: bool, day: int, people: Array, more: Dictionary = {}) -> Dictionary:
	var town: Array = people.map(func(p):
		var evil: bool = p[1] in C.MINION_ROLES or C.is_demon(p[1])
		return {"id": p[0], "name": C.CAST.filter(func(c): return c.id == p[0])[0].name, "role": p[1], "role_text": C.role_name(p[1]), "evil": evil,
			"alive": p[2] == "", "burden": "", "claimed": "", "death_cause": {"k": "demon", "h": "executed", "": ""}[p[2].left(1)],
			"death_day": int(p[2].substr(1)) if p[2] != "" else -1, "lies": p[3], "guess": "", "guess_correct": false})
	var living: Array = town.filter(func(p): return p.alive)
	var out := {"schema": 1, "case_key": "case_%d" % seed_v, "seed": seed_v, "population": town.size(), "storyteller": "balanced", "script_kind": "default",
		"script": ScriptDef.default_script().to_dict(), "won": won, "day": day, "ending": "The Demon's host was executed." if won else "Only two townsfolk remain and the Demon still walks among them.",
		"good_alive": living.filter(func(p): return not p.evil).size(), "good_total": town.filter(func(p): return not p.evil).size(),
		"evil_alive": living.filter(func(p): return p.evil).size(), "evil_total": town.filter(func(p): return p.evil).size(), "people": town,
		"minions": town.filter(func(p): return p.role in C.MINION_ROLES).map(func(p): return p.id), "bluffs": [], "nominations": {"good": 1, "evil": 2},
		"votes": {"hang_good": 1, "hang_evil": 2, "spare_good": 3, "spare_evil": 0}, "demon_lookouts": 1, "identified": {"demon": won, "minions": false, "counted": true},
		"influence": {"minds": 4, "shifts": 10, "toward_truth": 7, "votes": 2, "votes_unknown": 0, "unfinished": false}, "notes": ""}
	out.merge(more, true)
	return out

static func sample() -> Array:
	return [
		facts(101, true, 4, [["agnes", "seer", "k2", 0], ["bart", "warden", "", 0], ["greta", "dowser", "", 0], ["edda", "poisoner", "", 3], ["isolde", "demon", "h4", 5]]),
		facts(102, true, 3, [["agnes", "warden", "k2", 1], ["bart", "seer", "", 0], ["greta", "medium", "", 0], ["edda", "maniac", "", 2], ["isolde", "demon", "h3", 9]]),
		facts(103, false, 6, [["agnes", "warden", "k1", 0], ["bart", "seer", "k2", 0], ["greta", "dowser", "h3", 0], ["edda", "poisoner", "", 4], ["isolde", "demon", "", 6]], {"identified": {"demon": true, "minions": false, "counted": true}, "storyteller": "spiteful"}),
		facts(104, false, 7, [["agnes", "seer", "k1", 0], ["bart", "warden", "", 0], ["isolde", "medium", "h2", 0], ["edda", "poisoner", "", 1], ["greta", "breathstealer", "", 12]], {"script_kind": "dynamic", "storyteller": "friendly"}),
		facts(101, true, 2, [["agnes", "seer", "", 0], ["bart", "warden", "", 0], ["greta", "dowser", "", 0], ["edda", "poisoner", "", 30], ["isolde", "demon", "h2", 40]]),
		facts(105, true, 5, [["agnes", "medium", "k3", 0], ["bart", "warden", "", 0], ["greta", "seer", "", 0], ["edda", "scion", "h2", 0], ["isolde", "demon", "h5", 2]],
			{"notes": "It was Isobel.\nIt's always Isobel.", "bluffs": [{"role": "augur", "used_by": ["isolde"]}, {"role": "clerk", "used_by": []}]})]

## A full town with everything its details can hold: the widest and longest entry there is.
static func full_town() -> Dictionary:
	var big = facts(38229, true, 5, [["agnes", "medium", "k2", 0], ["bart", "nightwatch", "", 0], ["constance", "magistrate", "", 0], ["dorian", "warden", "", 0], ["edda", "poisoner", "", 7], ["fenwick", "maniac", "h3", 2], ["greta", "dowser", "", 0], ["hollis", "chronicler", "k4", 0], ["isolde", "demon", "h5", 17], ["jory", "augur", "", 1]],
		{"script_kind": "dynamic", "storyteller": "spiteful", "favorite": true, "notes": "Edda claims the second night at home, but Bart saw a light. Isobel has told it two ways now. If it's not Finnegan, it's Isobel.", "bluffs": [{"role": "lamplighter", "used_by": ["isolde"]}, {"role": "seer", "used_by": ["edda"]}, {"role": "gravedigger", "used_by": []}]})
	big.people[2].burden = "marked"
	big.people[4].guess = "You guessed: Poisoner"
	big.people[4].guess_correct = true
	big.people[8].guess = "You guessed: Demon"
	big.people[8].guess_correct = true
	big.people[6].guess = "You guessed: Evil"
	return big

static func write(dir: String) -> void:
	var all: Array = sample()
	for i in all.size():
		Archive.save("case-%d" % i, START + i * DAY, {"facts": all[i], "reveal": {}}, dir)

func _clear() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	for f in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(DIR + "/" + f))

func _titles(v) -> Array:
	return v._list.find_children("CaseTitle", "Label", true, false).map(func(l): return l.text)

func _row_for(v, id: String):
	return v._list.get_children().filter(func(e): return e.get_meta("id", "") == id)[0]

func _press(from: Node, button: String) -> void:
	from.find_child(button, true, false).pressed.emit()

func _run() -> void:
	_clear()
	write(DIR)
	_check_record()
	root.size = Vector2i(1920, 1080)
	await _check_list()
	await _check_old_logs()
	await _check_main()
	_clear()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(DIR))
	print("Past cases: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _check_record() -> void:
	var cases: Array = Archive.list(DIR).cases
	check(Record.replays(cases) == {"case-4": true}, "only a second attempt at a case is left out of the figures")
	var r: Dictionary = Record.build(cases)
	check([r.cases, r.won, r.lost, r.rate, r.streak] == [5, 3, 2, 60, 2], "cases, won, lost, rate and best streak (%s)" % str([r.cases, r.won, r.lost, r.rate, r.streak]))
	check(r.votes == {"hang_good": 5, "hang_evil": 10, "spare_good": 15, "spare_evil": 0} and r.nominations == {"good": 5, "evil": 10} and r.lookouts == 5, "votes, nominations and lookouts add up without the second attempt")
	check(r.fastest.day == 3 and r.fastest.case.seed == 102, "Fastest Catch: the earliest day a Demon hanged, not the second attempt's")
	check(r.got_away == 1, "The One That Got Away: losses with the Demon named")
	check(r.unluckiest.id == "agnes" and r.unluckiest.deaths == 5 and r.unluckiest.games == 5, "Unluckiest Soul: who dies most often")
	check(r.liar.id == "greta" and r.liar.lies == 12, "Best Liar: the most lies in one counted case")
	check(r.ally.id == "greta" and r.ally.hits == 3 and r.ally.games == 4, "Best Ally, a person: Greta's good games only, by rate (%s)" % str(r.ally))
	check(r.ally_role.id == "medium" and r.ally_role.hits == 2 and r.ally_role.games == 3, "Best Ally, a role: by rate, not by the most wins (the Seer's 3 of 5) (%s)" % str(r.ally_role))
	check(r.enemy_role.id == "poisoner" and r.enemy_role.hits == 2 and r.enemy_role.games == 3, "Worst Enemy, a role, by loss rate (%s)" % str(r.enemy_role))
	var turned: Array = []
	for i in 3:
		var lost = facts(200 + i, false, 5, [["agnes", "seer", "", 0], ["bart", "warden", "", 0], ["edda", ["poisoner", "maniac", "scion"][i], "", 1], ["isolde", "demon", "", 2]])
		lost.people[0].evil = true   # turned by the Revenant
		turned.append(lost)
	# A loss without the Seer: a role in every case is passed over anyway, which would hide the fault.
	turned.append(facts(203, false, 5, [["agnes", "medium", "", 0], ["bart", "warden", "", 0], ["edda", "revenant", "", 1], ["isolde", "demon", "", 2]]))
	check(Record.best(turned, true, true).is_empty() and Record.best(turned.slice(0, 3), true, false).id == "agnes", "a turned soul's gift is never the Worst Enemy, though they can be")
	check(r.enemy.id == "edda" and r.enemy.games == 5, "Worst Enemy, a person, over at least three games (%s)" % str(r.enemy))
	check(Record.best(cases.slice(0, 2), false, false).is_empty(), "nobody qualifies on fewer than three games")
	check(r.scripts.map(func(s): return [s.name, s.won, s.lost]) == [[ScriptDef.DEFAULT_NAME, 3, 1], ["Dynamic", 0, 1]], "a line for each script, Dynamic ones together")
	# Cases from before Dec 26 keep the names they were played with; the totals say today's (Bailiff on #1502).
	var older: Array = [0, 1, 2].map(func(i): return facts(700 + i, false, 3, [["isolde", "seer", "k2", 1], ["dorian", "demon", "", 8]]).merged({"id": "old-%d" % i, "played_at": i}))
	for c in older:
		c.people[0].name = "Isolde"
		c.people[1].name = "Dorian"
	var sums: Dictionary = Record.build(older)
	check(sums.unluckiest.name == "Isobel" and sums.liar.name == "Desmond", "the totals use today's names (%s, %s)" % [sums.unluckiest.name, sums.liar.name])
	check(Record.best(older, true, false).get("name", "") == "Desmond", "and so does the Worst Enemy")
	check(older[0].people[0].name == "Isolde", "while the case itself keeps its own")
	var none: Dictionary = Record.build([])
	check(none.cases == 0 and none.rate == 0 and none.ally.is_empty() and none.fastest.is_empty(), "an empty archive has an empty record")
	check(Screen.date_of(START, START) == Screen.date_of(START, START + DAY) and Screen.date_of(START, START + 400 * DAY).contains(", 20"), "the year shows once it isn't this one")

func _check_list() -> void:
	var host := Control.new()
	host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(host)
	var v = Screen.open(host, DIR, true, LOGS)
	await process_frame
	check(_titles(v).size() == 6 and _titles(v)[0].ends_with("#105") and _titles(v)[-1].ends_with("#101"), "every case is listed, newest first (%s)" % str(_titles(v)))
	check(v._count.text == "6 cases, 1 not counted", "the count says how many don't count (%s)" % v._count.text)
	var words: Array = v._list.find_children("*", "Label", true, false).map(func(l): return l.text)
	check(words.has("The Demon's host was hanged on day 5. 3 of 3 good and none of the evil lived.") == false and words.has("The Demon's host was hanged on day 5. 2 of 3 good and none of the evil lived."), "how a win ended, and who lived")
	check(words.has("Only two townsfolk were left, and the Demon was one of them. It ended on day 6."), "how a loss ended")
	check(words.count(Screen.NOT_COUNTED) == 1, "the second attempt says it isn't counted")
	check(_row_for(v, "case-3").find_child("SeeScript", true, false) != null and _row_for(v, "case-0").find_child("SeeScript", true, false) == null, "only a Dynamic case shows its script")
	v._filters.result.select(2)
	v._filters.result.item_selected.emit(2)
	check(_titles(v).size() == 2, "a filter by result")
	v._filters.storyteller.select(3)
	v._filters.storyteller.item_selected.emit(3)
	check(_titles(v).size() == 1 and _titles(v)[0].ends_with("#103"), "and by Storyteller with it")
	for key in v._filters:
		v._filters[key].select(0)
	v._filters.script.select(1)
	v._filters.script.item_selected.emit(1)
	check(_titles(v).size() == 1 and _titles(v)[0].begins_with("Dynamic"), "and by script")
	v._filters.script.select(0)
	v._refill()
	_press(_row_for(v, "case-2"), "Star")
	v._stars_only.button_pressed = true
	v._refill()
	check(_titles(v).size() == 1 and Archive.list(DIR).cases.filter(func(c): return c.get("favorite", false)).map(func(c): return c.id) == ["case-2"], "a star is kept, and the favorites filter finds it")
	Archive.save("case-2", START + 2 * DAY, {"facts": sample()[2], "reveal": {}}, DIR)
	check(Archive.list(DIR).cases.filter(func(c): return c.get("favorite", false)).size() == 1, "saving the case again keeps its star")
	v._stars_only.button_pressed = false
	v._refill()
	var last = _row_for(v, "case-5")
	_press(last, "Details")
	var body = last.find_child("DetailsBody", true, false)
	check(body != null and body.find_child("People", true, false).get_child_count() == 5, "Details lists everyone")
	var told: Array = body.find_children("*", "Label", true, false).map(func(l): return l.text)
	check(told.has("Killed on the third night") and told.has("Hanged on the fifth day") and told.has("Lived"), "with how each of them ended")
	check(told.has("Claimed by Isobel") and told.has("Never used"), "the Demon's bluffs, and who used them")
	check(told.has("It was Isobel.\nIt's always Isobel."), "and the player's notes")
	_press(last, "Details")
	check(last.find_child("DetailsBody", true, false) == null, "a second press closes them")
	_press(last, "WatchReveal")
	check(v.get_node_or_null("GrimReveal") == null and v.find_children("*", "AcceptDialog", true, false).size() == 1, "a case whose reveal is lost says so")
	host.remove_child(v)
	v.free()
	Archive.save("case-9", START + 9 * DAY, {"facts": full_town(), "reveal": {}}, DIR)
	v = Screen.open(host, DIR, true, LOGS)
	_press(_row_for(v, "case-9"), "Details")
	# 1536 and 1280 are the Steam Deck at 125% and 150%.
	for w in [1920.0, 1536.0, 1430.0, 1280.0, 1000.0]:
		host.set_anchors_preset(Control.PRESET_TOP_LEFT)
		host.size = Vector2(w, 640)
		for i in 4:
			await process_frame
		var spill: Array = v._list.get_children().filter(func(e): return e.get_global_rect().end.x > w + 1.0)
		check(spill.is_empty() and v._record.get_global_rect().end.x <= w and v._back.get_global_rect().end.x <= w, "at %d wide nothing runs off the edge" % int(w))
		check((v._record.get_parent() == v._page) == (w < Screen.SIDE_BY_SIDE), "and the record is %s" % ("above the cases" if w < Screen.SIDE_BY_SIDE else "beside them"))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(DIR + "/case-9" + Archive.ENDING))
	host.remove_child(v)   # two open at once would each take the keyboard back from the other
	v.free()
	await _check_unreadable(host)
	await _check_keyboard(host)
	host.queue_free()
	await process_frame

## A log with only the events the import reads, in the log's own shape (a whole one is read in
## test_case_archive, against the archive's copy of the same game).
func _check_old_logs() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(LOGS))
	var events: Array = [["case_start", "world", "", 0, {"seed": 777}],
		["grimoire", "world", "", 0, {"bluffs": ["augur"], "npcs": [["agnes", "seer"], ["bart", "warden"], ["edda", "scion"], ["isolde", "demon"]].map(func(p): return {"id": p[0], "role": p[1], "align": "evil" if p[0] in ["edda", "isolde"] else "good", "secret_mod": ""})}],
		["player_command", "player", "", 1, {"cmd": "talk agnes"}], ["execution", "world", "isolde", 1, {}], ["scion", "edda", "isolde", 1, {}],
		["kill", "edda", "agnes", 1, {}], ["execution", "world", "edda", 2, {}], ["game_over", "world", "", 2, {"winner": "good"}]]
	var f := FileAccess.open(LOGS + "/case_777.jsonl", FileAccess.WRITE)
	for e in events:
		f.store_line(JSON.stringify({"type": e[0], "actor": e[1], "target": e[2], "day": e[3], "data": e[4], "phase": "Evening", "reason": "", "seq": 1}))
	f.close()
	# A copy of an earlier attempt's log beside it is an entry of its own; which counts goes by when each was played.
	DirAccess.copy_absolute(ProjectSettings.globalize_path(LOGS + "/case_777.jsonl"), ProjectSettings.globalize_path(LOGS + "/case_777 (1).jsonl"))
	var both: String = DIR + "_both"
	for file in LogImport.unread(both, LOGS):
		LogImport.take(file, [], both, LOGS)
	check(Archive.list(both).cases.size() == 2 and Record.build(Archive.list(both).cases).cases == 1, "two logs of one case are two entries, and one counts")
	for file in DirAccess.get_files_at(both):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(both + "/" + file))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(both))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(LOGS + "/case_777 (1).jsonl"))
	var host := Control.new()
	host.size = Vector2(1920, 1080)
	root.add_child(host)
	# A folder where the entry's new file would go, so it can't be saved: the log is left to try again.
	var blocked: String = ProjectSettings.globalize_path(DIR + "/log-case_777" + Archive.ENDING + ".tmp")
	DirAccess.make_dir_recursive_absolute(blocked)
	var v = Screen.open(host, DIR, true, LOGS)
	await _logs_read(v)
	check(_titles(v).size() == 6 and LogImport.unread(DIR, LOGS) == ["case_777.jsonl"], "a log whose case can't be saved is left to try again (%s, %s)" % [_titles(v), LogImport.unread(DIR, LOGS)])
	host.remove_child(v)
	v.free()
	DirAccess.remove_absolute(blocked)
	v = Screen.open(host, DIR, true, LOGS)
	check(v._list.get_child_count() == 6, "the screen opens with what the archive has")
	await _logs_read(v)
	check(_titles(v).size() == 7, "then adds the case from the old log")
	var old = v._list.get_children().filter(func(e): return str(e.get_meta("id", "")).begins_with("log-"))[0]
	check(old.find_children("*", "Label", true, false).any(func(l): return l.text == Screen.OLD_LOG) and old.find_child("WatchReveal", true, false) == null and old.find_child("PlayAgain", true, false) != null, "marked as from an old log, with no reveal")
	_press(old, "Details")
	var words: Array = old.find_children("*", "Label", true, false).map(func(l): return l.text)
	check(words.has("Scion (promoted to Demon)") and words.has("Killed on the first night") and words.has("Hanged on the second day"), "with who rose, who died and how")
	check(v._record.find_children("*", "Label", true, false).any(func(l): return l.text == "6"), "and it counts in the record")
	v.free()
	v = Screen.open(host, DIR, true, LOGS)
	check(not v.is_processing() and _titles(v).size() == 7, "the log isn't read again")
	host.queue_free()
	await process_frame
	for path in [LOGS + "/case_777.jsonl", DIR + "/old_logs.json"] + Array(DirAccess.get_files_at(DIR)).filter(func(n): return n.begins_with("log-")).map(func(n): return DIR + "/" + n) + [LOGS]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _logs_read(v) -> void:
	for i in 200:
		await process_frame
		if not v.is_processing():
			break
		OS.delay_msec(2)

## Files it can't show are counted, not passed over in silence (Michael, Dec 23).
func _check_unreadable(host: Control) -> void:
	var dir: String = DIR + "_bad"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	for row in [["a", "{\"id\": \"brok", "1 saved case couldn't be read."], ["b", "", "2 saved cases couldn't be read."],
			["c", "{\"schema\": 999}", "2 saved cases couldn't be read. 1 case was saved by a newer version of the game."]]:
		var f := FileAccess.open("%s/%s%s" % [dir, row[0], Archive.ENDING], FileAccess.WRITE)
		f.store_string(row[1])
		f.close()
		var v = Screen.open(host, dir, true, LOGS)
		await process_frame
		check(v._unseen.visible and v._unseen.text == row[2] and v._list.get_child_count() == 0, "the screen says so: " + v._unseen.text)
		host.remove_child(v)
		v.free()
	for file in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(dir + "/" + file))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(dir))

## Every case can be reached with Tab: the list follows the keyboard, and builds more as it nears the end.
func _check_keyboard(host: Control) -> void:
	for i in Screen.PAGE + 5:
		Archive.save("many-%d" % i, START - (i + 1) * DAY, {"facts": facts(500 + i, true, 3, [["agnes", "seer", "", 0], ["isolde", "demon", "h3", 0]]), "reveal": {}}, DIR)
	host.size = Vector2(1920, 640)
	var v = Screen.open(host, DIR, true, LOGS)
	for i in 3:
		await process_frame
	check(v._list.get_child_count() == Screen.PAGE, "the list starts with one page")
	v._list.get_child(-1).find_child("Star", true, false).grab_focus()
	for i in 4:
		await process_frame
	check(v._scroll.scroll_vertical > 0 and v._list.get_child_count() == 41, "Tab down to its end brings the rest (%d)" % v._list.get_child_count())
	host.remove_child(v)
	v.free()
	for i in Screen.PAGE + 5:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(DIR + "/many-%d" % i + Archive.ENDING))

func _check_main() -> void:
	var m = load("res://ui/main.tscn").instantiate()
	m.reduced_motion = true
	root.add_child(m)
	await process_frame
	m.show_script_at_start = false
	m.archive_dir = DIR
	m.old_logs_dir = LOGS   # empty now; a test run's own logs are in the usual folder
	var other: Dictionary = full_town()
	other.script = other.script.duplicate(true)
	other.script.name = OTHER_SCRIPT
	Archive.save("case-9", START + 9 * DAY, {"facts": other, "reveal": {}}, DIR)
	m.title_screen.open()
	m.title_screen.buttons.get_node("Pastcases").pressed.emit()
	await process_frame
	var v = m.get_node_or_null("PastCases")
	check(v != null and v.cases.size() == 7, "the title screen's button opens it")
	m.title_screen.buttons.get_child(0).grab_focus()
	await process_frame
	await process_frame
	check(v.is_ancestor_of(root.gui_get_focus_owner()), "the keyboard can't reach the title behind it")
	# Both ways out give the keyboard back to the title.
	for way in ["Back", "Esc"]:
		if way == "Back":
			v._back.pressed.emit()
		else:
			var key := InputEventKey.new()
			key.keycode = KEY_ESCAPE
			key.pressed = true
			v._unhandled_key_input(key)
		for i in 3:
			await process_frame
		var held = root.gui_get_focus_owner()
		check(m.get_node_or_null("PastCases") == null and held != null and m.title_screen.is_ancestor_of(held), "%s goes back to the title, with the keyboard" % way)
		m.open_archive()
		await process_frame
		v = m.get_node("PastCases")
	var usual: String = m.new_case_screen.storyteller
	check(int(m.size_opt.get_item_metadata(m.size_opt.selected)) == 7, "(fixture) the town size is seven")
	_press(_row_for(v, "case-9"), "PlayAgain")
	await process_frame
	check(m.g.w.seed_value == 38229 and m.g.w.npcs.size() == 10, "Play again deals the same seed, at that case's town size (%d)" % m.g.w.npcs.size())
	check(m.g.w.case_script != null and m.g.w.case_script.name == OTHER_SCRIPT, "from its script (%s)" % (m.g.w.case_script.name if m.g.w.case_script != null else "the usual one"))
	check(m.g.w.storyteller_setting == "spiteful" and m.script_is_dynamic and m.new_case_screen.storyteller == usual, "with its Storyteller, and the New Case screen's own choice unchanged")
	check(not m.title_screen.visible and m.get_node_or_null("PastCases") == null, "and goes to the town")
	for i in 3:
		await process_frame
	m.queue_free()
	await process_frame
