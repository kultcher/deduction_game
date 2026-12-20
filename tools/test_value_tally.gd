## The sweep's source tracker for rapport, credibility and NPC trust (sim/value_tally.gd; Lantern,
## Michael, Dec 20): reasons group as sources, a played game with the tally on matches the same
## game with it off, and the noted changes add up to how far each value actually moved.
##   godot --headless --path . --script res://tools/test_value_tally.gd
extends SceneTree

const ValueTally = preload("res://sim/value_tally.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Game = preload("res://game/game.gd")

const NPCS = 7
const DAY = 4

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL: " + label)


func _init() -> void:
	_keys()
	_played()
	ValueTally.on = false
	print("Value tally: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _keys() -> void:
	var w = {"by_id": {"agnes": true}}
	check(ValueTally.reason_key(w, "pressed again about night 2, when they were home") == "pressed again about night #, when they were home", "numbers group")
	check(ValueTally.reason_key(w, "the Demonologist kept their word (vote against agnes)") == "the Demonologist kept their word", "parentheses drop")
	check(ValueTally.reason_key(w, "grief: the Demonologist nominated agnes") == "grief: the Demonologist nominated <someone>", "names drop")
	ValueTally.on = false
	ValueTally.reset()
	ValueTally.note("rapport", "x", 0.1)
	check(ValueTally.rows.is_empty(), "nothing is noted while off")


## A player who only waits and votes yes on every nomination (a yes is a claim on the track
## record) to the day-DAY meeting, with the tally on or off. Returns the game and each
## NPC's values right after the deal.
func _play(seed_v: int, tally: bool) -> Array:
	ValueTally.on = tally
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(seed_v, NPCS)
	ValueTally.reset()  # as the sweep does: the deal's own social seeding is the starting state
	var start := {}
	for n in g.w.npcs:
		start[n.id] = {"trust": n.trust, "cred": n.credibility, "npc": n.npc_trust.duplicate()}
	var guard := 0
	while g.state != "over" and guard < 600 and not (g.state == "meeting" and g.w.day >= DAY):
		guard += 1
		match g.state:
			"approach": g.command("decline")
			"day": g.command("wait")
			"meeting": g.command("done" if g.town_quiet else "wait")
			"talk": g.command("bye")
			"nomination": g.command("vote yes" if g.w.meeting.pending.get("proceeded", false) else "hear")  # a yes is a claim on the record, so credibility moves
			"night": g.command("sleep")
			_: break
	return [g, start]


func _sum(kind: String) -> float:
	var t := 0.0
	for src in ValueTally.rows.get(kind, {}):
		t += float(ValueTally.rows[kind][src][1])
	return t


func _played() -> void:
	var seed_v: int = Seeds.SEEDS_FROM
	var off: Array = _play(seed_v, false)
	var on: Array = _play(seed_v, true)
	var g = on[0]
	var plain = off[0]
	check(str(g.w.rng.state) == str(plain.w.rng.state), "seed %d: the tally leaves the random stream as it was" % seed_v)
	check(g.w.dlog.entries.size() == plain.w.dlog.entries.size() and g.w.executions == plain.w.executions and g.w.day == plain.w.day, "seed %d: and the log and the game's course" % seed_v)
	var same := true
	for n in g.w.npcs:
		var m = plain.w.by_id[n.id]
		same = same and n.trust == m.trust and n.credibility == m.credibility and n.npc_trust == m.npc_trust
	check(same, "seed %d: every NPC's rapport, credibility and trust in others end the same" % seed_v)
	# The notes add up to the actual movement (good NPCs; an evil soul's values are its cover's).
	var start: Dictionary = on[1]
	var d_trust := 0.0
	var d_cred := 0.0
	var d_npc := 0.0
	for n in g.w.npcs:
		d_trust += n.trust - float(start[n.id].trust)
		d_cred += n.credibility - float(start[n.id].cred)
		for k in n.npc_trust:
			d_npc += float(n.npc_trust[k]) - float(start[n.id].npc.get(k, 0.5))
	print("  seed %d: rapport noted %+.4f, moved %+.4f; credibility noted %+.4f, moved %+.4f; NPC trust noted %+.4f, moved %+.4f" % [
		seed_v, _sum("rapport"), d_trust, _sum("credibility"), d_cred, _sum("npc_trust"), d_npc])
	for kind in ValueTally.rows:
		var srcs: Array = ValueTally.rows[kind].keys()
		print("    %s: %s" % [kind, ", ".join(PackedStringArray(srcs.map(func(s): return "%s %d/%+.3f" % [s, ValueTally.rows[kind][s][0], ValueTally.rows[kind][s][1]])))])
	check(absf(_sum("rapport") - d_trust) < 1e-6, "seed %d: rapport's sources add up to its movement" % seed_v)
	check(absf(_sum("credibility") - d_cred) < 1e-6, "seed %d: credibility's sources add up to its movement" % seed_v)
	check(absf(_sum("npc_trust") - d_npc) < 1e-6, "seed %d: NPC trust's sources add up to its movement" % seed_v)
	check(not ValueTally.rows.get("npc_trust", {}).is_empty(), "seed %d: NPC trust moved and was noted" % seed_v)
	check(ValueTally.rows.get("credibility", {}).keys().any(func(k): return str(k).begins_with("track record: voted to hang")), "seed %d: credibility's move is split by claim kind" % seed_v)
