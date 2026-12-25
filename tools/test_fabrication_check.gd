## Evil fabrications check what's already public (BACKLOG [decided], playtest 26532).
## Rebuilds 26532's shape: a good Archivist ("Lian"), killed by the Demon, publicly read
## "Greta or <liar> is the <liar's role>"; the liar, bluffing Magistrate, would report
## "Greta and Lian shared an alignment", which clears Greta and leaves the liar.
extends SceneTree
const Game = preload("res://game/game.gd")
const FabricationCheck = preload("res://sim/fabrication_check.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error(label)
		print("FAIL: " + label)

func _init() -> void:
	_the_26532_shape()
	_harmless_fabrication_passes()
	_notice_follows_insight()
	_switch_off()
	_better_lie()
	_held_day_reading_keeps_phase()
	_rework_can_ask_again()
	_impossible_record_doesnt_block()
	_reworked_reason_keeps_motive()
	_reveal_lists_what_was_told()
	_motives_use_names()
	_recheck_before_telling()
	_recheck_misses_for_good()
	_heard_lie_only_goes_quiet()
	_asked_it_answers()
	_made_bad_still_answers()
	_blames_its_gift()
	_approach_leaves_it_out()
	_good_self_lets_go()
	_good_self_unclears()
	_committed_without_telling()
	_no_one_left_to_frame()
	print("Fabrication check: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## A 10-NPC game at day 2 with Lian's public Archivist reading and his Demon death.
func _setup(seed_v: int = 4242) -> Dictionary:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(seed_v, 10)
	var w = g.w
	w.day = 2
	var liar = w.minion()
	var goods: Array = w.living_good()
	var lian = goods[0]
	var greta = goods[1]
	for p in w.npcs:
		p.info_log = []
	lian.role = "archivist"
	lian.info_log.append({"role": "archivist", "day": 0, "data": {"pair": [greta.id, liar.id], "role": liar.role}, "shared": true, "true": true})
	lian.alive = false
	w.public_event("demon_death", [lian.id], "town")
	return {"g": g, "w": w, "liar": liar, "lian": lian, "greta": greta, "goods": goods}

func _magistrate(a: String, b: String, same: bool) -> Dictionary:
	return {"role": "magistrate", "day": 2, "data": {"nominator": a, "nominee": b, "same": same}, "text": "probe", "fake": true}

func _the_26532_shape() -> void:
	var s: Dictionary = _setup()
	var a: Dictionary = FabricationCheck.assess(s.w, s.liar, _magistrate(s.greta.id, s.lian.id, true))
	print("  26532 shape: lift %s on %s (before %s, after %s)" % [str(a.get("lift")), str(a.get("who")), str(a.get("before", {}).get(s.liar.id)), str(a.get("after", {}).get(s.liar.id))])
	_check(not a.is_empty(), "the 26532 fabrication can be judged")
	_check(float(a.get("lift", 0.0)) > Tuning.Evil.FABRICATION_CHECK_MARGIN and a.get("who", "") == s.liar.id,
		"Greta-and-Lian-same lifts the liar past the margin (%s)" % str(a))

func _harmless_fabrication_passes() -> void:
	var s: Dictionary = _setup()
	var x = s.goods[2]
	var y = s.goods[3]
	var a: Dictionary = FabricationCheck.assess(s.w, s.liar, _magistrate(x.id, y.id, true))
	print("  harmless: lift %s" % str(a.get("lift")))
	_check(float(a.get("lift", 1.0)) <= Tuning.Evil.FABRICATION_CHECK_MARGIN, "two unrelated good people 'same' doesn't incriminate (%s)" % str(a.get("lift")))
	var r: Dictionary = FabricationCheck.vet(s.w, s.liar, _magistrate(x.id, y.id, true), func(): return [])
	_check(r.outcome == "ok", "a harmless fabrication is told as is")

## A sharp liar mostly notices; a careless one mostly slips. Noticed with nothing safer to
## say, it holds the reading back.
func _notice_follows_insight() -> void:
	var counts: Dictionary = {}
	for insight in [0.0, 1.0]:
		var c: Dictionary = {"slipped": 0, "held": 0, "reworked": 0, "ok": 0}
		for sd in range(1, 41):
			var s: Dictionary = _setup()
			s.liar.traits["insight"] = insight
			s.w.rng.seed = sd
			var r: Dictionary = FabricationCheck.vet(s.w, s.liar, _magistrate(s.greta.id, s.lian.id, true), func(): return [])
			c[r.outcome] += 1
		counts[insight] = c
	print("  insight 0: %s; insight 1: %s" % [str(counts[0.0]), str(counts[1.0])])
	_check(counts[0.0].reworked == 0 and counts[1.0].reworked == 0, "no rework offered, so none happens")
	_check(counts[0.0].slipped > counts[1.0].slipped, "the careless slip more often than the sharp")
	_check(counts[0.0].slipped > 0, "a careless liar still slips sometimes")
	_check(counts[1.0].held > counts[1.0].slipped, "a sharp liar mostly holds it back")
	# A safe alternative is taken.
	var s2: Dictionary = _setup()
	s2.liar.traits["insight"] = 1.0
	var reworked: int = 0
	for sd in range(1, 21):
		s2.w.rng.seed = sd
		var alt: Dictionary = _magistrate(s2.goods[2].id, s2.goods[3].id, true)
		var r2: Dictionary = FabricationCheck.vet(s2.w, s2.liar, _magistrate(s2.greta.id, s2.lian.id, true), func(): return [{"entry": alt.duplicate(true), "why": "test alternative"}])
		if r2.outcome == "reworked":
			reworked += 1
			_check(r2.entry.data.nominator == s2.goods[2].id, "the reworked reading is the safe one")
	_check(reworked > 0, "noticed with a safe alternative, it reworks")

func _switch_off() -> void:
	var s: Dictionary = _setup()
	FabricationCheck.enabled = false
	var r: Dictionary = FabricationCheck.vet(s.w, s.liar, _magistrate(s.greta.id, s.lian.id, true), func(): return [])
	FabricationCheck.enabled = true
	_check(r.outcome == "ok", "with the check off, everything is told as is")

## A noticed reading becomes a better lie from the role's own alternatives: the 26532
## Magistrate "same" is swapped for "different", which points at nobody on the team
## (Michael, Nov 17). Every role's alternatives carry text that matches their data.
func _better_lie() -> void:
	var s: Dictionary = _setup()
	s.liar.traits["insight"] = 1.0
	var mag = C.role_def("magistrate")
	var first: Dictionary = _magistrate(s.greta.id, s.lian.id, true)
	var reworked: int = 0
	for sd in range(1, 21):
		s.w.rng.seed = sd
		var r: Dictionary = FabricationCheck.vet(s.w, s.liar, first.duplicate(true), func():
			return mag.bluff_alternatives(s.w, s.liar, s.w.evil_plan, "", null, first).map(func(a): return {"entry": a.entry.merged({"role": "magistrate", "day": 2}, true), "why": a.why}), "")
		if r.outcome == "reworked":
			reworked += 1
			_check(r.entry.data.same == false and "did not share" in r.entry.text, "the better lie is 'did not share', worded to match (%s)" % r.entry.text)
	print("  26532 better lie: reworked %d of 20 (insight 1)" % reworked)
	_check(reworked > 0, "a sharp liar finds the better lie")

func _rework_can_ask_again() -> void:
	# Every role with alternatives words them to match their data, and none names the teller.
	var s: Dictionary = _setup()
	var w = s.w
	var n = s.liar
	var goods: Array = s.goods
	var samples: Dictionary = {
		"seer": {"pair": [goods[2].id, w.demon().id], "yes": true},
		"dowser": {"group": [goods[2].id, goods[3].id, w.demon().id], "count": 1, "block": goods[2].home_block},
		"archivist": {"pair": [goods[2].id, w.demon().id], "role": "poisoner"},
		"clerk": {"pair": [goods[2].id, w.demon().id], "role": "seer"},
		"executor": {"target": w.demon().id, "assigned": true},
		"surveyor": {"block": goods[2].home_block, "same": false},
		"lamplighter": {"count": 2},
	}
	for role in samples:
		var alts: Array = C.role_def(role).bluff_alternatives(w, n, w.evil_plan, "", null, {"role": role, "data": samples[role]})
		_check(not alts.is_empty(), "%s offers alternatives" % role)
		for a in alts:
			var d: Dictionary = a.entry.data
			_check(str(a.entry.get("text", "")) != "" and not (n.id in d.get("pair", [])) and str(d.get("target", "")) != n.id, "%s alternative is worded and never names the teller (%s)" % [role, a.entry.text])

## A held day reading (a Dowser's) reworked on the night pass keeps its day and phase, so
## its alternatives are judged as the same daytime observation (Codex P2 on #193).
func _held_day_reading_keeps_phase() -> void:
	var s: Dictionary = _setup()
	var w = s.w
	w.phase = C.NIGHT
	var Evil = load("res://sim/evil.gd")
	var held: Dictionary = {"role": "dowser", "day": 1, "phase": 1, "data": {"group": [s.goods[2].id, s.goods[3].id], "count": 1, "block": s.goods[2].home_block}, "text": "probe"}
	var alts: Array = Evil._alternatives(w, s.liar, C.role_def("dowser"), w.evil_plan, s.liar, held, true).call()
	_check(not alts.is_empty(), "a held Dowser reading has alternatives")
	for a in alts:
		_check(int(a.entry.get("day", -1)) == 1 and int(a.entry.get("phase", -1)) == 1, "an alternative keeps day 1, phase 1 (got day %s, phase %s)" % [str(a.entry.get("day")), str(a.entry.get("phase"))])
	var night_e: Dictionary = {"role": "magistrate", "day": 2, "data": {"nominator": s.greta.id, "nominee": s.lian.id, "same": true}, "text": "probe"}
	for a in Evil._alternatives(w, s.liar, C.role_def("magistrate"), w.evil_plan, s.liar, night_e, false).call():
		_check(not a.entry.has("phase"), "a night reading's alternative stays a night reading")

## Steward A1 (Nov 17): a public record that already fits no world says nothing about the
## new lie, so it can't be judged and goes out; only a lie that itself can't stand beside
## the record counts as the largest lift on the teller.
func _impossible_record_doesnt_block() -> void:
	var team: Array = ["e1", "e2"]
	_check(FabricationCheck.lift_of({}, {"e1": 0.9}, team, "e1").is_empty(), "an impossible record before the lie: can't judge")
	_check(FabricationCheck.lift_of({}, {}, team, "e1").is_empty(), "impossible before and after: still can't judge")
	var imp: Dictionary = FabricationCheck.lift_of({"e1": 0.2, "e2": 0.3}, {}, team, "e1")
	_check(imp.get("impossible", false) and float(imp.lift) == 1.0 and imp.who == "e1", "a lie that itself breaks the record is the largest lift on the teller")
	var ok: Dictionary = FabricationCheck.lift_of({"e1": 0.2, "e2": 0.3}, {"e1": 0.25, "e2": 0.6}, team, "e1")
	_check(ok.who == "e2" and is_equal_approx(float(ok.lift), 0.3), "otherwise the biggest rise on the team (%s)" % str(ok))

## Steward A2-A3: a reworked reading keeps the motive it was made for, adds why it changed,
## by name; the alternatives' own reasons (raw ids) don't replace it.
func _reworked_reason_keeps_motive() -> void:
	var s: Dictionary = _setup()
	s.liar.traits["insight"] = 1.0
	var mag = C.role_def("magistrate")
	var first: Dictionary = _magistrate(s.greta.id, s.lian.id, true)
	var got: Dictionary = {}
	for sd in range(1, 21):
		s.w.rng.seed = sd
		var r: Dictionary = FabricationCheck.vet(s.w, s.liar, first.duplicate(true), func():
			return mag.bluff_alternatives(s.w, s.liar, s.w.evil_plan, "", null, first).map(func(a): return {"entry": a.entry.merged({"role": "magistrate", "day": 2}, true), "why": a.why}), "")
		if r.outcome == "reworked":
			got = r
			break
	_check(not got.is_empty(), "a reworked case to look at")
	if got.is_empty():
		return
	var note: String = str(got.get("note", ""))
	_check(s.w.by_id[got.who].name in note and not (got.who in note.replace(s.w.by_id[got.who].name, "")), "the note names who it would have pointed at, by name (%s)" % note)
	_check("so it told this one instead" in note, "the note says why it was changed (%s)" % note)

## Steward A2: the end-of-game reveal lists the fabrications actually told. In played games,
## every `fake_info` entry is one of the liar's readings as it went out (not a version held
## back and later reworked), and none of their reasons carries the alternatives' raw ids.
func _reveal_lists_what_was_told() -> void:
	var listed: int = 0
	var reworked: int = 0
	for seed_v in range(FixtureSeeds.SEEDS_FROM, FixtureSeeds.SEEDS_FROM + 8):
		var g = FixtureSeeds.play_to_meeting(seed_v, 4, 7)
		if g == null:
			continue
		for e in g.w.dlog.entries:
			if e["type"] != "fake_info":
				continue
			listed += 1
			var m = g.w.by_id.get(e["actor"])
			var text: String = str(e["data"].get("text", ""))
			_check(m != null and m.info_log.any(func(x): return str(x.get("text", "")) == text), "seed %d: the reveal's '%s' is a reading %s told" % [seed_v, text, e["actor"]])
			var why: String = str(e["data"].get("why", ""))
			if "told this one instead" in why:
				reworked += 1
			_check(not ("names [" in why or "instead\"" in why), "seed %d: no raw-id reason in the reveal (%s)" % [seed_v, why])
			var re := RegEx.new()
			re.compile("\\b[a-z][a-z0-9_]*\\b")
			var ids_left: Array = re.search_all(why).map(func(m): return m.get_string()).filter(func(t): return g.w.by_id.has(t) and t != g.w.by_id[t].name)
			_check(ids_left.is_empty(), "seed %d: the motive names people, not ids (%s; ids %s)" % [seed_v, why, str(ids_left)])
	print("  reveal: %d fabrications listed, %d of them reworked" % [listed, reworked])
	_check(listed > 0, "some fabrications were told in these games")

## Steward A3: a motive's ids become names, whole words only.
func _motives_use_names() -> void:
	var s: Dictionary = _setup()
	var Evil = load("res://sim/evil.gd")
	var a = s.goods[2]
	var b = s.goods[3]
	var got: String = Evil.named(s.w, "the dead Seer %s 'cleared' the demon %s; names [\"%s\", \"%s\"] instead" % [a.id, b.id, a.id, b.id])
	_check(got == "the dead Seer %s 'cleared' the demon %s; names [\"%s\", \"%s\"] instead" % [a.name, b.name, a.name, b.name], "ids become names (%s)" % got)
	_check(Evil.named(s.w, "the dead Seer reported same=true") == "the dead Seer reported same=true", "other words are left alone")

## The 26532 shape with the damage done late (Michael, Dec 10): the liar, out as the Magistrate,
## makes up "Greta and Lian the same" while Lian's Archivist reading is still private, so it
## passes. Then Lian's reading comes out, and the lie would clear Greta and leave the liar.
func _late_damage(insight: float, sd: int) -> Dictionary:
	var Evil = load("res://sim/evil.gd")
	var s: Dictionary = _setup()
	var w = s.w
	var n = s.liar
	s.lian.info_log[0]["shared"] = false
	n.traits["insight"] = insight
	w.evil_plan["bluffs"][n.id] = "magistrate"
	n.claimed_role = "magistrate"
	n.claim_public = true
	w.public_claims.append({"day": w.day, "who": n.id, "role": "magistrate"})
	w.rng.seed = sd
	var e: Dictionary = _magistrate(s.greta.id, s.lian.id, true)
	e["why"] = "evil fabrication: test motive"
	var r: Dictionary = FabricationCheck.vet(w, n, e, func(): return [])
	Evil._mark_fake(e)
	n.info_log.append(e)
	w.dlog.add("fake_info", n.id, "", e.duplicate(true), "prepares")
	s["made"] = r.outcome
	s["e"] = e
	return s

func _lian_speaks(s: Dictionary) -> void:
	s.lian.info_log[0]["shared"] = true

## Something else comes out that has nothing to do with the lie: a real Lamplighter's count.
func _lamplighter_speaks(s: Dictionary, night: int) -> void:
	var lamp = s.goods[4]
	lamp.role = "lamplighter"
	lamp.info_log.append({"role": "lamplighter", "day": night, "data": {"count": 2}, "shared": true, "true": true})

## Nothing public has changed: no second look. Once it has, a sharp liar changes the lie before
## telling it, in place, and the reveal lists the version it will tell.
func _recheck_before_telling() -> void:
	var Evil = load("res://sim/evil.gd")
	var reworked: int = 0
	for sd in range(1, 13):
		var s: Dictionary = _late_damage(1.0, sd)
		var w = s.w
		var n = s.liar
		_check(s.made == "ok", "seed %d: made while Lian's reading was private, it passes (%s)" % [sd, s.made])
		var before: String = str(n.info_log)
		Evil.recheck_lies(w, n)
		_check(str(n.info_log) == before, "seed %d: nothing new in public, nothing looked at again" % sd)
		_lian_speaks(s)
		Evil.recheck_lies(w, n)
		_check(n.info_log.size() == 1 and n.info_log[0].fake and not n.info_log[0].shared and int(n.info_log[0].day) == 2, "seed %d: still the one untold reading for that night" % sd)
		if str(n.info_log[0].vet.outcome) != "reworked":
			continue
		reworked += 1
		var now: Dictionary = n.info_log[0]
		_check(now.data.same == false and "did not share" in now.text, "seed %d: told differently, worded to match (%s)" % [sd, now.text])
		_check("test motive" in now.why and "so it told this one instead" in now.why, "seed %d: keeps its motive and says why it changed (%s)" % [sd, now.why])
		var listed: Array = w.dlog.entries.filter(func(x): return x["type"] == "fake_info" and x["actor"] == n.id and int(x["data"].get("day", -1)) == 2)
		_check(listed.size() == 1 and str(listed[0].data.text) == str(now.text), "seed %d: the reveal lists the version it will tell" % sd)
		_check(not now.get("quiet", false), "seed %d: a changed lie is free to tell" % sd)
	print("  late damage: changed before telling in %d of 12 (insight 1)" % reworked)
	_check(reworked >= 6, "a sharp liar mostly changes a lie the public record has undone (%d of 12)" % reworked)

## A careless liar that misses it doesn't get another chance each time something new comes out.
func _recheck_misses_for_good() -> void:
	var Evil = load("res://sim/evil.gd")
	var slipped: int = 0
	for sd in range(1, 13):
		var s: Dictionary = _late_damage(0.0, sd)
		_lian_speaks(s)
		Evil.recheck_lies(s.w, s.liar)
		if str(s.liar.info_log[0].vet.outcome) != "slipped":
			continue
		slipped += 1
		for nd in [0, 1]:
			_lamplighter_speaks(s, nd)
			Evil.recheck_lies(s.w, s.liar)
		_check(str(s.liar.info_log[0].vet.outcome) == "slipped" and s.liar.info_log[0].data.same == true, "seed %d: a slip stays a slip" % sd)
	_check(slipped > 0, "a careless liar still slips sometimes (%d of 12)" % slipped)

## Once the player has heard it, it can't be changed; a sharp liar doesn't volunteer it to the town.
func _heard_lie_only_goes_quiet() -> void:
	var Evil = load("res://sim/evil.gd")
	var MM = load("res://sim/mind_meeting.gd")
	var quiet: int = 0
	for sd in range(1, 13):
		var s: Dictionary = _late_damage(1.0, sd)
		s.liar.told_readings = 1
		_lian_speaks(s)
		var lines: Array = []
		var facts: Array = []
		MM._go_public(s.w, s.liar, lines, facts)
		var e: Dictionary = s.liar.info_log[0]
		_check(e.data.same == true and str(e.vet.outcome) in ["held", "slipped"], "seed %d: a reading the player has heard never changes (%s)" % [sd, str(e.vet)])
		_check(e.shared == (str(e.vet.outcome) == "slipped"), "seed %d: not volunteered to the town unless it slipped (%s)" % [sd, str(e.vet)])
		if e.get("quiet", false):
			quiet += 1
			_lamplighter_speaks(s, 1)
			MM._go_public(s.w, s.liar, lines, facts)
			_check(not e.shared, "seed %d: having noticed, it doesn't slip later" % sd)
	_check(quiet >= 6, "a sharp liar mostly keeps quiet about it (%d of 12)" % quiet)

## Keeping quiet is only an omission (Michael, Dec 11): called on, pressed at the podium or asked by
## the player, a liar discloses as anyone would, even a lie with nothing better to put in its place.
func _asked_it_answers() -> void:
	var Evil = load("res://sim/evil.gd")
	var MM = load("res://sim/mind_meeting.gd")
	var asks: Dictionary = {
		"called on": func(s): load("res://sim/mind_call_on.gd").respond(s.w, s.liar),
		"pressed at the podium": func(s): load("res://sim/mind_podium.gd").press_readings(s.w, s.liar),
		"asked by the player": func(s): load("res://sim/mind_answers.gd").answer_gift(s.w, s.liar, 4),
		"coming out with its gift": func(s):
			s.liar.claim_public = false
			MM._go_public(s.w, s.liar, [], []),
	}
	for how in asks:
		var found: bool = false
		for sd in range(1, 13):
			var s: Dictionary = _late_damage(1.0, sd)
			var n = s.liar
			n.trust = 0.9
			# Hinted at already, so it can't be changed.
			n.hints[s.goods[2].id] = {"day": 2, "src": load("res://sim/mind.gd").info_eid(n.id, n.info_log[0])}
			_lian_speaks(s)
			MM._go_public(s.w, n, [], [])
			if not n.info_log[0].get("quiet", false):
				continue
			found = true
			_check(not n.info_log[0].shared, "%s: unasked, it leaves the reading out" % how)
			asks[how].call(s)
			_check(n.info_log[0].shared or n.told_readings == 1, "%s: it tells the reading" % how)
			_check(n.info_log[0].data.same == true, "%s: the same one it hinted at" % how)
			break
		_check(found, "%s: a liar keeping quiet to ask" % how)

## A lie already bad when it's made at night is in its log too, kept quiet: not volunteered, off the
## reveal until somebody hears it, and told when asked (Michael, Dec 11).
func _made_bad_still_answers() -> void:
	var MM = load("res://sim/mind_meeting.gd")
	var s: Dictionary = _late_damage(1.0, 1)
	var w = s.w
	var n = s.liar
	_lian_speaks(s)
	var e: Dictionary = n.info_log[0]
	w.dlog.entries = w.dlog.entries.filter(func(x): return x["type"] != "fake_info")
	e["vet"] = {"outcome": "held", "lift": 1.0, "who": n.id, "record": FabricationCheck.record_key(w)}
	e.merge({"quiet": true, "unlisted": true, "hold_until": w.day + 1}, true)
	var listed := func() -> int: return w.dlog.entries.filter(func(x): return x["type"] == "fake_info" and x["actor"] == n.id).size()
	MM._go_public(w, n, [], [])
	_check(not e.shared and listed.call() == 0, "unasked, a lie made bad isn't told or listed")
	load("res://sim/mind_podium.gd").press_readings(w, n)
	_check(e.shared and listed.call() == 1, "asked, it's told, and the reveal lists it (%d)" % listed.call())

## Made to tell one, a liar blames its gift about half the time: the reading is told either way, the
## town hears it only when the town asked, and it's one flip per reading.
func _blames_its_gift() -> void:
	var Evil = load("res://sim/evil.gd")
	var Podium = load("res://sim/mind_podium.gd")
	var Answers = load("res://sim/mind_answers.gd")
	var blamed: int = 0
	var asked: int = 0
	for sd in range(1, 41):
		var s: Dictionary = _late_damage(1.0, sd)
		var w = s.w
		var n = s.liar
		n.trust = 0.9
		_check(Evil.gift_turn_possible(w), "seed %d: a turned gift is possible on this script" % sd)
		_lian_speaks(s)
		n.info_log[0]["quiet"] = true
		n.info_log[0]["vet"] = {"outcome": "held", "record": FabricationCheck.record_key(w)}
		var doubts := func() -> int: return w.public_log.filter(func(ev): return ev["kind"] == "self_doubt" and ev["by"] == n.id).size()
		asked += 1
		if sd % 2 == 0:
			Podium.press_readings(w, n)
			_check(n.info_log[0].shared and doubts.call() == (0 if n.gift_doubt.is_empty() else 1), "seed %d: told to the town, with the excuse said there if it makes it" % sd)
		else:
			Answers.answer_gift(w, n, 4)
			_check(n.told_readings == 1 and doubts.call() == 0, "seed %d: told to the player, and the town hears nothing" % sd)
			var first: bool = n.gift_doubt.is_empty()
			Answers.answer_gift(w, n, 4)
			_check(n.gift_doubt.is_empty() == first, "seed %d: asked again, no second flip" % sd)
			Podium.press_readings(w, n)
			_check(doubts.call() == (0 if first else 1), "seed %d: what it told the player, it tells the town when the town asks" % sd)
		if not n.gift_doubt.is_empty():
			blamed += 1
	print("  made to tell a quiet lie: blamed its gift %d of %d" % [blamed, asked])
	_check(blamed >= 10 and blamed <= 30, "about half blame the gift (%d of %d)" % [blamed, asked])
	var none: Dictionary = _late_damage(1.0, 1)
	var sc = load("res://sim/script_def.gd").new()
	sc.minions.assign(["spy"])
	sc.secrets.assign(["marked"])
	none.w.case_script = sc
	var ever: bool = false
	for _i in range(20):
		none.liar.info_log[0].erase("blame_rolled")
		ever = ever or Evil.blames_turned_gift(none.w, none.liar, none.liar.info_log[0])
	_check(not ever, "never where no gift can be turned")

## Seeking the player out with its readings isn't being asked: it stops at the one it's keeping quiet,
## without a refusal that would give it away, and tells the rest when asked (Codex on #916).
func _approach_leaves_it_out() -> void:
	var s: Dictionary = _late_damage(1.0, 1)
	var w = s.w
	var n = s.liar
	n.trust = 0.9
	_lian_speaks(s)
	var bad: Dictionary = n.info_log[0]
	var first: Dictionary = bad.duplicate(true)
	first["data"]["pair"] = [s.goods[2].id, s.goods[3].id]
	var last: Dictionary = first.duplicate(true)
	first["day"] = 0
	bad["day"] = 1
	last["day"] = 2
	for e in [first, bad, last]:
		e["vet"] = {"outcome": "held" if is_same(e, bad) else "ok", "record": FabricationCheck.record_key(w)}
	bad["quiet"] = true
	n.info_log = [first, bad, last]
	var r: Dictionary = load("res://sim/social_approaches.gd").approach_open(w, n, "news")
	_check(n.told_readings == 1, "unasked, it stops before the one it's keeping quiet (told %d)" % n.told_readings)
	_check(not r.facts.any(func(f): return f.get("kind", "") == "refusal"), "and says nothing of holding any back")
	_check(n.gift_doubt.is_empty() and not bad.get("heard", false), "nobody has heard the quiet one")
	_check(not n.told_to.has("player|approached:1") and not n.told_to.has("player|approached:2"), "what it left out can still bring it back later")
	load("res://sim/mind_answers.gd").answer_gift(w, n, 4)
	_check(n.told_readings == 3 and bad.get("heard", false), "asked, it tells them all (told %d)" % n.told_readings)

## A quiet lie dropped by the liar's good self is gone from its suspicions at once, even while a
## meeting puts refreshes off (Codex on #916).
func _good_self_lets_go() -> void:
	var Mind = load("res://sim/mind.gd")
	var s: Dictionary = _late_damage(1.0, 1)
	var w = s.w
	var n = s.liar
	Mind.update_from_own_info(w)
	var sh = n.shadow
	_check(sh != null and sh.info_log.any(func(e): return e.get("fake", false)), "its good self took the lie as its own reading")
	if sh == null:
		return
	w.defer_beliefs = true
	n.info_log[0]["quiet"] = true
	Mind.shadow_hold_own_info(w, n, n.info_log[0], false)
	_check(not sh.info_log.any(func(e): return e.get("fake", false)), "kept quiet, its good self drops it")
	_check(not w.pending_beliefs.any(func(p): return is_same(p[0], sh)), "with no refresh left waiting")
	var after: Dictionary = Mind.suspicion_view(sh).duplicate()
	w.defer_beliefs = false
	Mind.refresh_beliefs(w, n, "test")
	var again: Dictionary = Mind.suspicion_view(sh)
	_check(after.keys().all(func(k): return absf(float(after[k]) - float(again.get(k, 0.0))) < 0.001), "and its suspicions already match a fresh look")

## A made-up Seer "no" its good self drops no longer clears anyone, unless another reading of its own
## does; one changed clears whoever the new version does (Codex on #916).
func _good_self_unclears() -> void:
	var Mind = load("res://sim/mind.gd")
	var s: Dictionary = _setup()
	var w = s.w
	var n = s.liar
	var ids: Array = [1, 2, 3, 4].map(func(i): return s.goods[i].id)
	w.evil_plan["bluffs"][n.id] = "seer"
	var no := func(day: int, pair: Array) -> Dictionary:
		return {"role": "seer", "day": day, "fake": true, "true": false, "shared": false, "data": {"pair": pair, "yes": false}, "text": "neither is the Demon"}
	n.info_log = [no.call(0, [ids[0], ids[1]]), no.call(1, [ids[1], ids[2]])]
	Mind.update_from_own_info(w)
	var sh = n.shadow
	_check(sh != null and [0, 1, 2].all(func(i): return sh.cleared.has(ids[i])), "its good self takes both made-up noes as clearing three people")
	if sh == null:
		return
	n.info_log[0]["quiet"] = true
	Mind.shadow_hold_own_info(w, n, n.info_log[0], false)
	_check(not sh.cleared.has(ids[0]), "the one only the dropped no cleared isn't cleared now")
	_check(sh.cleared.has(ids[1]) and sh.cleared.has(ids[2]), "those the other no clears still are")
	var old: Dictionary = n.info_log[1].duplicate(true)
	n.info_log[1]["data"] = {"pair": [ids[2], ids[3]], "yes": false}
	Mind.shadow_replace_own_info(w, n, old, n.info_log[1])
	_check(not sh.cleared.has(ids[1]) and sh.cleared.has(ids[2]) and sh.cleared.has(ids[3]), "a changed no clears whoever it names now")

## Hinting at a reading, or saying where the gift took it that night, commits a liar to it too.
func _committed_without_telling() -> void:
	var Evil = load("res://sim/evil.gd")
	var s: Dictionary = _late_damage(1.0, 1)
	var n = s.liar
	_check(not Evil._lie_committed(n, 0), "an untold lie is free to change")
	n.hints[s.goods[2].id] = {"day": 2, "src": load("res://sim/mind.gd").info_eid(n.id, n.info_log[0])}
	_check(Evil._lie_committed(n, 0), "one it hinted at isn't")
	n.hints = {}
	n.dialogue_memory["night_accounts"] = {"2": {"kind": "alibi", "home": true}}
	_check(not Evil._lie_committed(n, 0), "having said it was home changes nothing")
	n.dialogue_memory["night_accounts"] = {"2": {"kind": "alibi", "home": false}}
	_check(Evil._lie_committed(n, 0), "having said where it walked does")
	n.dialogue_memory["night_accounts"] = {}
	n.told_to["%s|reading:2:magistrate" % s.greta.id] = true
	_check(Evil._lie_committed(n, 0), "nor is one a neighbour has heard")

## A lie that points only at people since killed by the Demon has no one left to frame.
func _no_one_left_to_frame() -> void:
	var Evil = load("res://sim/evil.gd")
	# A ward announced to have stopped the Demon's attack proves them innocent too (Beadle on #916).
	var s0: Dictionary = _setup()
	var e0: Dictionary = _magistrate(s0.goods[2].id, s0.lian.id, false)
	_check(not FabricationCheck.pointless(s0.w, e0), "%s, alive and unproven, could still be framed" % s0.goods[2].name)
	s0.w.public_event("ward_announced", [s0.goods[2].id], "town")
	_check(FabricationCheck.publicly_innocent(s0.w, s0.goods[2].id) and FabricationCheck.pointless(s0.w, e0), "the Demon's attack on them stopped by a ward, announced: no one left to frame")
	var changed: int = 0
	for sd in range(1, 13):
		var s: Dictionary = _setup()
		var w = s.w
		var n = s.liar
		var a = s.goods[2]
		n.traits["insight"] = 1.0
		w.evil_plan["bluffs"][n.id] = "magistrate"
		w.rng.seed = sd
		var e: Dictionary = _magistrate(a.id, s.lian.id, false)
		_check(not FabricationCheck.pointless(w, e), "%s could still be framed" % a.name)
		e["why"] = "evil fabrication: test motive"
		FabricationCheck.vet(w, n, e, func(): return [])
		Evil._mark_fake(e)
		n.info_log.append(e)
		var fr: String = Evil.EvilFrames.bluff_target(w, "magistrate")
		n.bluff_frame = {fr: [a.id]}
		if str(e.vet.outcome) != "ok":
			continue
		a.alive = false
		w.public_event("demon_death", [a.id], "town")
		_check(FabricationCheck.pointless(w, e), "both dead by the Demon: no one left to frame")
		_check(Evil._keep_frame(w, n, _magistrate(a.id, s.greta.id, true), func(): return [{"entry": _magistrate(a.id, s.greta.id, false), "why": ""}], fr).is_empty(), "and no story left to keep about %s" % a.name)
		Evil.recheck_lies(w, n)
		if str(n.info_log[0].vet.outcome) == "reworked":
			changed += 1
			_check(n.info_log[0].data.same == true, "the better lie points at neither")
			_check(not n.bluff_frame.values().any(func(v): return a.id in v), "and its memory of the frame lets %s go" % a.name)
	print("  no one left to frame: changed in %d of 12 (insight 1)" % changed)
	_check(changed > 0, "a sharp liar changes a lie with no one left to frame")
