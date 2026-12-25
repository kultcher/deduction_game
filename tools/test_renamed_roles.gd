## A role renamed since a case, script or log was saved (ScriptDef.RENAMED_IDS; the Brute became the Maniac: Michael, Dec 24):
## all of them still load under the new name, and a case keeps its notes. And the pair that can never share a script
## (ScriptDef.JINXES): dynamic scripts keep to it whatever the playtest marks say, and the editor warns.
##   godot --headless --path . --script res://tools/test_renamed_roles.gd
extends SceneTree

const ScriptDef = preload("res://sim/script_def.gd")
const ScriptBuilder = preload("res://sim/script_builder.gd")
const Archive = preload("res://ui/archive/case_archive.gd")
const LogImport = preload("res://ui/archive/log_import.gd")
const Notes = preload("res://ui/case_notes_store.gd")
const C = preload("res://sim/content.gd")
const DIR := "user://test_renamed_roles"

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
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
	return d

func _saved() -> void:
	check(C.role_name("maniac") == "Maniac" and not C.ROLES.has("brute") and ScriptDef.RENAMED_IDS.values().all(func(id): return C.ROLES.has(id)), "the role is the Maniac, and every renamed id leads to a real role")
	var s = ScriptDef.from_dict(old_script())
	check(s.minions == ["maniac", "changeling", "poisoner", "revenant"] and s.forced == ["maniac"] and s.check(10).errors.is_empty(), "a script saved with the Brute loads with the Maniac in its place, and can be dealt (%s)" % [s.minions])
	check(Notes.key_of(7, 10, s.to_dict()) == "case_7_10_%08x" % (JSON.stringify(old_script()).hash() & 0xffffffff), "a case on it keeps the key it had, so its notes are found")
	# An archived case, as a build before the rename wrote it (by hand: this build can't write one).
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	var facts := {"id": "x", "played_at": 1, "case_key": "k", "seed": 7, "won": true, "day": 3, "script": old_script(), "notes": "The Brute, surely.",
		"people": [{"id": "edda", "role": "brute", "role_text": "Brute", "guess": "You guessed: Brute"}, {"id": "hollis", "role": "clerk", "role_text": "Clerk", "guess": "by brute force"}]}
	var reveal := {"plan": [{"id": "edda", "role": "brute", "text": "Edda was the Brute."}], "cast": [], "report": {}, "pages": []}
	var f := FileAccess.open(DIR + "/x.case", FileAccess.WRITE)
	f.store_line(JSON.stringify(facts))
	f.store_line(JSON.stringify(reveal))
	f.close()
	var cases: Array = Archive.list(DIR).cases
	check(cases.size() == 1 and cases[0].people[0].role == "maniac" and cases[0].people[0].role_text == "Maniac" and cases[0].people[0].guess == "You guessed: Maniac" and cases[0].script.minions[0] == "maniac", "an archived case lists the Maniac")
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
	var alone = ScriptBuilder.dynamic({"seed": 5, "include": ["maniac"], "excluded": []})
	check(alone.has("maniac") and ScriptBuilder.fill(alone).rule_problems().is_empty(), "on its own the Maniac breaks no rule")
	var custom = ScriptDef.default_script()
	custom.minions = ["maniac", "scion", "poisoner", "revenant"]
	check(custom.rule_problems().any(func(w): return w.begins_with("Maniac and Scion can't share a script")) and custom.check(10).errors.is_empty(), "a script written by hand with both is warned about, as for any broken limit (%s)" % [custom.rule_problems()])
