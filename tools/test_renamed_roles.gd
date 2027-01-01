## A role renamed since a case, script or log was saved (ScriptDef.RENAMED_IDS; the Brute became the Maniac,
## and the Executor the Coroner: Michael, Dec 24 and 25; the Diviner the Dowser, Dec 31):
## all of them still load under the new name, and a case keeps its notes. And the pair that can never share a script
## (ScriptDef.JINXES): dynamic scripts keep to it whatever the playtest marks say, and the editor refuses it.
##   godot --headless --path . --script res://tools/test_renamed_roles.gd
extends SceneTree

const ScriptDef = preload("res://sim/script_def.gd")
const ScriptBuilder = preload("res://sim/script_builder.gd")
const Archive = preload("res://ui/archive/case_archive.gd")
const LogImport = preload("res://ui/archive/log_import.gd")
const Notes = preload("res://ui/case_notes_store.gd")
const C = preload("res://sim/content.gd")
const EditorPanelUI = preload("res://ui/script_editor.gd")
const DIR := "user://test_renamed_roles"

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	_saved()
	_log()
	_jinx()
	print("Renamed roles: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

static func old_script() -> Dictionary:
	var d: Dictionary = ScriptDef.default_script().to_dict()
	d.name = "Old"
	d.minions = ["brute", "changeling", "poisoner", "revenant"]
	d.forced = ["brute"]
	d.town[0] = "executor"
	return d

func _saved() -> void:
	check(C.role_name("maniac") == "Maniac" and not C.ROLES.has("brute") and ScriptDef.RENAMED_IDS.values().all(func(id): return C.ROLES.has(id)), "the role is the Maniac, and every renamed id leads to a real role")
	var s = ScriptDef.from_dict(old_script())
	check(s.minions == ["maniac", "changeling", "poisoner", "revenant"] and s.forced == ["maniac"] and s.check(10).errors.is_empty(), "a script saved with the Brute loads with the Maniac in its place, and can be dealt (%s)" % [s.minions])
	check(s.town[0] == "coroner" and not s.has("executor"), "and with the Coroner in the Executor's (%s)" % [s.town])
	# The Diviner took over the Dowser's name (Michael, Dec 31): one gift, whichever of the two a script had.
	var div: Dictionary = old_script()
	div.town[div.town.find("dowser")] = "diviner"
	var ds = ScriptDef.from_dict(div)
	check(ds.town.count("dowser") == 1 and not ds.has("diviner") and ds.check(10).errors.is_empty(), "a script with the Diviner loads with the Dowser in its place (%s)" % [ds.town])
	check(Notes.key_of(7, 10, s.to_dict()) == "case_7_10_%08x" % (JSON.stringify(old_script()).hash() & 0xffffffff), "a case on it keeps the key it had, so its notes are found")
	# A case played on the Diviner's script: its notes move to the key the case has now, and an old Dowser case's own notes come first (Codex on #1771).
	var nw := {"case_script": ds, "seed_value": 7, "npcs": range(10)}
	var was: String = "case_7_10_%08x" % (JSON.stringify(div).hash() & 0xffffffff)
	var now: String = Notes.case_key(nw)
	Notes.save_notes(was, "On the Diviner's case.", DIR)
	check(Notes.diviner_key(nw) == was and now != was and Notes.load_notes(now, DIR, -1, was) == "On the Diviner's case." and not FileAccess.file_exists(Notes.path_for(was, DIR)), "a case on the Diviner's script finds its notes")
	Notes.save_notes(was, "Another's.", DIR)
	check(Notes.load_notes(now, DIR, -1, was) == "On the Diviner's case.", "and never in place of notes it has already")
	Notes.save_notes(was, "", DIR)
	Notes.save_notes(now, "", DIR)
	# An archived case, as a build before the rename wrote it (by hand: this build can't write one).
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	var facts := {"id": "x", "played_at": 1, "case_key": "k", "seed": 7, "won": true, "day": 3, "script": old_script(), "notes": "The Brute, surely.",
		"people": [{"id": "edda", "role": "brute", "role_text": "Brute", "guess": "You guessed: Brute"}, {"id": "hollis", "role": "clerk", "role_text": "Clerk", "guess": "by brute force"},
		{"id": "ansel", "role": "executor", "role_text": "Executor", "guess": "You guessed: an Executor"}]}
	var reveal := {"plan": [{"id": "edda", "role": "brute", "text": "Edda was the Brute."}], "cast": [], "report": {}, "pages": []}
	var f := FileAccess.open(DIR + "/x.case", FileAccess.WRITE)
	f.store_line(JSON.stringify(facts))
	f.store_line(JSON.stringify(reveal))
	f.close()
	var cases: Array = Archive.list(DIR).cases
	check(cases.size() == 1 and cases[0].people[0].role == "maniac" and cases[0].people[0].role_text == "Maniac" and cases[0].people[0].guess == "You guessed: Maniac" and cases[0].script.minions[0] == "maniac", "an archived case lists the Maniac")
	check(cases[0].people[2].role == "coroner" and cases[0].people[2].role_text == "Coroner" and cases[0].people[2].guess == "You guessed: a Coroner", "and the Coroner (%s)" % [cases[0].people[2]])
	check(cases[0].notes == "The Brute, surely." and cases[0].people[1].guess == "by brute force", "the player's notes and other words are left alone")
	check(Archive.reveal("x", DIR).plan == [{"id": "edda", "role": "maniac", "text": "Edda was the Maniac."}], "and so does its reveal")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(DIR + "/x.case"))

