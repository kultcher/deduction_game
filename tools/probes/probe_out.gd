## Shared output for the agency probes (docs/design/npc_reasoning_player_agency_astra.md; the
## step-1 instrumentation Michael approved, Dec 14). Each probe writes JSONL rows with a common key
## so the four leads' records join: seed, build, day, phase, seq, cmd, event, plus the probe's own
## fields. Rows go to logs/probe/<probe>_<seed>.jsonl (or the directory the driver sets).
##
## Probe rules (zero drift): read stored state only. Never call a refresh, a decision roll or the
## world's rng, and never write a ledger, attention or belief. Anything that must recompute works on
## a copy and restores what it touched (as MindVote.would_vote does). A golden capture run with the
## probes loaded must match the baseline at --tol 0.
##
## A probe is any RefCounted with these optional methods, called by tools/autoplay.gd (--probe) and
## tools/probe_replay.gd:
##   begin(g, seed: int, out)            once per game, after the deal; `out` is this file's writer
##   before(g, cmd: String, seq: int)    before each command
##   after(g, cmd: String, reply: String, seq: int)   after each command
##   finish(g)                           once per game, at the end
extends RefCounted

var dir: String = "res://logs/probe"
var seed_v: int = 0
var build: String = ""
var _files: Dictionary = {}


func _init(out_dir: String = "", seed_value: int = 0) -> void:
	if out_dir != "":
		dir = out_dir
	seed_v = seed_value
	build = str(preload("res://sim/build_info.gd").commit()).substr(0, 7)


## The common key for a row at this point in game `g`.
func key(g, seq: int, cmd: String, event: String) -> Dictionary:
	return {"seed": seed_v, "build": build, "day": int(g.w.day), "phase": int(g.w.phase), "seq": seq, "cmd": cmd, "event": event}


## Append `row` (a key() dictionary with the probe's fields merged in) to <probe>_<seed>.jsonl.
func write(probe: String, row: Dictionary) -> void:
	if not _files.has(probe):
		var path: String = ProjectSettings.globalize_path(dir)
		DirAccess.make_dir_recursive_absolute(path)
		var f = FileAccess.open("%s/%s_%d.jsonl" % [path, probe, seed_v], FileAccess.WRITE)
		if f == null:
			push_error("probe_out: cannot write %s/%s_%d.jsonl" % [path, probe, seed_v])
			return
		_files[probe] = f
	_files[probe].store_line(JSON.stringify(row))


func close() -> void:
	for f in _files.values():
		f.flush()
	_files.clear()


## Load probes from a comma-separated list of script paths.
static func load_probes(spec: String) -> Array:
	var out: Array = []
	for path in spec.split(",", false):
		var s = load(path.strip_edges())
		if s == null:
			push_error("probe_out: cannot load probe " + path)
			continue
		out.append(s.new())
	return out
