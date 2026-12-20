## The sweep's belief-model taps (tools/sweep_taps.gd; Lantern, Michael, Dec 20): the vote-gap
## summary's arithmetic, a played game with the taps attached that matches the same game without
## them (random stream, log, executions) and records a row per good ballot that matches the
## voter's stored refresh, and the killer-trace classes.
##   godot --headless --path . --script res://tools/test_sweep_taps.gd
extends SceneTree

const SweepTaps = preload("res://tools/sweep_taps.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")
const Game = preload("res://game/game.gd")

const NPCS = 7
const DAY = 3
const SEARCH = 8

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL: " + label)


func _init() -> void:
	_summary()
	_played()
	print("Sweep taps: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


func _summary() -> void:
	var rows := [
		{"judge": 0.30, "acting": 0.40, "evil": true},
		{"judge": 0.60, "acting": 0.45, "evil": false},
		{"judge": 0.10, "acting": 0.20, "evil": false}]
	var s: Dictionary = SweepTaps.vote_gap(rows)
	check(s.n == 3, "three ballots")
	check(is_equal_approx(s.gap_sum, 0.05) and is_equal_approx(s.abs_gap_sum, 0.35), "signed and absolute gap sums")
	check(s.split == 1 and s.split_acting_higher == 0, "one ballot on opposite sides of even odds, the judge the higher")
	check(s.on_evil.n == 1 and s.on_good.n == 2 and is_equal_approx(s.on_good.acting_sum, 0.65), "split by the nominee's alignment")
	check(SweepTaps.vote_gap([]).n == 0, "no ballots")


## The passive player to the day-DAY meeting (FixtureSeeds.play_to_meeting's loop), with the taps
## attached or not.
func _play(seed_v: int, tapped: bool):
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(seed_v, NPCS)
	if tapped:
		SweepTaps.attach(g)
	var guard := 0
	while g.state != "over" and guard < 600 and not (g.state == "meeting" and g.w.day >= DAY):
		guard += 1
		match g.state:
			"approach": g.command("decline")
			"day": g.command("wait")
			"meeting": g.command("done" if g.town_quiet else "wait")
			"talk": g.command("bye")
			"nomination": g.command("vote no" if g.w.meeting.pending.get("proceeded", false) else "hear")
			"night": g.command("sleep")
			_: break
	return g


func _played() -> void:
	# A setup-only search: the first deal with at least one good ballot by the day-DAY meeting.
	var g = null
	var seed_v := Seeds.SEEDS_FROM
	while seed_v < Seeds.SEEDS_FROM + SEARCH:
		g = _play(seed_v, true)
		if not SweepTaps.vote_gap_rows(g).is_empty():
			break
		g = null
		seed_v += 1
	check(g != null, "found a deal with a good ballot")
	if g == null:
		return
	var plain = _play(seed_v, false)
	check(str(g.w.rng.state) == str(plain.w.rng.state), "seed %d: the taps leave the random stream as it was" % seed_v)
	check(g.w.dlog.entries.size() == plain.w.dlog.entries.size(), "seed %d: and the log" % seed_v)
	check(g.w.executions == plain.w.executions and g.w.day == plain.w.day and g.state == plain.state, "seed %d: and the game's course" % seed_v)
	check(g.influence.events.size() == plain.influence.events.size(), "seed %d: the influence record is kept whole" % seed_v)
	var rows: Array = SweepTaps.vote_gap_rows(g)
	var tallies: Array = g.w.dlog.entries.filter(func(e): return str(e.get("type", "")) == "vote_tally")
	check(not tallies.is_empty(), "seed %d: a tally was logged" % seed_v)
	var ok := true
	for r in rows:
		ok = ok and r.judge >= 0.0 and r.judge <= 1.0 and r.acting >= 0.0 and r.acting <= 1.0 and not g.w.by_id[r.voter].is_evil()
		ok = ok and tallies.any(func(t): return int(t.day) == r.day and str(t.data.get("nominee", "")) == r.nominee and t.data.get("voter_parts", {}).has(r.voter))
	check(ok, "seed %d: %d rows, each a good voter in a logged tally with values in range" % [seed_v, rows.size()])
	print("  seed %d: %d good ballots read; %s" % [seed_v, rows.size(), str(SweepTaps.vote_gap(rows))])
	_traces(g)


## The killer-trace classes on the played game's own scenes. The passive player never searches,
## so each kill scene is marked searched here (inorganic: the search's timing isn't what's
## tested, only the classification).
func _traces(g) -> void:
	var w = g.w
	var expect := {"searched": 0, "seen": 0, "unseen": 0, "no_fit": 0}
	var passers := 0
	for sid in w.scenes:
		var sc: Dictionary = w.scenes[sid]
		var victim = w.by_id.get(str(sc.get("victim", "")))
		if victim == null or str(victim.death_cause) != "demon":
			continue
		sc["searched"] = true
		var killer_id: String = str(sc.get("trace", {}).get("actor", ""))
		for tr in sc.get("traces", []):
			if str(tr.get("trace_family", "")) != "locations":
				continue
			if str(tr.get("actor", "")) != killer_id:
				passers += 1  # a passing night-walker's: not the killer's, not counted
				continue
			var killer = w.by_id[killer_id]
			expect.searched += 1
			var locs: Array = tr.locs
			if killer.work in locs:
				expect.seen += 1
			elif killer.haunts.any(func(l): return l in locs):
				expect.unseen += 1  # before any learned haunt: checked below
			else:
				expect.no_fit += 1
	var got: Dictionary = SweepTaps.killer_traces(g)
	var learned: int = g.known_haunts.size()
	print("  killer traces: %s (expected before learned haunts %s; %d passer traces left out; %d people with learned haunts)" % [str(got), str(expect), passers, learned])
	check(got.searched == expect.searched and got.seen + got.unseen + got.no_fit == got.searched, "every searched killer trace is classed once")
	check(got.no_fit == expect.no_fit and got.seen >= expect.seen and got.seen + got.unseen == expect.seen + expect.unseen,
		"work matches are seen, no-fits agree, and haunt cards only move unseen to seen")
	# A learned haunt for an unseen killer moves that trace to seen. Inorganic: a receipt shaped as
	# the game's own (game_day_night.gd: kind "haunt", "subject": [id]) is added to the profile
	# receipts, since a passive player learns none; what's tested is only that the count reads it.
	for sid in w.scenes:
		for tr in w.scenes[sid].get("traces", []):
			var killer = w.by_id.get(str(tr.get("actor", "")))
			if str(tr.get("trace_family", "")) == "locations" and killer != null and w.scenes[sid].get("searched", false) and str(tr.get("actor", "")) == str(w.scenes[sid].get("trace", {}).get("actor", "")) \
					and not (killer.work in tr.locs) and killer.haunts.any(func(l): return l in tr.locs):
				var hl: String = killer.haunts.filter(func(l): return l in tr.locs)[0]
				g.profile_receipts.append({"kind": "haunt", "subject": [killer.id], "source": "town", "loc": hl, "locs": [hl], "text": "test"})
				var after: Dictionary = SweepTaps.killer_traces(g)
				check(after.seen > got.seen and after.unseen < got.unseen and after.searched == got.searched, "a learned haunt moves an unseen trace to seen")
				g.profile_receipts.pop_back()
				return
