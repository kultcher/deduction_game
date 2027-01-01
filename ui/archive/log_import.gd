## Old cases from their logs (Michael, Dec 23: "import them, marked as coming from an old log"). Every
## finished case has written user://logs/case_<number>.jsonl since long before the archive, so a case's
## facts can be read back from one. Its grim reveal can't: nothing saved it, and a seed plays differently
## now. The logs are only read, never changed.
extends RefCounted

const C = preload("res://sim/content.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Storyteller = preload("res://sim/storyteller.gd")
const Archive = preload("res://ui/archive/case_archive.gd")
const Snapshot = preload("res://ui/archive/case_snapshot.gd")
const CaseNotesStore = preload("res://ui/case_notes_store.gd")
const RevealPlan = preload("res://ui/reveal/reveal_plan.gd")

const LOGS_DIR := "user://logs"
## Which logs have been looked at, by file name and time, so each is read once.
const SEEN := "old_logs.json"
## The events an entry needs. A log runs to megabytes, most of it thinking, so only these are parsed.
const NEEDED := ["claim_withdrawn", "case_start", "case_script", "scripted_case", "storyteller_setting", "good_lies", "grimoire", "kill", "execution", "martyr",
	"scion", "turned", "freed", "snapshot", "nomination", "vote_tally", "player_vigil", "case_summary", "game_over"]


## The logs not looked at yet, as file names.
static func unread(archive_dir: String, logs_dir: String = LOGS_DIR) -> Array:
	if not Archive._active(archive_dir) or not DirAccess.dir_exists_absolute(logs_dir):
		return []
	var seen: Dictionary = _seen(archive_dir)
	return Array(DirAccess.get_files_at(logs_dir)).filter(func(f):
		return f.begins_with("case_") and f.ends_with(".jsonl") and int(seen.get(f, -1)) != FileAccess.get_modified_time(logs_dir + "/" + f))


static func _seen(archive_dir: String) -> Dictionary:
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(archive_dir + "/" + SEEN) if FileAccess.file_exists(archive_dir + "/" + SEEN) else "{}") != OK or not parser.data is Dictionary:
		return {}
	return parser.data


## Marks these logs as looked at.
static func mark(files: Array, archive_dir: String, logs_dir: String = LOGS_DIR) -> void:
	var seen: Dictionary = _seen(archive_dir)
	for f in files:
		seen[f] = FileAccess.get_modified_time(logs_dir + "/" + f)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(archive_dir))
	var out := FileAccess.open(archive_dir + "/" + SEEN, FileAccess.WRITE)
	if out != null:
		out.store_string(JSON.stringify(seen))


## Reads one log into the archive. True if it became an entry. `cases` is what the archive already holds:
## a log of a playthrough the archive kept itself has nothing to add.
static func take(file: String, cases: Array, archive_dir: String, logs_dir: String = LOGS_DIR, notes_dir: String = CaseNotesStore.NOTES_DIR) -> bool:
	return keep(file, scan(logs_dir + "/" + file), cases, archive_dir, logs_dir, notes_dir) == KEPT


## Whether two entries are the same playthrough: the same town, ending, deaths, votes and nominations. The seed
## alone isn't enough, since a copy of an earlier attempt's log can be in the folder (Codex on #1360).
## Votes are compared as hang and spare, not by the nominee's side: the saved entry counts the side they were on
## at the vote, and the log's the side they ended on, so one the Revenant's curse turned listed the game twice
## (Steward, Dec 28, A3).
static func same_attempt(a: Dictionary, b: Dictionary) -> bool:
	var told := func(c: Dictionary) -> Array:
		var fates: Dictionary = {}
		for p in c.people:
			fates[str(p.id)] = [str(p.role), str(p.death_cause), int(p.death_day)]
		var tally: Array = []
		for counts in [["votes", ["hang_good", "hang_evil"]], ["votes", ["spare_good", "spare_evil"]], ["nominations", ["good"]], ["nominations", ["evil"]]]:
			tally.append(counts[1].reduce(func(n, k): return n + int(c.get(counts[0], {}).get(k, 0)), 0))
		return [int(c.seed), bool(c.won), int(c.day), fates, tally]
	return told.call(a) == told.call(b)


## The cases to show and count, without a log's entry for a playthrough the archive also kept itself. Players may have
## such doubles from before same_attempt was put right. Their files are left as they are, and one the player starred still shows.
static func without_doubles(cases: Array) -> Array:
	var kept := {}   # by seed, so each log is compared only with its own case
	for c in cases:
		if c.get("source", "") != "log":
			kept.get_or_add(int(c.seed), []).append(c)
	return cases.filter(func(c): return c.get("source", "") != "log" or c.get("favorite", false) or not kept.get(int(c.seed), []).any(func(k): return same_attempt(k, c)))


## What became of a log: it's an entry now, it had nothing to add, or it couldn't be opened or saved. The
## last isn't marked as looked at, so it's tried again next time (Codex on #1360).
enum { KEPT, SKIPPED, FAILED }

