## The sweep's source tracker for rapport, credibility and NPC trust (sim/value_tally.gd; Lantern,
## Michael, Dec 20): reasons group as sources, a played game with the tally on matches the same
## game with it off, and the noted changes add up to how far each value actually moved.
##   godot --headless --path . --script res://tools/test_value_tally.gd
extends SceneTree

const ValueTally = preload("res://sim/value_tally.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Game = preload("res://game/game.gd")
const Tuning = preload("res://sim/tuning.gd")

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
	_controlled()


## Each attribution checked through controlled inputs on a real town's people, not on what a deal
## happened to do (Codex on #1150). A town of its own, at its day-2 meeting: the played game above may
## leave fewer than two good souls alive, as it did once evil's bluffs changed (#1308).
func _controlled() -> void:
	ValueTally.on = false
	var found: Dictionary = Seeds.search(2, func(x): return {"ok": true} if x.w.living_good().size() >= 2 else {}, NPCS)
	ValueTally.on = true
	check(not found.is_empty(), "a day-2 town with two living good souls to work with")
	if found.is_empty():
		return
	var g = found.g
	var w = g.w
	var good: Array = w.living_good()
	var l = good[0]
	var o = good[1]
	# NPC trust: a real agreement (Social.agreement_trust) is noted at its actual change.
	ValueTally.reset()
	var was: float = float(l.npc_trust.get(o.id, 0.5))
	l.dialogue_memory.erase("agreed_on_day")
	load("res://sim/social.gd").agreement_trust(w, l, o.id, "test")
	var rows: Dictionary = ValueTally.rows.get("npc_trust", {})
	check(rows.has("agreement") and is_equal_approx(float(rows.agreement[1]), float(l.npc_trust[o.id]) - was), "an agreement is noted at its actual change")
	# Credibility: a scorched sigil counts in full whatever the listener's evidence
	# (Credibility.record_sigil), so the track record has a term. The check's parts add up to its
	# agreement, and the dawn split adds up to the move it makes.
	var Credibility = load("res://game/credibility.gd")
	Credibility.record_sigil(l, o.id, w.day)
	var parts: Dictionary = {}
	var agr = Credibility._agreement(g, l, parts)
	check(agr != null and parts.has("scorched sigil"), "a sigil gives the track record a term")
	if agr != null:
		var sum := 0.0
		for k in parts:
			if k != "_den":
				sum += float(parts[k])
		check(absf(sum / float(parts._den) - float(agr)) < 1e-9, "the parts add up to the agreement")
		var old: float = l.credibility
		var target: float = 0.5 + Tuning.Trust.CRED_SPAN * float(agr) - load("res://game/demon_declaration.gd").dawn_offset(w)
		var value: float = clampf(old + (target - old) * Tuning.Trust.CRED_STEP, Tuning.Trust.CRED_MIN, Tuning.Trust.CRED_MAX)
		ValueTally.reset()
		Credibility._note_dawn(g, parts, old, value)
		check(absf(_sum("credibility") - (value - old)) < 1e-9 and ValueTally.rows.credibility.has("track record: scorched sigil"), "the dawn split adds up to the move, by claim kind")
	# The curse lifting: a freed soul's restored values are noted (Codex on #1150). Inorganic: the
	# snapshot a Revenant turn takes is taken here and the values moved by hand, since this deal
	# has no Revenant; only the restore's attribution is tested.
	var Mind = load("res://sim/mind.gd")
	l.pre_turn_snapshot = Mind.capture_pre_turn_snapshot(w, l)
	var snap_trust: float = l.trust
	var snap_npc: float = float(l.npc_trust.get(o.id, 0.5))
	l.trust = clampf(l.trust - 0.1, 0.0, 1.0)
	l.npc_trust[o.id] = clampf(snap_npc - 0.2, 0.0, 1.0)
	var moved_trust: float = l.trust - snap_trust
	var moved_npc: float = float(l.npc_trust[o.id]) - snap_npc
	ValueTally.reset()
	Mind.restore_pre_turn_snapshot(w, l)
	var lifted_r: Array = ValueTally.rows.get("rapport", {}).get("the curse lifted (restored)", [0, 0.0, 0.0])
	var lifted_n: Array = ValueTally.rows.get("npc_trust", {}).get("the curse lifted (restored)", [0, 0.0, 0.0])
	check(is_equal_approx(float(lifted_r[1]), -moved_trust) and is_equal_approx(float(lifted_n[1]), -moved_npc), "the curse lifting is noted at what it restores")