## An old log, down to the events an entry needs (by hand, for the same reason).
func _log() -> void:
	var path: String = DIR + "/case_7.jsonl"
	var f := FileAccess.open(path, FileAccess.WRITE)
	for e in [["case_start", {"seed": 7}], ["case_script", {"script": old_script()}], ["grimoire", {"npcs": [{"id": "edda", "role": "brute", "align": "evil"}, {"id": "isolde", "role": "demon", "align": "evil"}, {"id": "bart", "role": "clerk", "align": "good"}], "bluffs": []}],
			["player_command", {"cmd": "talk bart"}], ["game_over", {"winner": "good"}]]:
		f.store_line(JSON.stringify({"actor": "world", "data": e[1], "day": 3, "reason": "", "target": "", "type": e[0]}))
	f.close()
	var facts: Dictionary = LogImport.read(path, DIR)
	check(not facts.is_empty() and facts.people[0].role == "maniac" and facts.people[0].role_text == "Maniac" and facts.minions == ["edda"] and "maniac" in facts.script.minions, "a case read back from an old log has the Maniac, counted as a Minion")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(DIR))

func _jinx() -> void:
	var both: Array = ["maniac", "scion"]
	var has_both := func(s) -> bool: return both.all(func(r): return s.has(r))
	var ok: bool = true
	for sd in range(1, 41):
		for opts in [{"include": ["maniac"]}, {"favoured": both}, {"include": both}, {"forced": both}]:
			var s = ScriptBuilder.dynamic(opts.merged({"seed": sd}))
			ok = ok and not has_both.call(s) and s.minions.size() == ScriptDef.MINION_SIZE and s.forced.all(s.has)
	check(ok, "160 dynamic scripts, whatever the marks: never the Maniac with the Scion, and still four Minions")
	for pair in [["maniac", "scion"], ["scion", "maniac"]]:
		var s = ScriptBuilder.dynamic({"seed": 5, "include": [pair[0]], "forced": [pair[1]]})
		check(s.has(pair[1]) and not s.has(pair[0]), "of the two, the one marked In play stays (%s)" % pair[1])
	# A Maniac goes with any Demons: a marked one joins the ordinary Demon, as it does without a Maniac.
	for marks in [{"include": ["breathstealer"], "forced": ["maniac"]}, {"include": ["maniac"], "forced": ["breathstealer"]}, {"forced": ["maniac", "breathstealer"]}]:
		var s = ScriptBuilder.dynamic(marks.merged({"seed": 5}))
		check(s.has("maniac") and s.demons == ["demon", "breathstealer"] and s.check().errors.is_empty(), "marked beside a Breathstealer, the Maniac shares the script with both Demons (%s: %s)" % [marks, s.demons])
	var three = ScriptBuilder.dynamic({"seed": 5, "include": ["demon", "breathstealer"], "forced": ["maniac"]})
	check(three.has("maniac") and three.demons == ["demon", "breathstealer"] and three.check().errors.is_empty(), "with two Demons marked, both stay beside a Maniac marked In play (%s)" % [three.demons])
	var alone = ScriptBuilder.dynamic({"seed": 5, "include": ["maniac"], "excluded": []})
	check(alone.has("maniac") and ScriptBuilder.fill(alone).check().errors.is_empty(), "on its own the Maniac breaks no rule")
	# Made by hand or saved by a build before the rule: it loads, says why, and can't be used until one of them is off.
	var d: Dictionary = old_script()
	d.minions = ["brute", "scion", "poisoner", "revenant"]
	var custom = ScriptDef.from_dict(d)
	check(custom.minions.size() == 4 and custom.check(10).errors.size() == 1 and custom.check(10).errors[0].begins_with("Maniac and Scion can't share a script"), "a custom script with both loads and is refused (%s)" % [custom.check(10).errors])
	var ed = EditorPanelUI.new()
	root.add_child(ed)
	ed.edit(custom)
	check(ed.use_btn.disabled and "can't share a script" in ed.notes.text, "the editor won't use it")
	ed.working.minions.erase("scion")
	ed._rebuild()
	check(not ed.use_btn.disabled, "until one of them is taken off")
	ed.queue_free()
