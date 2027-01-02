## Developer trace of everything that happens in a case, including hidden state
## and NPC reasoning. Written as JSONL (machine-readable) and a text transcript.
##
## Entry fields:
##   seq     running number
##   day     day number (0 = setup / first night)
##   phase   phase name
##   type    event type (see README "Dev log" for the list)
##   actor   npc id, "player", "world", or "" if none
##   target  npc id or ""
##   data    free-form dictionary
##   reason  human-readable explanation (the "why")
##   venue   "meeting" while the evening's meeting is open; absent otherwise
extends RefCounted

var entries: Array = []
var _seq = 0
var day = 0
var phase = "Setup"
var in_meeting: bool = false   # the evening's meeting is open (World.begin_meeting, end_meeting)
var live_feed = null

var echo = false  # print each entry to stdout as it is logged

# Opt-in in-memory trace for decision/workshop tests (off by default).
# TRACE_FIELDS and npc_state() remain as static snapshot helpers for golden_capture and tests.
const TRACE_SCHEMA = 1
const TRACE_FIELDS = ["name", "traits", "role", "alignment", "alive", "death_day",
	"death_cause", "poisoned", "secret_mod", "red_herring", "loc",
	"trust", "trust_cap", "trust_at_reconsider", "npc_trust", "suspicion",
	"pressure", "consensus_pressure", "pressed_today", "role_guesses",
	"claimed_role", "claim_public", "max_tier", "told_readings", "secret_known",
	"secret_spread", "secret_spread_by_npc", "beliefs", "info_log", "known_claims",
	"known_secrets", "hearsay", "protect_pref", "believed_roles",
	"discounted", "honesty", "resentments", "ledger", "workshop_state", "cleared", "used_facts"]
var detailed = false
var stream = "real"
# Shared by real/shadow logs; no NPC/world references or RNGs are retained here.
var _trace = {}

func configure_trace(enabled: bool, shared: Dictionary = {}, source: String = "real") -> void:
	detailed = enabled
	stream = source
	_trace = shared
	if detailed and shared.is_empty():
		_trace = {"seq": 0, "next_action": 0, "action": 0, "events": []}

func trace_context() -> Dictionary:
	return _trace

func trace_event(type: String, actor: String = "", target: String = "", data: Dictionary = {}, reason: String = "") -> void:
	if not detailed:
		return
	_trace["seq"] += 1
	_trace["events"].append({"schema": TRACE_SCHEMA, "seq": _trace["seq"],
		"day": day, "phase": phase, "type": type, "actor": actor, "target": target,
		"stream": stream, "action_id": _trace["action"],
		"data": data.duplicate(true), "reason": reason})

## Structured decision records are explanatory; they never mutate replay state.
## Reuse the returned id across start/gate/evaluation/outcome records.
func decision(actor: String, kind: String, stage: String, result, details: Dictionary = {}, target: String = "", decision_id: int = 0) -> int:
	if live_feed != null and live_feed.enabled:
		live_feed.observe(actor, kind, stage, result, details, target, stream, day, phase)
	if not detailed:
		return 0
	if decision_id == 0:
		_trace["next_decision"] = _trace.get("next_decision", 0) + 1
		decision_id = _trace["next_decision"]
	trace_event("decision", actor, target, {"decision_id": decision_id, "kind": kind,
		"stage": stage, "result": result, "details": details})
	return decision_id

func begin_action(label: String, data: Dictionary = {}) -> void:
	if live_feed != null: live_feed.begin_action(label, data)
	if not detailed:
		return
	# Commands are not nested. End any incomplete diagnostic scope explicitly.
	if _trace["action"] != 0:
		end_action("interrupted")
	_trace["next_action"] += 1
	_trace["action"] = _trace["next_action"]
	trace_event("action_begin", "player", "", {"label": label, "context": data})

func end_action(status: String = "complete") -> void:
	if not detailed or _trace["action"] == 0:
		return
	trace_event("action_end", "world", "", {"status": status})
	_trace["action"] = 0

## This is a deep value copy of tracked state, never a simulated/recomputed belief.
static func npc_state(n) -> Dictionary:
	var state = {}
	for field in TRACE_FIELDS:
		var value = n.get(field)
		state[field] = value.duplicate(true) if value is Dictionary or value is Array else value
	return state

func trace_events() -> Array:
	return _trace.get("events", [])

func set_time(d: int, p: String) -> void:
	day = d
	phase = p

func add(type: String, actor: String = "", target: String = "", data: Dictionary = {}, reason: String = "") -> void:
	_seq += 1
	var e = {"seq": _seq, "day": day, "phase": phase, "type": type,
		"actor": actor, "target": target, "data": data.duplicate(true), "reason": reason}
	if in_meeting:
		e["venue"] = "meeting"
	entries.append(e)
	trace_event(type, actor, target, data, reason)
	if echo:
		print(format_entry(e))

## NPC reasoning snapshot. topic examples: "claim", "lie", "vote", "suspicion", "kill_choice".
func think(npc_id: String, topic: String, reason: String, data: Dictionary = {}) -> void:
	if live_feed != null and live_feed.enabled and topic in ["seer_pick", "watch_pick", "warden_pick", "kill_choice", "poison_choice", "breath_choice", "nominate"]:
		live_feed.observe(npc_id, topic, "final choice", reason, data.merged({"gate": "Final choice; preceding rows explain its checks. No additional draw here."}), "", stream, day, phase)
	var d = data.duplicate()
	d["topic"] = topic
	add("think", npc_id, "", d, reason)

func format_entry(e: Dictionary) -> String:
	var head = "[%03d D%d %-9s] %-16s" % [e["seq"], e["day"], e["phase"], e["type"]]
	var who = ""
	if e["actor"] != "":
		who = e["actor"]
		if e["target"] != "":
			who += " -> " + e["target"]
		who += " "
	var line: String = head + " " + who
	if e["reason"] != "":
		line += "| " + e["reason"]
	var d: Dictionary = e["data"]
	if not d.is_empty():
		line += "  " + JSON.stringify(d)
	return line

func to_text() -> String:
	var lines = PackedStringArray()
	for e in entries:
		lines.append(format_entry(e))
	return "\n".join(lines)

func write_files(dir_path: String, base: String) -> Array:
	DirAccess.make_dir_recursive_absolute(dir_path)
	var jsonl_path = dir_path.path_join(base + ".jsonl")
	var txt_path = dir_path.path_join(base + ".txt")
	var f = FileAccess.open(jsonl_path, FileAccess.WRITE)
	if f:
		for e in entries:
			f.store_line(JSON.stringify(e))
		f.close()
	var t = FileAccess.open(txt_path, FileAccess.WRITE)
	if t:
		t.store_string(to_text())
		t.close()
	return [jsonl_path, txt_path]
