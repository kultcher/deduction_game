## Verifies the solo Breathstealer Demon prototype (Pukka-style delayed kill):
##   1. Night 0 visit -> Day 1 silence -> Night 1 death (with Demon scene trace)
##   2. Warding on visit night blocks Day N+1 silence and Night N+1 death
##   3. Warding on death night does not save an already-doomed victim
##   4. LiveActivity C#/GDScript parity (< 1e-12) for Night 0 and delayed Demon visits
##   godot --headless --path . --script res://tools/test_breathstealer_demon.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")
const Evil = preload("res://sim/evil.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const C = preload("res://sim/content.gd")

var checks: int = 0
var fails: int = 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _solo_bs_script():
	var sc = ScriptDef.default_script()
	sc.demons = ["breathstealer"]
	return sc

## A solo-Breathstealer game from the fixture seed range with a night-0 mark and an evil
## teammate (who can stand in as the heir): the first such seed, not a hard-coded one.
func _bs_case():
	for seed_v in range(FixtureSeeds.SEEDS_FROM, FixtureSeeds.SEEDS_FROM + FixtureSeeds.SEEDS_COUNT):
		var g := Game.new()
		g.new_case(seed_v, 7, _solo_bs_script())
		var marked: Array = g.w.living().filter(func(n): return n.breath_doom_night == 0)
		if marked.size() == 1 and g.w.npcs.any(func(n): return n.is_evil() and n.id != g.w.demon_id):
			return g
	return null

## Case 3's setup: a solo-Breathstealer game stepped to its second night, its Night-1 mark
## silenced and alive to be warded. The first fixture seed that gets there.
func _doomed_ward_case() -> Dictionary:
	for seed_v in range(FixtureSeeds.SEEDS_FROM, FixtureSeeds.SEEDS_FROM + FixtureSeeds.SEEDS_COUNT):
		var g3 := Game.new()
		g3.new_case(seed_v, 7, _solo_bs_script())
		var v0s: Array = g3.w.living().filter(func(n): return n.breath_doom_night == 0)
		if v0s.size() != 1:
			continue
		var v0_c = v0s[0]
		_step_to_night(g3)
		if g3.state != "night":
			continue
		var goods: Array = g3.w.living_good().filter(func(n): return n.id != v0_c.id and n.role != "veteran")
		if goods.size() < 2:
			continue
		var next_t = goods[0]
		g3.w.scripted = {"kills": {1: next_t.id, 2: goods[1].id}, "guard": {1: "none", 2: "none"}}
		g3.command("sleep")
		if not (next_t.silenced and next_t.breath_doom_night == 1):
			continue
		_step_to_night(g3)
		if g3.state == "night" and next_t.alive:
			return {"g": g3, "mark": next_t}
	return {}

func _initialize() -> void:
	call_deferred("_run")

func _step_to_night(g) -> void:
	for _i in range(100):
		if g.state in ["night", "over"]:
			break
		match str(g.state):
			"approach": g.command("decline")
			"nomination": g.command("vote no" if g.w.meeting.pending.get("proceeded", false) else "hear")
			"meeting": g.command("done" if g.town_quiet else "wait")
			_: g.command("wait")

func _run() -> void:
	# 1. Night 0 visit -> Day 1 silence -> Night 1 death. The first fixture seed with a night-0
	# mark, not seed 42 (after #966's bluff roll, 42's night-0 attack hits a Veteran and fails).
	var g = _bs_case()
	if g == null:
		check(false, "a fixture seed has a solo-Breathstealer game with a night-0 mark")
		quit(1)
		return
	var bs_seed: int = int(g.w.seed_value)
	check(g.w.demon().role == "breathstealer", "solo script deals breathstealer as the Demon")
	var doomed1 = g.w.living().filter(func(n): return n.breath_doom_night == 0)
	check(doomed1.size() == 1, "Night 0 chooses one target (breath_doom_night == 0)")
	var v0 = doomed1[0]
	check(v0.silenced and v0.silence_day == 1, "%s is silenced on Day 1 after Night 0 visit" % v0.name)
	check(g.w.public_log.any(func(e): return e["kind"] == "silenced" and e["day"] == 1 and v0.id in e["subjects"]),
		"Day 1 dawn emits public silenced event")
	check(v0.out_last_night or not g.w.dlog.entries.any(func(e): return int(e.get("day", -1)) == 0 and e.get("type", "") == "night_sighting" and e.get("actor", "") == v0.id and e.get("target", "") == g.w.demon_id),
		"Night 0 victim staying home gets no window sighting of Breathstealer")

	_step_to_night(g)
	g.command("sleep")
	check(not v0.alive and v0.death_cause == "demon" and v0.death_day == 1,
		"%s dies on Night 1 (cause=demon, day=1)" % v0.name)
	check(g.w.scenes.has("scene_" + v0.id), "delayed Night 1 death still creates Demon scene trace")
	var LS = load("res://workshop/location_solver.gd")
	var qs: Array = LS.questions({"timeline": {"events": [{"kind": "silenced", "at": {"day": 1}, "subjects": [v0.id]}, {"kind": "demon_death", "at": {"day": 2}, "subjects": [v0.id]}]}})
	check(not qs.any(func(q): return q.kind == "silence") and qs.any(func(q): return q.kind == "kill"),
		"the Whereabouts panel asks no daytime question of a silencing: it came of the night before (Codex on #804)")
	var sc1: Dictionary = g.w.scenes.get("scene_" + v0.id, {})
	check(int(sc1.get("trace_day", -1)) == 0 and sc1.get("traces", []).all(func(t): return t.get("trace_slot", 0) != 0 or int(t.get("trace_day", -1)) == 0),
		"its trace speaks of the visit day (0), not the death night (Codex on #804)")
	check(sc1.get("traces", []).all(func(t): return int(t.get("trace_day", -1)) == 0 and str(t.get("actor", sc1.get("trace", {}).get("actor", ""))) == str(sc1.get("trace", {}).get("actor", ""))),
		"and no passer's trace from the death night joins it: one crossing night per scene (Codex on #804)")

	# 2. Protect visit target on Night 1 -> blocks Day 2 silence and Night 2 death
	var g2 := Game.new()
	var sc2 = _solo_bs_script()
	g2.new_case(bs_seed, 7, sc2)
	var v0_b = g2.w.living().filter(func(n): return n.breath_doom_night == 0)[0]
	_step_to_night(g2)
	var cands = g2.w.living_good().filter(func(n): return n.id != v0_b.id and n.role != "veteran")
	var warded = cands[0]
	g2.w.scripted = {"kills": {1: warded.id}, "guard": {1: "none"}}
	g2.command("ward " + warded.id)
	check(not warded.silenced and warded.breath_doom_night == -1,
		"warding %s on Night 1 visit blocks Day 2 silence and Night 2 doom" % warded.name)
	check(g2.w.ward_saves.any(func(s): return s["target"] == warded.id and s["night"] == 1),
		"ward_saves records that ward blocked Night 1 Breathstealer visit")
	check(not v0_b.alive and v0_b.death_day == 1, "already-doomed Day 1 victim still dies on Night 1")

	# 3. Protect doomed victim on Night 2 (death night) -> does NOT save them. The first fixture
	# seed whose day-2 meeting leaves the mark alive to be warded (the town may hang it first).
	var c3: Dictionary = _doomed_ward_case()
	check(not c3.is_empty(), "found a game whose Night-1 mark lives to its death night")
	if not c3.is_empty():
		var g3 = c3.g
		var next_t = c3.mark
		check(next_t.silenced and next_t.breath_doom_night == 1, "%s silenced Day 2 and doomed for Night 2" % next_t.name)
		g3.command("ward " + next_t.id)
		check(not next_t.alive and next_t.death_cause == "demon" and next_t.death_day == 2,
			"warding already-doomed %s on Night 2 death night does NOT prevent death (state=%s day=%d alive=%s cause=%s dday=%d demon_alive=%s)" % [next_t.name, str(g3.state), g3.w.day, str(next_t.alive), str(next_t.death_cause), next_t.death_day, str(g3.w.demon().alive)])

	# 4. LiveActivity C#/GDScript parity on solo Breathstealer view (Night 0 visit vs Day 1 silence)
	var people: Array = [
		{"id": "alice", "name": "Alice", "home": "square"},
		{"id": "bob", "name": "Bob", "home": "market"},
		{"id": "cora", "name": "Cora", "home": "docks"},
		{"id": "dan", "name": "Dan", "home": "hill"},
	]
	var view: Dictionary = {
		"live_activity": true,
		"script_demons": ["breathstealer"],
		"people": people,
		"timeline": {
			"deaths": {},
			"events": [{"kind": "silenced", "at": {"day": 1}, "subjects": ["dan"]}],
		},
		"chronology": {},
	}
	var card_hill := {"id": "c0", "kind": "sighting", "source": "bob", "subject": "alice", "subjects": ["alice"], "night": 0, "block": "hill"}
	var cards: Array = [card_hill]
	# (The GDScript parity half of this check retired with the GDScript movement mirrors, #776:
	# C# is the only movement model.)
	var cs_dem: float = LiveActivity._likelihood(view, cards, people[0], "demon")
	var cs_good: float = LiveActivity._likelihood(view, cards, people[0], "good")
	check(cs_dem > cs_good and cs_dem > 0.0,
		"Night 0 sighting on Day-1-silenced victim's route favours Demon (demon %.5f > good %.5f)" % [cs_dem, cs_good])

	# 5. A Warden's night 0 under a delayed Demon
	var claim_w := {"id": "cw", "kind": "claim", "source": "alice", "subject": "alice", "role": "warden", "data": {"role": "warden"}}
	var w_cards: Array = [card_hill, claim_w]
	var cs_w: float = LiveActivity._likelihood(view, w_cards, people[0], "good")
	check(cs_w > cs_good,
		"a Warden's night-0 sighting under a Breathstealer is likelier for a good claimant (warden %.5f > ordinary %.5f)" % [cs_w, cs_good])

	# 6. Evil's frames name the visit night at the mark's home, from night 0 (Michael, Dec 4)
	var g6 = _bs_case()
	var v6 = g6.w.living().filter(func(n): return n.breath_doom_night == 0)[0]
	check(str(g6.w.breath_marks.get("0", "")) == v6.id, "the night-0 mark is recorded (breath_marks)")
	check(Evil.first_walk_night(g6.w) == 0, "a delayed Demon walks from night 0, so evil's sightings may name it")
	check(Evil.strike_block(g6.w, 0) == v6.home_block, "night 0's incriminating block is the mark's home")
	var gd := Game.new()
	gd.new_case(FixtureSeeds.SEEDS_FROM, 7)
	check(Evil.first_walk_night(gd.w) == 1 and Evil.strike_block(gd.w, 0) == "", "the ordinary Demon: night 1 on, at the death scene (unchanged)")

	# 7. Hanging the Breathstealer doesn't save its mark (Michael, Dec 4)
	var g7 = _bs_case()
	var v7 = g7.w.living().filter(func(n): return n.breath_doom_night == 0)[0]
	g7.w.demon().alive = false
	g7.w.day = 1
	g7.w.resolve_night()
	check(not v7.alive and v7.death_cause == "demon", "%s, marked on night 0, still dies on night 1 with the Breathstealer dead" % v7.name)
	# ...and an evil Medium never frames the dead mark: that relay would come two nights after the
	# visit, and Michael wants frames the day after it (Dec 4).
	var ev7 = g7.w.npcs.filter(func(n): return n.is_evil() and n.alive)[0]
	g7.w.day = 2
	var med_frames: int = 0
	for i in 30:
		var it: Dictionary = Evil._fake_medium_item(g7.w, ev7, v7, str(g7.w.evil_plan.get("scapegoat", "")))
		# Only a frame counts (a sighting of the scapegoat); the harmless "idle" relay names an innocent.
		if str(it.get("item", {}).get("type", "")) == "sighting" and not bool(it.get("item", {}).get("idle", false)):
			med_frames += 1
	check(med_frames == 0, "an evil Medium's relay never frames a sighting on the Breathstealer's dead mark (%d of 30)" % med_frames)

	# 8. The mark's death scene is the visitor's, even when someone else kills that night (Codex on #734)
	var g8 = _bs_case()
	var v8 = g8.w.living().filter(func(n): return n.breath_doom_night == 0)[0]
	var bs8 = g8.w.demon()
	var heir = g8.w.npcs.filter(func(n): return n.is_evil() and n != bs8)[0]
	bs8.alive = false
	g8.w.demon_id = heir.id   # as a Scion taking over would
	g8.w.day = 1
	g8.w.resolve_night()
	var scene8: Dictionary = g8.w.scenes.get("scene_" + v8.id, {})
	check(not v8.alive and bs8.name in str(scene8.get("why", "")), "%s's death scene is generated from %s, the visitor, not %s (%s)" % [v8.name, bs8.name, heir.name, str(scene8.get("why", ""))])
	var visit_eve: String = g8.w.loc_block(bs8.history.get(g8.w.time_key(0, C.EVENING), "home:" + bs8.home_block))
	check(str(scene8.get("trace_block", "")) == visit_eve, "its trace reads %s's route on the visit night (night 0: %s), not the night of the death (%s)" % [bs8.name, visit_eve, str(scene8.get("trace_block", ""))])

	_check_visits_from_events()
	print("Breathstealer demon: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## The judge reads the Demon's visits from the events, whatever the script's mix (Lantern):
## a silencing is the night before's visit, a mark's death isn't a walk, and any other
## killing is that night's visit. Night 0's walk is the delayed share of the script's Demons.
func _check_visits_from_events() -> void:
	var ev := func(kind: String, day: int, who: String) -> Dictionary:
		return {"kind": kind, "at": {"day": day}, "subjects": [who]}
	var view: Dictionary = {"script_demons": ["breathstealer", "demon"], "timeline": {"events": [
		ev.call("silenced", 1, "a"),      # visited on night 0
		ev.call("demon_death", 1, "a"),   # the mark dies on night 1: no walk
		ev.call("silenced", 2, "b"),      # visited on night 1
		ev.call("demon_death", 3, "c"),   # an ordinary kill on night 3
	]}}
	var visits: Array = LiveActivity.demon_visits(view)
	check(visits == [[0, "a"], [1, "b"], [3, "c"]], "visits from events on a mixed script (%s)" % str(visits))
	var unmarked: Dictionary = {"script_demons": view.script_demons, "timeline": {"events": [ev.call("demon_death", 3, "c")]}}
	check(is_equal_approx(LiveActivity.delayed_demon_share(unmarked), 0.5), "night 0's Demon walk is the delayed share of the script's Demons")
	check(is_equal_approx(LiveActivity.delayed_demon_share(view), 1.0), "and certain once someone has woken silenced (Content.demons_left; the Maniac beside two Demons)")
	check(LiveActivity.delayed_demon_share({"script_demons": ["demon"]}) == 0.0 and LiveActivity.delayed_demon_share({}) == 0.0, "no delayed Demon on the script (or an unknown one): no night-0 walk")
	# The judge's gift time follows the script (Beadle's gap on the landing branch): a Warden guards
	# from night 0 against a delayed Demon, so its night-0 report is a gift, not an impossible claim.
	var LiveAssessment = load("res://workshop/live_assessment.gd")
	var Domain = load("res://workshop/world_domain.gd")
	var night0: Dictionary = {"day": 0, "phase": "night"}
	check(LiveAssessment.warden_guards_night0({"rules": {"demons": ["breathstealer"]}}) and not LiveAssessment.warden_guards_night0({"rules": {"demons": ["demon"]}}),
		"a Warden guards from night 0 only on a script with a delayed Demon")
	check(not Domain.gift_time({"role": "warden", "observed_at": night0}) and Domain.gift_time({"role": "warden", "observed_at": night0, "gift_from": 0}),
		"the judge reads a night-0 Warden report as a gift time only where the script opens it")
	# And the tables the role check reads (Codex on #804): the report and validity tables take the
	# same opening, so a real night-0 Warden report has a healthy source in some world.
	var Solver = load("res://workshop/solver.gd")
	var tv_people: Array = []
	for id in ["a", "b", "c", "d", "e", "f", "g"]:
		tv_people.append({"id": id, "name": id.to_upper(), "home": "square", "alive": true})
	var w0: Dictionary = {"id": "w0", "kind": "report", "role": "warden", "source": "a", "subject": "b", "subjects": ["b"], "night": 0,
		"observed_at": night0, "data": {"target": "b", "attacked": false}}
	var w0_open: Dictionary = w0.duplicate(true)
	w0_open["gift_from"] = 0
	var tv := func(card: Dictionary) -> int:
		var v: Dictionary = {"people": tv_people, "cards": [card], "evil_count": 2, "live": true, "alignment_epoch": "Original alignment",
			"script_demons": ["breathstealer"], "timeline": {"events": []}, "world_options": {"roles": true, "identities": true, "modifiers": []}}
		var t: PackedByteArray = Solver.valid_table(v, card)
		var n: int = 0
		for x in t:
			n += 1 if x != 0 else 0
		return n
	var shut: int = tv.call(w0)
	var opened: int = tv.call(w0_open)
	check(shut == 0 and opened > 0, "the validity table takes the opening too: a night-0 Warden report is valid in %d worlds with it, %d without" % [opened, shut])
	# A guard is judged against the Demon's visit night, not the night its mark dies (A2; Beadle,
	# Dec 7: World.resolve_night kills a mark directly, past any guard, so a guard that night
	# can't save them and hasn't failed).
	var gn: Dictionary = LiveActivity.guard_nights(view)
	check(gn.landed.has("0:a") and not gn.landed.has("1:a") and gn.landed.has("1:b") and gn.landed.has("3:c") and gn.busy.keys().size() == 3 and gn.busy.has(0) and gn.busy.has(1) and gn.busy.has(3),
		"guard nights on a mixed script: the visits landed on nights 0, 1 and 3, and a mark dying of an earlier visit isn't one (%s)" % str(gn))
	var plain_gn: Dictionary = LiveActivity.guard_nights({"script_demons": ["demon"], "timeline": {"events": [ev.call("silenced", 1, "a"), ev.call("demon_death", 2, "b")]}})
	check(plain_gn.landed.keys() == ["2:b"] and plain_gn.busy.keys() == [2], "with no delayed Demon, a guard's night is the death's night, as before (%s)" % str(plain_gn))
	var doom_events: Array = [{"kind": "silenced", "at": {"day": 1}, "subjects": ["b"]}, {"kind": "demon_death", "at": {"day": 1}, "subjects": ["b"]}]
	var guard_tv := func(night: int) -> int:
		var card: Dictionary = {"id": "g%d" % night, "kind": "report", "role": "warden", "source": "a", "subject": "b", "subjects": ["b"], "night": night,
			"observed_at": {"day": night, "phase": "night"}, "data": {"target": "b"}, "gift_from": 0}
		var v: Dictionary = {"people": tv_people, "cards": [card], "evil_count": 2, "live": true, "alignment_epoch": "Original alignment",
			"script_demons": ["breathstealer"], "timeline": {"events": doom_events}, "world_options": {"roles": true, "identities": true, "modifiers": []}}
		var t: PackedByteArray = Solver.report_table(v, card)
		var n: int = 0
		for x in t:
			n += 1 if x == 1 else 0
		return n
	var on_visit: int = guard_tv.call(0)
	var on_death: int = guard_tv.call(1)
	check(on_visit == 0 and on_death > 0, "an honest guard on the visit night is ruled out (fits %d worlds); one on the night the mark died couldn't have saved them, so it fits (%d)" % [on_visit, on_death])
	# The quiet night's support for a protective claim (LiveProtection) takes the report of the
	# night that could have caused it: with a delayed Demon, the visit night before (A2, #874).
	var Protection = load("res://workshop/live_protection.gd")
	var q_people: Array = [{"id": "a", "home": "square"}, {"id": "b", "home": "market"}, {"id": "c", "home": "docks"}]
	var quiet: Dictionary = {"id": "q2", "kind": "quiet", "night": 2, "source": "player"}
	var guard_at := func(night: int, demons: Array) -> bool:
		var rep: Dictionary = {"id": "w%d" % night, "kind": "report", "role": "warden", "source": "a", "night": night, "data": {"target": "b"}}
		var v: Dictionary = {"people": q_people, "live_activity": true, "script_demons": demons, "timeline": {"events": []}}
		var res: Dictionary = Protection.assess(v, [quiet, rep], {"id": "c", "npc_trust": {}, "suspicion": {}})
		return res.has("a") and 2 in res.a.nights
	check(guard_at.call(1, ["breathstealer"]) and not guard_at.call(2, ["breathstealer"]) and guard_at.call(2, ["demon"]) and not guard_at.call(1, ["demon"]),
		"a quiet night supports the guard of the night that could have caused it: the night before with the Breathstealer, that night otherwise")
	# A Maniac hunting in the Breathstealer's place kills that night, so that night's guard counts too (Codex on #875).
	var maniac_view: Dictionary = {"people": q_people, "live_activity": true, "script_demons": ["breathstealer"], "script_minions": ["maniac", "poisoner"], "timeline": {"events": []}}
	var b_rep: Dictionary = {"id": "w2", "kind": "report", "role": "warden", "source": "a", "night": 2, "data": {"target": "b"}}
	var b_res: Dictionary = Protection.assess(maniac_view, [quiet, b_rep], {"id": "c", "npc_trust": {}, "suspicion": {}})
	check(b_res.has("a") and 2 in b_res.a.nights, "with a Maniac on the script, the quiet night's own guard still counts (it may have turned the Maniac)")
	# Through the real receipt path (Codex on #804): a Warden's own word of its night-0 guard
	# (Warden.guard_fact) becomes a guard report the judge holds, opened by the script.
	var g_ward = Game.new()
	g_ward.new_case(FixtureSeeds.SEEDS_FROM, 7, _solo_bs_script())
	var ww = g_ward.w
	var warden = ww.living_good()[0]
	var guarded = ww.living_good()[1]
	var fact: Dictionary = C.role_def("warden").guard_fact(ww, warden, 0, guarded.id, func(b): return b)
	fact["learned"] = [{"day": 1, "phase": 0, "via": warden.id}]
	var receipt: Dictionary = preload("res://workshop/live_evidence.gd").normalize_card(fact)
	var snap_people: Array = ww.npcs.map(func(n): return {"id": n.id, "home": n.home_block})
	var ward_card: Dictionary = LiveAssessment.activity_card(receipt, {"people": snap_people, "rules": {"demons": ["breathstealer"]}, "public_events": []})
	var plain_card: Dictionary = LiveAssessment.activity_card(receipt, {"people": snap_people, "rules": {"demons": ["demon"]}, "public_events": []})
	check(str(ward_card.get("role", "")) == "warden" and int(ward_card.get("gift_from", -1)) == 0 and Domain.gift_time(ward_card),
		"a Warden's night-0 guard claim reaches the judge as a guard report on a delayed-Demon script (%s)" % [ward_card.get("data", {})])
	check(plain_card.is_empty(), "and is no gift on a script without one")
	# Codex on #804. The receipts for a delayed Demon's work reach the judge: the dawn silencing
	# receipt, and a delayed death's trace, dated by the visit evening it speaks of.
	var people: Array = [{"id": "a", "home": "square"}, {"id": "b", "home": "market"}]
	var snap_bs: Dictionary = {"people": people, "rules": {"demons": ["breathstealer"]}, "public_events": [
		{"kind": "silenced", "at": {"day": 2, "phase": "evening"}, "subjects": ["b"]},
		{"kind": "demon_death", "at": {"day": 2, "phase": "night"}, "subjects": ["b"]}]}
	var snap_plain: Dictionary = snap_bs.duplicate(true)
	snap_plain.rules = {"demons": ["demon"]}
	var sil: Dictionary = {"id": "s", "fact_id": "s", "kind": "silenced", "source": "player", "text": "", "subjects": ["b"], "observed_at": {"day": 2, "phase": "morning"}, "content": {}}
	check(str(LiveAssessment.activity_card(sil, snap_bs).get("context_kind", "")) == "silenced", "the dawn silencing receipt is read as the day's silencing")
	var tr: Dictionary = {"id": "t", "fact_id": "t", "kind": "trace", "source": "evidence", "text": "", "subjects": [], "observed_at": {"day": 1, "phase": "evening"},
		"content": {"block": "square", "crime_night": 2, "scene_block": "market", "victim": "b", "scene": "home_b", "trace_family": "connection", "victim_block": "market"}}
	check(str(LiveAssessment.activity_card(tr, snap_bs).get("kind", "")) == "trace", "a delayed death's trace, dated the visit evening before the death, is read as a trace")
	check(LiveAssessment.activity_card(tr, snap_plain).is_empty(), "with no delayed Demon on the script, a trace a day before its death isn't one")
