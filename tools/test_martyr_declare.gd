## The Martyr's public declaration (docs/design/martyr_rework.md; sim/martyr_declare.gd):
##   - a good Martyr that trusts the condemned and believes them good enough declares; if they're
##     good and its gift is whole, it hangs in their place, both proven good;
##   - never for a hanging it voted yes on, nor while silenced;
##   - poisoned, it fails: the condemned hangs and it says they were evil or its gift failed;
##   - evil bluffs it on a good condemned, once for the team, never on a teammate: one given the
##     Martyr as its bluff plans it and votes no so it can; one that has claimed nothing grabs
##     it on the spot, rarely;
##   - one that means to declare votes no (lever (b), Michael, Nov 29), and doesn't speak against
##     anyone it would die for (Michael, Dec 10), until its gift is used;
##   - the bar falls as the town shrinks.
##   godot --headless --path . --script res://tools/test_martyr_declare.gd
extends SceneTree

const Game = preload("res://game/game.gd")
const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const AbilityLog = preload("res://sim/ability_log.gd")
const MartyrDeclare = preload("res://sim/martyr_declare.gd")
const Evil = preload("res://sim/evil.gd")
const Burdens = preload("res://sim/burdens.gd")
const Mind = preload("res://sim/mind.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const MindSupport = preload("res://sim/mind_support.gd")
const GameMeeting = preload("res://game/game_meeting.gd")
const PacingPlans = preload("res://ui/pacing/pacing_plans.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")
const VigilSuspect = preload("res://sim/vigil_suspect.gd")
const MindVote = preload("res://sim/mind_vote.gd")

var checks = 0
var fails = 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

## A deal with a good Martyr `m` sure of the good `c`, who is on the block at the meeting's end.
func _setup(sd: int) -> Dictionary:
	var g = Game.new()
	g.detailed_logging = false
	g.new_case(sd, 10)
	var w = g.w
	w.day = 2
	w.phase = C.EVENING
	var goods: Array = w.living_good()
	var m = goods[0]
	var c = goods[1]
	for x in w.npcs:
		if x.role == "martyr" and x != m:
			x.role = "clerk"
	m.role = "martyr"
	m.alignment = "good"
	m.poisoned = false
	m.secret_mod = ""
	m.gift_used = false
	m.silenced = false
	c.secret_mod = ""
	m.npc_trust[c.id] = 0.9
	m.suspicion[c.id] = 0.05
	w.open_meeting()
	w.meeting["block"] = c.id
	w.meeting["results"] = [{"nominee": c.id, "by": "", "yes": [], "no": [m.id]}]
	return {"g": g, "w": w, "m": m, "c": c}

func _init() -> void:
	_saves_good()
	_after_the_save()
	_voted_yes()
	_poisoned_fails()
	_evil_condemned()
	_failed_wording()
	_evil_bluff()
	_good_holds_vote()
	_spares()
	_bluffer_drops_old_cover()
	_bar_falls()
	_player_no_bump()
	print("Martyr declaration: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _saves_good() -> void:
	var s: Dictionary = _setup(7001)
	var w = s.w
	var hanged: String = w.end_meeting()
	var decl: Dictionary = w.meeting.get("martyr_declared", {})
	_check(str(decl.get("by", "")) == s.m.id and bool(decl.get("saved", false)), "a good Martyr sure of a good condemned declares, and it works")
	_check(not s.m.alive and s.c.alive and w.meeting.has("martyr"), "the Martyr hangs in their place; the condemned lives")
	_check(w.public_log.any(func(e): return str(e.get("kind", "")) == "martyr_declared" and s.m.id in e.get("subjects", []) and bool(e.get("data", {}).get("saved", false))), "it posts martyr_declared {saved: true}")
	_check(s.m.claim_public and s.m.claimed_role == "martyr", "the declaration is its public claim")
	_check(AbilityLog.roles_on(w, s.c.id).has("martyr"), "its offer is on the record of who chose whom")

## Playtest 73881: what the town and evil do once the save has proved someone good.
func _after_the_save() -> void:
	# Any 10-person deal with a Minion and enough good; _setup arranges the Martyr and the condemned.
	var found: Dictionary = FixtureSeeds.search_deal(func(g): return {"ok": true} if g.w.evil_team().size() >= 2 and g.w.living_good().size() >= 4 else {}, 10)
	_check(not found.is_empty(), "a deal for what follows a save")
	if found.is_empty():
		return
	var s: Dictionary = _setup(int(found.seed))
	var w = s.w
	var listener = w.living_good().filter(func(n): return n != s.m and n != s.c)[0]
	# Evil's scapegoat going in, with the day's frame planted on them.
	w.evil_plan["scapegoat"] = s.c.id
	w.evil_plan["daily_planter"] = w.demon_id
	w.evil_plan["planter_sighting"] = {"kind": "saw", "who": s.c.id, "block": "square", "day": 1}
	# The frame itself, untold, and another member's frame on them already told (Argon on #910).
	var frame: Dictionary = {"kind": "saw", "who": s.c.id, "loc": "", "block": "square", "day": 1, "phase": C.NIGHT, "how": "window", "detail": "street"}
	w.evil_plan["fake_sightings"]["%s:1" % w.demon_id] = frame.duplicate(true)
	var teller = null
	for m in w.evil_team():
		if m.id != w.demon_id and m.alive:
			teller = m
			break
	if teller != null:
		w.evil_plan["fake_sightings"]["%s:1" % teller.id] = frame.duplicate(true)
		teller.told_to["%s|sighting:%s:1" % [listener.id, s.c.id]] = true
	# The Gravedigger and the Sexton treat it as the day's hanging (Michael's note 7).
	w.end_meeting()
	check_saved(s)
	# Evil gives them up at once, not at the next morning's review (Michael, Dec 10).
	var now_sg: String = str(w.evil_plan["scapegoat"])
	_check(now_sg not in [s.c.id, s.m.id] and w.by_id[now_sg].alive and not w.by_id[now_sg].is_evil(), "evil turns to another scapegoat the same evening (%s)" % now_sg)
	_check(str(w.evil_plan["daily_planter"]) == "" and w.evil_plan["planter_sighting"].is_empty(), "and drops the day's planted sighting of them")
	_check(not w.evil_plan["fake_sightings"]["%s:1" % w.demon_id] is Dictionary and Evil.fake_night_sighting(w, w.by_id[w.demon_id], 1, "square") == null, "the untold frame is dropped: pressed or asked, the planter has nothing to tell of them")
	if teller != null:
		_check(w.evil_plan["fake_sightings"]["%s:1" % teller.id] is Dictionary, "a frame already told stays, as the lie it was")
	var keep_sg: String = str(w.evil_plan["scapegoat"])
	w.evil_plan["scapegoat"] = s.c.id
	Evil.ensure_scapegoat(w)
	_check(str(w.evil_plan["scapegoat"]) != s.c.id, "a scapegoat found proven innocent at the morning check is replaced (%s)" % str(w.evil_plan["scapegoat"]))
	w.evil_plan["scapegoat"] = keep_sg
	var faker = w.by_id[w.demon_id]
	# Two frames: it wears the Demon frame, or the new scapegoat when there's none; never the proven one.
	var want_face: String = Evil.EvilFrames.frame_for(w, "changeling_face")
	if want_face == "":
		want_face = now_sg
	var face_now: String = str(C.role_def("changeling").pick_face(w, faker).face)
	_check(face_now == want_face and face_now not in [s.c.id, s.m.id], "a Changeling that night wears evil's frame, not the one just proven innocent (%s)" % face_now)
	w.evil_plan["scapegoat"] = s.c.id
	_check(str(C.role_def("changeling").pick_face(w, faker).face) not in [s.c.id, ""], "never the proven one's, while there's another")
	_check(w.executed_today == s.m.id, "the Martyr's hanging is the day's execution")
	_check(C.role_def("gravedigger").gift_live_tonight(w, listener), "so a Gravedigger reads tonight")
	_check(w.proven_good(s.c.id) and not w.proven_good(listener.id), "the saved soul is proven good, and nobody else")
	# No double claim as it dies: the declaration said it.
	var said: Array = Mind.last_words(w, s.m).lines
	var role_name: String = C.role_name("martyr")
	_check(not said.any(func(l): return role_name in str(l.get("text", "") if l is Dictionary else l)),
		"its last words don't claim the Martyr again: %s" % [said])
	# Evil gives the frame up (Michael's note 4), and won't pick them again.
	w.day += 1
	w.evil_plan["scapegoat"] = s.c.id
	Evil.review_scapegoat(w)
	_check(str(w.evil_plan["scapegoat"]) != s.c.id, "evil drops a proven-good scapegoat")
	Evil._pick_scapegoat(w, "test")
	_check(str(w.evil_plan["scapegoat"]) != s.c.id, "and doesn't pick them anew")
	# Nor push them to the rope for the omen, known holder or public claimant (Michael, PR 896 review).
	var minion = w.evil_team().filter(func(x): return x.id != w.demon_id and x.role != "scion" and not C.is_demon(x.role))
	if not minion.is_empty():
		var had_holder: bool = w.evil_plan.has("omen_holder")
		var was_holder = w.evil_plan.get("omen_holder", "")
		w.evil_plan["omen_holder"] = s.c.id
		_check(Burdens.omen_push_target(w, minion[0]) == "", "evil doesn't push a proven-good known holder")
		w.evil_plan.erase("omen_holder")
		w.burden_claims["ill_omened:public"] = [s.c.id]
		_check(Burdens.omen_push_target(w, minion[0]) == "", "nor a proven-good public claimant")
		if had_holder:
			w.evil_plan["omen_holder"] = was_holder
	# A voice against them no longer weighs on the town.
	var accuser = w.evil_team()[0]
	w.stances[accuser.id] = {"target": s.c.id, "day": w.day, "hint": false}
	listener.consensus_pressure[s.c.id] = 0.1
	listener.suspicion[s.c.id] = 0.0
	preload("res://sim/mind_meeting.gd").refresh_consensus(w, listener, s.c.id)
	_check(is_zero_approx(float(listener.consensus_pressure.get(s.c.id, 0.0))), "an accusation of them adds no social pressure")
	var other = w.living_good().filter(func(n): return n != s.c and n != listener)[0]
	w.stances[accuser.id] = {"target": other.id, "day": w.day, "hint": false}
	listener.suspicion[other.id] = 0.1
	preload("res://sim/mind_meeting.gd").refresh_consensus(w, listener, other.id)
	_check(float(listener.consensus_pressure.get(other.id, 0.0)) > 0.0, "while one against anyone else still does")
	# The end screen doesn't call it a wrongful execution.
	var row: Dictionary = preload("res://game/case_metrics.gd").summarize(w, {}, false)
	_check(row["martyr_saves"] == 1 and row["executions_good"] == 0 and row["executions_total"] == 0 and row["wrongful_execution_fraction"] == null,
		"a Martyr's save counts as a save, not a wrongful execution: %s" % [[row["martyr_saves"], row["executions_good"], row["executions_total"]]])

func check_saved(s: Dictionary) -> void:
	_check(not s.m.alive and s.c.alive, "(fixture) the Martyr died in their place")

func _voted_yes() -> void:
	var s: Dictionary = _setup(7002)
	var w = s.w
	w.meeting["results"] = [{"nominee": s.c.id, "by": "", "yes": [s.m.id], "no": []}]
	w.end_meeting()
	_check(w.meeting.get("martyr_declared", {}).get("by", "") != s.m.id and not s.c.alive, "never for a hanging it voted yes on")
	# Nor one it nominated (bot seed 104: a Martyr turned evil nominated Jory, then declared for him).
	var s2: Dictionary = _setup(7002)
	s2.w.meeting["results"] = [{"nominee": s2.c.id, "by": s2.m.id, "yes": [], "no": [s2.m.id]}]
	var held: String = MartyrDeclare.holds_vote(s2.w, s2.m, s2.c.id, s2.m.id)
	s2.w.end_meeting()
	_check(held == "" and s2.w.meeting.get("martyr_declared", {}).get("by", "") != s2.m.id and not s2.c.alive, "nor for a hanging it nominated, and it doesn't hold its vote for one")

func _poisoned_fails() -> void:
	var s: Dictionary = _setup(7003)
	var w = s.w
	s.m.poisoned = true
	w.end_meeting()
	var decl: Dictionary = w.meeting.get("martyr_declared", {})
	_check(str(decl.get("by", "")) == s.m.id and not bool(decl.get("saved", true)) and not s.c.alive and s.m.alive, "poisoned, it declares and fails: the condemned hangs")
	_check(AbilityLog.roles_on(w, s.c.id).has("martyr") == false and w.ability_log.any(func(r): return r.role == "martyr" and r.why == "poisoned"), "an offer that couldn't work is kept on the record, and doesn't count")
	_check(w.meeting.has("martyr_failed") and s.m.info_log.any(func(e): return e.get("role", "") == "martyr" and bool(e.get("data", {}).get("evil", false)) and e.get("shared", false)), "and it tells the town they were evil, or its gift failed")

func _evil_condemned() -> void:
	var s: Dictionary = _setup(7004)
	var w = s.w
	var ev = w.living().filter(func(x): return x.is_evil())[0]
	s.m.npc_trust[ev.id] = 0.9
	s.m.suspicion[ev.id] = 0.05
	w.meeting["block"] = ev.id
	w.meeting["results"] = [{"nominee": ev.id, "by": "", "yes": [], "no": [s.m.id]}]
	w.end_meeting()
	_check(not ev.alive and s.m.alive and w.meeting.has("martyr_failed"), "declaring for an evil condemned does nothing: they hang")

## When nothing comes of a declaration, the hanging says so (Michael, Dec 7): the narration, the
## day's headline and the cutscene caption name the declarer, the same for a bluff or a failed gift.
func _failed_wording() -> void:
	# Any 10-person deal with an evil and two good will do; _setup arranges the rest.
	var found: Dictionary = FixtureSeeds.search_deal(func(g): return {"ok": true} if g.w.living().any(func(x): return x.is_evil()) and g.w.living_good().size() >= 2 else {}, 10)
	_check(not found.is_empty(), "a deal for the failed-declaration wording")
	if found.is_empty():
		return
	var sd: int = int(found.seed)
	var s: Dictionary = _setup(sd)
	var g = s.g
	var w = s.w
	var ev = w.living().filter(func(x): return x.is_evil())[0]
	s.m.npc_trust[ev.id] = 0.9
	s.m.suspicion[ev.id] = 0.05
	w.meeting["block"] = ev.id
	w.meeting["results"] = [{"nominee": ev.id, "by": "", "yes": [], "no": [s.m.id]}]
	g.events.clear()
	GameMeeting._close_meeting(g)
	_check(str(w.meeting.get("martyr_failed", {}).get("by", "")) == s.m.id, "the Martyr declared for the evil condemned, and nothing came of it")
	var narr: Array = g.events.filter(func(e): return e.k == "narration").map(func(e): return e.text)
	var heads: Array = g.events.filter(func(e): return e.k == "headline").map(func(e): return e.text)
	_check(("The meeting closes. %s steps forward to take the rope, but nothing comes of it: %s is hanged at dusk." % [s.m.name, ev.name]) in narr, "a failed declaration's hanging is narrated with the declarer (%s)" % str(narr))
	_check(("%s is hanged; %s's sacrifice is refused" % [ev.name, s.m.name]) in heads, "and its headline says the sacrifice was refused (%s)" % str(heads))
	var card: Dictionary = {}
	for c in g.board:
		if c.get("kind", "") == "execution" and int(c.get("day", -1)) == w.day:
			card = c
	_check(str(card.get("martyr_failed", "")) == s.m.id, "the execution card records who declared")
	var plan: Array = PacingPlans.execution(w, ev.id, {}, str(card.get("martyr_failed", "")))
	var texts: Array = plan.filter(func(b): return b.type == "headline").map(func(b): return b.text)
	_check((PacingPlans.MARTYR_FAILED_ABOVE % [PacingPlans._named(w, s.m.id), PacingPlans._named(w, ev.id), PacingPlans._named(w, ev.id)]) in texts
		and plan.filter(func(b): return b.type == "portrait")[0].id == ev.id, "the cutscene shows the condemned under the failed-Martyr caption")
	# A plain hanging keeps the plain words.
	var p: Dictionary = _setup(sd)
	var ev2 = p.w.living().filter(func(x): return x.is_evil())[0]
	p.w.meeting["block"] = ev2.id
	p.w.meeting["results"] = [{"nominee": ev2.id, "by": "", "yes": [], "no": []}]
	p.m.npc_trust[ev2.id] = 0.0
	p.g.events.clear()
	GameMeeting._close_meeting(p.g)
	var narr2: Array = p.g.events.filter(func(e): return e.k == "narration").map(func(e): return e.text)
	_check(("The meeting closes. %s is hanged at dusk." % ev2.name) in narr2, "a hanging with no declaration keeps the plain line (%s)" % str(narr2))

func _evil_bluff() -> void:
	# One given the Martyr as its bluff plans it at the vote (bluff_chance), votes no so it can,
	# and declares; one that has claimed nothing grabs it on the spot, rarely (grab_chance).
	var planned_tries := 0
	var planned := 0
	var planned_ok := true
	var grab_tries := 0
	var grabbed := 0
	var never_mate := true
	var once := true
	for sd in range(7100, 7300):
		var s: Dictionary = _setup(sd)
		var w = s.w
		s.m.npc_trust[s.c.id] = 0.1  # the real Martyr won't declare
		var ev: Array = w.evil_team().filter(func(e): return e.alive and not e.silenced and not e.claim_public)
		if ev.is_empty():
			continue
		var e0 = ev[0]
		if sd % 2 == 0:
			# Planned: its bluff is the Martyr.
			w.evil_plan["bluffs"][e0.id] = "martyr"
			planned_tries += 1
			# The rate over ten rolls a deal, not one: at one each, 100 rolls sat at the tolerance's edge.
			for i in range(10):
				w.evil_plan["martyr_intent"] = {}
				planned += int(MartyrDeclare.holds_vote(w, e0, s.c.id) == "bluff")
			w.evil_plan["martyr_intent"] = {}
			var holds: String = MartyrDeclare.holds_vote(w, e0, s.c.id)
			var voted_yes: bool = Mind.vote(w, e0, s.c.id, "", false, "", 0)
			w.meeting["results"] = [{"nominee": s.c.id, "by": "", "yes": [e0.id] if voted_yes else [], "no": [] if voted_yes else [e0.id]}]
			w.end_meeting()
			var decl: Dictionary = w.meeting.get("martyr_declared", {})
			if holds == "bluff":
				planned_ok = planned_ok and not voted_yes and str(decl.get("by", "")) == e0.id and not bool(decl.get("saved", true))
			else:
				planned_ok = planned_ok and str(decl.get("by", "")) != e0.id
		else:
			# Spur of the moment: none of the team has the Martyr as its bluff.
			for e in w.evil_team():
				if str(w.evil_plan["bluffs"].get(e.id, "")) == "martyr":
					w.evil_plan["bluffs"][e.id] = "clerk"
			grab_tries += 1
			w.end_meeting()
			var decl2: Dictionary = w.meeting.get("martyr_declared", {})
			if not decl2.is_empty():
				grabbed += 1
				var by = w.by_id[str(decl2["by"])]
				once = once and by.is_evil() and not bool(decl2.get("saved", true)) and w.evil_plan.get("martyr_bluffed", false)
				once = once and not w.ability_log.any(func(r): return r.role == "martyr")  # a bluffed offer chose nobody
		# A teammate on the block: never (checked on the first 40).
		if sd >= 7140:
			continue
		var s2: Dictionary = _setup(sd)
		var w2 = s2.w
		var team: Array = w2.living().filter(func(x): return x.is_evil())
		if team.size() >= 2:
			w2.evil_plan["bluffs"][team[1].id] = "martyr"
			never_mate = never_mate and MartyrDeclare.holds_vote(w2, team[1], team[0].id) == ""
			w2.meeting["block"] = team[0].id
			w2.meeting["results"] = [{"nominee": team[0].id, "by": "", "yes": [], "no": []}]
			s2.m.npc_trust[team[0].id] = 0.1
			w2.end_meeting()
			never_mate = never_mate and w2.meeting.get("martyr_declared", {}).is_empty()
	var pp: float = float(planned) / maxf(1.0, float(planned_tries * 10))
	var pg: float = float(grabbed) / maxf(1.0, float(grab_tries))
	print("planned (Martyr bluff): %d of %d (%.2f); grabbed on the spot: %d of %d (%.2f)" % [planned, planned_tries * 10, pp, grabbed, grab_tries, pg])
	_check(planned_tries >= 80 and absf(pp - float(Tuning.Roles.MARTYR.bluff_chance)) < 0.1 and planned_ok, "one given the Martyr as its bluff plans it about bluff_chance of the time, votes no, and declares; nothing happens")
	_check(grab_tries >= 80 and absf(pg - float(Tuning.Roles.MARTYR.grab_chance)) < 0.07 and once, "one that has claimed nothing grabs it on the spot about grab_chance of the time")
	_check(never_mate, "evil never declares for a teammate, nor holds its vote for one")

## A good Martyr that would declare for the nominee votes no, so it still can (lever (b)).
func _good_holds_vote() -> void:
	var s: Dictionary = _setup(7003)
	var w = s.w
	var holds: String = MartyrDeclare.holds_vote(w, s.m, s.c.id)
	var yes: bool = Mind.vote(w, s.m, s.c.id, "", true, "", 5)
	s.m.npc_trust[s.c.id] = 0.1
	var holds2: String = MartyrDeclare.holds_vote(w, s.m, s.c.id)
	_check(holds == "good" and not yes and holds2 == "", "a good Martyr that would declare for the nominee votes no; one that wouldn't doesn't hold its vote")

## A good Martyr doesn't speak against someone it would die for (Michael, Dec 10; playtest 73881:
## Agnes accused Odette, then voted no so as to be able to die for them). Late in the game it would
## die for `c`, its top suspect, whom it still trusts; not for `x`, whom it doesn't trust. Once its
## gift is used it accuses, nominates and votes like anyone else. At 50% or more it won't die for
## either of its top two suspects, only for a third (Michael, Dec 10).
func _spares() -> void:
	var held := {"accuse": 0, "other": 0, "support": 0}
	var used := {"accuse": 0, "support": 0}
	var noms := {"held_c": 0, "held_x": 0, "used_c": 0}
	var votes_ok := true
	var top_ok := true
	var beloved_ok := true
	var counter_ok := true
	var vigil_ok := true
	var silenced_ok := true
	var vote_block_ok := true
	var block_noms := {"held_x": 0, "held_null": 0}
	# Twelve 10-person deals with an evil team and enough good souls for the Martyr and its suspects.
	var deals: Array = []
	var from: int = FixtureSeeds.SEEDS_FROM
	while deals.size() < 12:
		var found: Dictionary = FixtureSeeds.search_deal(func(g): return {"ok": true} if g.w.evil_team().size() >= 2 and g.w.living_good().size() >= 4 else {}, 10, from)
		if found.is_empty():
			break
		deals.append(int(found.seed))
		from = int(found.seed) + 1
	_check(deals.size() == 12, "(fixture) twelve deals for what a Martyr holds back")
	for sd in deals:
		for spent in [false, true]:
			var s: Dictionary = _setup(sd)
			var w = s.w
			var m = s.m
			var c = s.c
			var x = w.living_good()[2]
			var y = w.living().filter(func(o): return not o in [m, c, x])[0]
			for o in w.living():
				if not o in [m, c, x, y] and w.living().size() > 4:
					o.alive = false
			for o in w.living():
				if o != m:
					m.suspicion[o.id] = 0.05
					m.npc_trust[o.id] = 0.9
			m.suspicion[c.id] = 0.45
			m.npc_trust[c.id] = 0.6
			m.suspicion[x.id] = 0.42
			m.npc_trust[x.id] = 0.2
			m.traits["confidence"] = 1.0
			m.traits.discretion = 0.0
			w.meeting["block"] = ""
			m.gift_used = spent
			var nom = MindMeeting._good_nomination(w, m, w.meeting, "")
			# Who it's surest of, and whether it's sure enough to nominate, also lean on the deal's mood.
			if nom != null and spent:
				noms.used_c += int(nom.nominee == c.id)
			elif nom != null:
				noms.held_c += int(nom.nominee == c.id)
				noms.held_x += int(nom.nominee == x.id)
			votes_ok = votes_ok and MartyrDeclare.holds_vote(w, m, c.id) == ("" if spent else "good") and MartyrDeclare.spares(w, m, c.id) == (not spent) and not MartyrDeclare.spares(w, m, x.id)
			# Nor asks the player to keep a Lookout on them (Argon on #913).
			var vs = VigilSuspect.top_suspect(w, m, 0.0)
			vigil_ok = vigil_ok and (vs != null and (vs.id == c.id) == spent)
			# Silenced, it can't declare tonight: nothing to hold back for.
			m.silenced = true
			silenced_ok = silenced_ok and not MartyrDeclare.spares(w, m, c.id)
			m.silenced = false
			# The one it would die for already on the block: that isn't who it would rather see hanged,
			# so it still names another, and doesn't vote no on them for the block's sake.
			if not spent:
				w.meeting["block"] = c.id
				var nom_b = MindMeeting._good_nomination(w, m, w.meeting, c.id)
				block_noms.held_x += int(nom_b != null and nom_b.nominee == x.id)
				block_noms.held_null += int(nom_b == null)
				var keep_s: Dictionary = m.suspicion.duplicate()
				var keep_t: Dictionary = m.npc_trust.duplicate()
				var before: int = w.dlog.entries.size()
				MindVote.vote(w, m, x.id, y.id, false, "", 0)
				for i in range(before, w.dlog.entries.size()):
					vote_block_ok = vote_block_ok and not str(w.dlog.entries[i].get("data", {})).contains("prefers_block")
				m.suspicion = keep_s  # the vote thinks it over first: put back what the checks below set
				m.npc_trust = keep_t
				w.meeting["block"] = ""
			# Two others suspected more: it would still die for c at 55%, so it says nothing against them.
			m.suspicion[c.id] = 0.55
			m.suspicion[x.id] = 0.8
			m.suspicion[y.id] = 0.7
			top_ok = top_ok and MartyrDeclare.spares(w, m, c.id) == (not spent)
			# The nominee claiming its own gift doesn't change that.
			c.claim_public = true
			c.claimed_role = "martyr"
			counter_ok = counter_ok and MindSupport._counter_claim_ready(w, m, c) == spent
			c.claim_public = false
			c.claimed_role = ""
			for i in range(10):
				var said: Dictionary = MindSupport._choose_good(w, m, c, {"for_ids": [], "accused": 0, "spoken": [], "nominator": "", "case_facts": []})
				var tally: Dictionary = used if spent else held
				tally["support"] += int(said.get("side", "") == "against")
			# Either of the top two at 50% or more: no. Below that, the top suspect is no bar.
			m.suspicion[y.id] = 0.05
			m.suspicion[x.id] = 0.6
			top_ok = top_ok and MartyrDeclare.top_suspect(w, m, c.id) and MartyrDeclare.top_suspect(w, m, x.id) and not MartyrDeclare.spares(w, m, c.id) and MartyrDeclare.holds_vote(w, m, c.id) == "" and not MartyrDeclare.good_declares(w, m, c)
			m.suspicion[c.id] = 0.45
			m.suspicion[x.id] = 0.42
			top_ok = top_ok and not MartyrDeclare.top_suspect(w, m, c.id) and MartyrDeclare.good_declares(w, m, c)
			# Its beloved, untrusted, is its first suspect and c its second: it accuses neither (Codex on #913).
			if not spent:
				m.secret_mod = "unrequited"
				m.beloved = x.id
				m.suspicion[x.id] = 0.48
				var acc_b = MindMeeting._public_accusation(w, m)
				beloved_ok = beloved_ok and (acc_b == null or not (c.id in acc_b.fact.subject or x.id in acc_b.fact.subject))
				w.meeting["accusations"] = []
				m.secret_mod = ""
				m.beloved = ""
				m.suspicion[x.id] = 0.42
			var acc = MindMeeting._public_accusation(w, m)
			if acc != null:
				var of_c: bool = c.id in acc.fact.subject
				if spent:
					used["accuse"] += int(of_c)
				else:
					held["accuse" if of_c else "other"] += 1
	print("a Martyr with someone it would die for as its top suspect: accused them %d, its next suspect %d, spoke against them %d; gift used: accused %d, spoke against %d" % [held.accuse, held.other, held.support, used.accuse, used.support])
	_check(held.accuse == 0 and held.support == 0, "a Martyr doesn't accuse someone it would die for, or speak against them")
	_check(held.other > 0, "it accuses its next suspect instead")
	_check(used.accuse > 0 and used.support > 0, "once its gift is used it does both")
	print("nominations over %d deals: the one it would die for %d, its next suspect %d; gift used: the first %d" % [deals.size(), noms.held_c, noms.held_x, noms.used_c])
	_check(noms.held_c == 0 and noms.held_x > 0 and noms.used_c > 0, "it nominates its next suspect, never the one it would die for until its gift is used")
	_check(top_ok, "it won't die for either of its top two suspects at 50% or more, but will for a third, or for a top suspect below that")
	_check(counter_ok, "nor does it call them a liar over its own gift, until it's used")
	_check(beloved_ok, "with its beloved its first suspect, it still doesn't accuse the next one if it would die for them")
	_check(votes_ok, "nor does it hold its vote once its gift is used")
	_check(vigil_ok, "it doesn't ask the player to keep a Lookout on someone it would die for, until its gift is used")
	_check(silenced_ok, "a silenced Martyr spares no one: it can't declare tonight")
	print("with the one it would die for on the block: nominates its next suspect %d, nobody %d" % [block_noms.held_x, block_noms.held_null])
	_check(block_noms.held_x > 0, "with the one it would die for on the block, it still nominates its next suspect")
	_check(vote_block_ok, "and its vote on another isn't held down by preferring the block")

func _bar_falls() -> void:
	var s: Dictionary = _setup(7005)
	var w = s.w
	var full: float = MartyrDeclare.sure_bar(w, s.c)
	var killed := 0
	for x in w.living():
		if x != s.m and x != s.c and w.living().size() > 4:
			x.alive = false
	var late: float = MartyrDeclare.sure_bar(w, s.c)
	_check(is_equal_approx(full, float(Tuning.Roles.MARTYR.sure_start)) and is_equal_approx(late, float(Tuning.Roles.MARTYR.sure_end)), "the bar falls from sure_start to sure_end as the town shrinks to four (%.2f, %.2f)" % [full, late])

func _player_no_bump() -> void:
	var s: Dictionary = _setup(7006)
	var w = s.w
	var base_bar: float = MartyrDeclare.sure_bar(w, s.c)
	s.m.credibility = 0.2
	var b_low: float = MartyrDeclare.player_no_bump(s.m)
	s.m.credibility = 0.5
	var b_mid: float = MartyrDeclare.player_no_bump(s.m)
	s.m.credibility = 0.9
	var b_hi: float = MartyrDeclare.player_no_bump(s.m)
	_check(is_equal_approx(b_low, 0.0) and is_equal_approx(b_mid, 0.03) and is_equal_approx(b_hi, 0.12), "player_no_bump scales from 0.0 (low cred) to 0.03 (0.5) to 0.12 (0.9) (%.3f, %.3f, %.3f)" % [b_low, b_mid, b_hi])
	# Borderline good belief (base_bar - 0.08): fails without player no or at cred=0.5, passes at cred=0.9 with player no.
	s.m.suspicion[s.c.id] = 1.0 - (base_bar - 0.08)
	s.m.credibility = 0.5
	w.meeting["player_votes_no"] = true
	var h_mid: String = MartyrDeclare.holds_vote(w, s.m, s.c.id)
	var d_mid: bool = MartyrDeclare.good_declares(w, s.m, s.c, {"player_yes": false})
	s.m.credibility = 0.9
	w.meeting["player_votes_no"] = false
	var h_yes: String = MartyrDeclare.holds_vote(w, s.m, s.c.id)
	var d_yes: bool = MartyrDeclare.good_declares(w, s.m, s.c, {"player_yes": true})
	w.meeting["player_votes_no"] = true
	var h_hi: String = MartyrDeclare.holds_vote(w, s.m, s.c.id)
	var d_hi: bool = MartyrDeclare.good_declares(w, s.m, s.c, {"player_yes": false})
	_check(h_mid == "" and not d_mid and h_yes == "" and not d_yes and h_hi == "good" and d_hi, "high-credibility player voting no tips a borderline nominee into holding vote and declaring")

## A bluffer switching its untold cover to the Martyr doesn't volunteer the old cover's readings
## (Codex on #641).
func _bluffer_drops_old_cover() -> void:
	var cases := 0
	var shadows := 0
	var ok := true
	for sd in range(7100, 7300):
		var s: Dictionary = _setup(sd)
		var w = s.w
		s.m.npc_trust[s.c.id] = 0.1
		var ev: Array = w.evil_team().filter(func(e): return e.alive and not e.claim_public)
		if ev.is_empty():
			continue
		var e0 = ev[0]
		w.evil_plan["bluffs"][e0.id] = "seer"
		e0.info_log.append({"day": 1, "role": "seer", "fake": true, "shared": false, "true": false, "data": {"pair": [s.c.id, s.m.id], "yes": true}, "text": "an old Seer bluff"})
		# And one it was keeping quiet (Codex on #641, second finding).
		e0.info_log.append({"quiet": true, "hold_until": w.day, "day": w.day, "role": "seer", "fake": true, "shared": false, "true": false, "data": {"pair": [s.c.id, s.m.id], "yes": false}, "text": "a held-back Seer bluff"})
		# Its shadow (what its good self would believe) takes the Seer bluff as its own reading.
		Mind.update_from_own_info(w)
		var had_shadow: bool = e0.shadow != null and e0.shadow.info_log.any(func(x): return x.get("role", "") == "seer")
		w.end_meeting()
		var decl: Dictionary = w.meeting.get("martyr_declared", {})
		if str(decl.get("by", "")) != e0.id:
			continue
		cases += 1
		Evil.make_fake_info(w)
		var old: Array = e0.info_log.filter(func(x): return x.get("role", "") == "seer")
		ok = ok and old.all(func(x): return not x.get("shared", false) and x.get("disowned", false)) and not decl.get("facts", []).any(func(f): return str(f.get("role", "")) == "seer")
		# Its shadow is now a Martyr's, without the Seer bluff's evidence (Codex on #641, third).
		if had_shadow:
			shadows += 1
			ok = ok and e0.shadow.role == "martyr" and not e0.shadow.info_log.any(func(x): return x.get("role", "") == "seer")
	_check(cases >= 5 and shadows >= 5 and ok, "a bluffer's old cover's untold readings aren't volunteered with the declaration, and its shadow drops them (%d cases, %d with a shadow)" % [cases, shadows])