## The rest of take(), once the log has been scanned.
static func keep(file: String, found: Dictionary, cases: Array, archive_dir: String, logs_dir: String = LOGS_DIR, notes_dir: String = CaseNotesStore.NOTES_DIR) -> int:
	var path: String = logs_dir + "/" + file
	if found.is_empty() and FileAccess.open(path, FileAccess.READ) == null:
		return FAILED
	var facts: Dictionary = _facts(found, notes_dir) if not found.is_empty() else {}
	if facts.is_empty() or cases.any(func(c): return c.get("source", "") != "log" and same_attempt(c, facts)):
		return SKIPPED
	# By file, not by case: a copy of an earlier attempt's log is an entry of its own.
	return KEPT if Archive.save("log-" + file.trim_suffix(".jsonl").validate_filename(), FileAccess.get_modified_time(path), {"facts": facts, "reveal": {}}, archive_dir) else FAILED


## A finished case's facts from its log, in the shape CaseSnapshot.facts gives, or {} for a log that isn't
## one: unfinished, the tutorial's, a test's (nobody was ever spoken to), or unreadable.
static func read(path: String, notes_dir: String = CaseNotesStore.NOTES_DIR) -> Dictionary:
	var found: Dictionary = scan(path)
	return _facts(found, notes_dir) if not found.is_empty() else {}


## The events an entry needs, {"by": {type: [events]}, "lies": {id: count}, "bluffed": {id: role}}, or {} for a log that won't
## make one. Text work only, touching nothing shared, so it can run on another thread: a long case's log
## takes a second or more.
static func scan(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var by := {}
	for t in NEEDED:
		by[t] = []
	var lies := {}
	var bluffed := {}
	var spoke := false
	while not f.eof_reached():
		var line: String = f.get_line()
		# An event's keys are in order, so its own type is the last one on the line.
		var type: String = line.substr(line.rfind("\"type\":\"") + 8, 24).get_slice("\"", 0)
		var lie: bool = type == "think" and line.contains("\"topic\":\"lie\"")
		if type == "player_command" and not spoke:
			spoke = ["talk ", "ask ", "accept", "nominate ", "present "].any(func(c): return line.contains("\"cmd\":\"" + c))
		if not lie and not by.has(type):
			continue
		var parser := JSON.new()
		if parser.parse(line) != OK or not parser.data is Dictionary:
			continue
		var e: Dictionary = Snapshot.plain(parser.data)
		if ScriptDef.names_old_id(line):
			e = ScriptDef.with_current_ids(e)
		if lie and e.get("type") == "think":
			lies[e.actor] = int(lies.get(e.actor, 0)) + 1
			if e.data.has("true_role") and e.data.has("bluff"):
				bluffed[e.actor] = str(e.data.bluff)   # a false role claim, said aloud
		elif by.has(e.get("type")) and e.get("data") is Dictionary:
			by[e.type].append(e)
	if by.game_over.is_empty() or by.grimoire.is_empty() or by.case_start.is_empty() or not by.scripted_case.is_empty() or not spoke:
		return {}
	return {"by": by, "lies": lies, "bluffed": bluffed}


static func _facts(found: Dictionary, notes_dir: String) -> Dictionary:
	var by: Dictionary = found.by
	var lies: Dictionary = found.lies
	var over: Dictionary = by.game_over[-1]
	var grim: Dictionary = by.grimoire[0].data
	var summary: Dictionary = by.case_summary[-1].data if not by.case_summary.is_empty() else {}
	var people: Array = []
	var at := {}
	for n in grim.get("npcs", []):
		var known: Array = C.CAST.filter(func(c): return c.id == n.id)
		at[n.id] = {"id": n.id, "name": known[0].name if not known.is_empty() else str(n.id).capitalize(), "role": n.role, "role_text": "",
			"evil": n.align == "evil", "alive": true, "burden": n.get("secret_mod", ""), "claimed": "", "death_cause": "", "death_day": -1,
			"lies": int(lies.get(n.id, 0)), "guess": "", "guess_correct": false}
		people.append(at[n.id])
	var demon: String = str(people.filter(func(p): return C.is_demon(p.role)).map(func(p): return p.id).front()) if people.any(func(p): return C.is_demon(p.role)) else ""
	var first: String = demon
	for pair in [["kill", "target", "demon"], ["execution", "target", "executed"], ["martyr", "actor", "martyr"]]:
		for e in by[pair[0]]:
			if at.has(e[pair[1]]):
				at[e[pair[1]]].merge({"alive": false, "death_cause": pair[2], "death_day": int(e.day)}, true)
	for e in by.turned:
		if at.has(e.target):
			at[e.target].evil = true
	for e in by.freed:
		if at.has(e.target):
			at[e.target].evil = false
	var rose: String = ""
	for e in by.scion:
		if at.has(e.actor):
			at[e.actor].role = at[e.target].role if at.has(e.target) and C.is_demon(at[e.target].role) else "demon"
			rose = e.actor
			demon = e.actor
	# What each of them last claimed, to the town or to you: the last snapshot they were in.
	var last_seen := {}
	for e in by.snapshot:
		for id in e.data.get("npcs", {}):
			var s: Dictionary = e.data.npcs[id]
			if at.has(id) and int(s.get("max_tier", 0)) >= 3:
				at[id].claimed = str(s.get("claim", ""))
				last_seen[id] = int(e.get("seq", -1))
	# One who took a claim back for another and was hanged that evening is in no later snapshot (test_case_archive, Dec 29).
	for e in by.claim_withdrawn:
		if at.has(e.actor) and int(e.get("seq", -1)) > int(last_seen.get(e.actor, -1)) and str(e.data.get("now", "")) != "":
			at[e.actor].claimed = str(e.data.now)
	# A bluff first told the evening they died is in no snapshot (playtest 84166: Dorian the Lamplighter).
	for id in found.bluffed:
		if at.has(id) and at[id].claimed == "":
			at[id].claimed = found.bluffed[id]
	var guesses: Dictionary = summary.get("prediction", {}).get("guesses", {}) if summary.get("prediction") is Dictionary else {}
	for p in people:
		p.role_text = RevealPlan.SCION_TEXT if p.id == rose else C.role_name(p.role)
		var guess: String = str(guesses.get(p.id, {}).get("guess", "")) if guesses.get(p.id) is Dictionary else ""
		if guess != "" and guess != "?":
			p.guess = RevealPlan.GUESS_LINE % RevealPlan.guess_text(guess)
			p.guess_correct = p.evil == (guess == "evil") if guess in ["good", "evil"] else guess == p.role
	var evil: Array = people.filter(func(p): return p.evil)
	var living: Array = people.filter(func(p): return p.alive)
	var script: Dictionary = by.case_script[0].data.get("script", {}) if not by.case_script.is_empty() else ScriptDef.default_script().to_dict()
	var start: Dictionary = by.case_start[0].data
	# A claim taken back was still made: whoever gave up a bluff had used it, as the saved entry counts every public claim (Bailiff, Dec 25).
	var taken_back: Array = by.claim_withdrawn.map(func(e): return [e.actor, str(e.data.get("was", ""))])
	var out := {"schema": Snapshot.SCHEMA, "source": "log", "build": {"version": str(start.get("version", "")), "commit": str(start.get("build", ""))},
		"case_key": CaseNotesStore.key_of(int(start.seed), people.size(), script), "seed": int(start.seed), "population": people.size(),
		"storyteller": Storyteller.setting_key(str(by.storyteller_setting[-1].data.get("setting", "")) if not by.storyteller_setting.is_empty() else Storyteller.DEFAULT_SETTING),
		"good_lies": not by.good_lies.is_empty(),
		"script_kind": "default" if by.case_script.is_empty() else ("dynamic" if str(script.get("name", "")).begins_with("Dynamic") else "custom"), "script": script,
		"won": over.data.get("winner", "") == "good", "day": int(over.day), "ending": str(over.reason),
		"good_alive": living.size() - living.filter(func(p): return p.evil).size(), "good_total": people.size() - evil.size(),
		"evil_alive": living.filter(func(p): return p.evil).size(), "evil_total": evil.size(), "people": people,
		"demon": demon, "first_demon": first, "minions": people.filter(func(p): return C.is_minion(p.role)).map(func(p): return p.id),
		"bluffs": grim.get("bluffs", []).map(func(r): return {"role": r, "used_by": evil.filter(func(p): return p.claimed == r or [p.id, r] in taken_back).map(func(p): return p.id)}),
		"nominations": {"good": 0, "evil": 0}, "votes": {"hang_good": 0, "hang_evil": 0, "spare_good": 0, "spare_evil": 0}, "demon_lookouts": 0,
		"spoiled": bool(summary.get("prediction_spoiled", false)),
		"identified": {"demon": bool(summary.get("demon_identified", false)), "minions": bool(summary.get("minion_identified", false)), "counted": bool(summary.get("prediction_eligible", false))},
		"influence": {}, "notes": _notes(int(start.seed), people.size(), notes_dir)}
	# Turned souls were still good when the votes before it were cast, but the log's order settles that
	# only by day; the few it touches count as they ended.
	for e in by.nomination:
		if e.actor == "player" and at.has(e.target):
			out.nominations["evil" if at[e.target].evil else "good"] += 1
	for e in by.vote_tally:
		if at.has(e.target) and e.data.has("player_yes"):
			out.votes[("hang_" if e.data.player_yes else "spare_") + ("evil" if at[e.target].evil else "good")] += 1
	for e in by.player_vigil:
		var then: String = first if first != "" and (at[first].alive or int(e.day) < at[first].death_day) else demon
		out.demon_lookouts += int(then in e.data.get("seen", []))
	return out


## The case's notes, when one file is plainly its own: the script's part of the key may have changed since.
static func _notes(seed_value: int, size: int, notes_dir: String) -> String:
	if not DirAccess.dir_exists_absolute(notes_dir):
		return ""
	var own: Array = Array(DirAccess.get_files_at(notes_dir)).filter(func(f): return f.begins_with("case_%d_%d_" % [seed_value, size]))
	return FileAccess.get_file_as_string(notes_dir + "/" + own[0]) if own.size() == 1 else ""
