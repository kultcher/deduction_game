extends SceneTree
## Evil doesn't use an excuse the town has been told can't be true, on its Insight (sim/denied_excuse.gd; Michael, Dec 27; playtest 76676).
## The deals are real ones found by set-up alone: ten people, a Minion that walks, a script with the Changeling, the Ill-Omened and the Confessor,
## and no Changeling dealt. The Gainsayer's word, the Gravedigger's and the Town Hall's record are injected as the game files them, since a deal
## seldom has the one a check needs. Draws are steered through w.decision_draw_override (#1016).

const C = preload("res://sim/content.gd")
const Denied = preload("res://sim/denied_excuse.gd")
const Confront = preload("res://sim/confront.gd")
const OwnFace = preload("res://sim/own_face.gd")
const Burdens = preload("res://sim/burdens.gd")
const Excuse = preload("res://sim/confessor_excuse.gd")
const Evil = preload("res://sim/evil.gd")
const Gainsayer = preload("res://sim/roles/gainsayer.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks: int = 0
var fails: int = 0
var draw_to: float = 0.0


func _check(ok: bool, what: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1


func _steer(_day, _phase, _id, topic, _target, _event, draw, _n):
	return draw_to if topic == "denied_excuse" else draw


## A fresh copy of the deal: {w, n: the evil one, told: someone good who speaks, blk}.
func _fresh(sd: int) -> Dictionary:
	var g = load("res://game/game.gd").new()
	g.detailed_logging = false
	g.new_case(sd, 10)
	var w = g.w
	for r in ["changeling", "revenant"]:
		if not r in w.case_script.minions:
			w.case_script.minions.append(r)   # injected: the script's lists only; nobody is dealt it
	for r in ["confessor", "gainsayer", "gravedigger", "veteran"]:
		if not r in w.case_script.town:
			w.case_script.town.append(r)
	if not "ill_omened" in w.case_script.secrets:
		w.case_script.secrets.append("ill_omened")
	w.decision_draw_override = Callable(self, "_steer")
	w.day = 2
	w.phase = C.EVENING
	var n = w.evil_team().filter(func(m): return m.id != w.demon_id and m.role != "scion")[0]
	n.traits["insight"] = 0.8
	n.claimed_role = ""
	n.claim_public = false
	w.evil_plan["bluffs"][n.id] = "clerk"
	var blk: String = C.BLOCKS.keys().filter(func(b): return b != n.home_block)[0]
	n.history[w.time_key(1, C.NIGHT)] = "night:" + blk
	return {"g": g, "w": w, "n": n, "by": w.living_good()[0], "blk": blk}


## `by` tells the town a reading.
func _tell(x: Dictionary, role: String, data: Dictionary, day: int) -> void:
	FixtureSeeds.inject_claim(x.by, role, true, "only the word it gives the town matters here")
	var e: Dictionary = {"role": role, "day": day, "data": data, "shared": true, "true": true, "text": "x"}
	x.by.info_log.append(e)
	Evil.note_told_town(x.w, x.by.id, e)


func _initialize() -> void:
	var found: Dictionary = FixtureSeeds.search_deal(func(g):
		var w = g.w
		return {"ok": true} if not w.npcs.any(func(m): return m.role == "changeling" or m.secret_mod == "ill_omened") \
			and w.evil_team().any(func(m): return m.id != w.demon_id and m.role != "scion") and not C.is_day_demon(str(w.demon().role)) and not C.is_delayed_demon(str(w.demon().role)) else {}, 10)
	_check(not found.is_empty(), "a deal with no Changeling and no Ill-Omened")
	if not found.is_empty():
		_run(int(found.seed))
		_beside_monitor(int(found.seed))
	_kept_fact()
	print("test_denied_excuse: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


func _run(sd: int) -> void:
	var said := {"minion": "changeling", "secret": "ill_omened", "person": ""}
	# Nothing denied: as before.
	var x: Dictionary = _fresh(sd)
	_check(Confront.changeling_fits(x.w, x.n, 1, x.blk) and OwnFace.fake_pays(x.w, x.n, 1) and not Denied.avoids(x.w, x.n, "ill_omened"), "nothing said against them: every excuse stands")

	# A Gainsayer has said so: a sharp one minds, and a dull draw blunders on.
	x = _fresh(sd)
	_tell(x, "gainsayer", said, 0)
	draw_to = 0.0
	_check(not Confront.changeling_fits(x.w, x.n, 1, x.blk) and not OwnFace.fake_pays(x.w, x.n, 1), "told there's no Changeling: it blames none, nor says it met its own face")
	_check(Denied.avoids(x.w, x.n, "ill_omened") and not Burdens.evil_burden_bluff(x.w, x.n, "ill_omened", "test"), "told nobody is Ill-Omened: it doesn't claim the omen")
	_check(not Denied.avoids(x.w, x.n, "marked"), "but the Mark, which nobody denied, is open to it")
	draw_to = 0.99
	_check(not Confront.changeling_fits(x.w, x.n, 1, x.blk), "asked again, it hasn't changed its mind")
	x = _fresh(sd)
	_tell(x, "gainsayer", said, 0)
	_check(Confront.changeling_fits(x.w, x.n, 1, x.blk) and OwnFace.fake_pays(x.w, x.n, 1) and not Denied.avoids(x.w, x.n, "ill_omened"), "or it doesn't see it, and blunders into them")
	draw_to = 0.5   # under its Insight of 0.8, over a dull one's
	x = _fresh(sd)
	_tell(x, "gainsayer", said, 0)
	x.n.traits["insight"] = 0.2
	_check(Confront.changeling_fits(x.w, x.n, 1, x.blk), "on its Insight")
	draw_to = 0.0

	# A Rumormonger has named another burden, and there's one in a case (playtest 54238), claimed for a reason or unprompted.
	x = _fresh(sd)
	if not "marked" in x.w.case_script.secrets:
		x.w.case_script.secrets.append("marked")   # injected: the script's list only
	var two: Array = x.w.living_good().slice(1, 3).map(func(m): return m.id)
	_tell(x, "rumormonger", {"pair": two, "secret": "delusional"}, 0)
	_check(Denied.avoids(x.w, x.n, "marked") and not Burdens.evil_burden_bluff(x.w, x.n, "marked", "test"), "told of a Delusional: it doesn't claim the Mark")
	var silent := func(y: Dictionary) -> bool:   # over every night's draw of its own, since that one isn't steered
		y.n.known_secrets.clear()   # in this deal a real holder of the Mark has told it in private, which would stop it by itself
		for d in range(2, 400):
			y.w.day = d
			if not Burdens.evil_silence_claim(y.w, y.n).is_empty():
				return true
		return false
	_check(not silent.call(x), "nor unprompted")
	_check(not Denied.denials(x.w, x.n, "delusional").any(func(d): return d.who == x.by.id) and Confront.changeling_fits(x.w, x.n, 1, x.blk), "it denies neither its own burden nor a Changeling")
	var plain: Dictionary = _fresh(sd)
	if not "marked" in plain.w.case_script.secrets:
		plain.w.case_script.secrets.append("marked")
	_check(silent.call(plain), "where with nothing said it would, sooner or later")

	# What it keeps to.
	x = _fresh(sd)
	Confront._settle(x.n, 1, true)
	_tell(x, "gainsayer", said, 0)
	_check(Confront.changeling_fits(x.w, x.n, 1, x.blk), "it has already blamed a Changeling for that night: it keeps to its story")
	x = _fresh(sd)
	_tell(x, "gainsayer", said, 0)
	x.by.info_log[-1]["withdrawn_day"] = 2
	_check(Confront.changeling_fits(x.w, x.n, 1, x.blk), "a word since taken back denies nothing")
	x = _fresh(sd)
	x.by.info_log.append({"role": "gainsayer", "day": 0, "data": said, "shared": true, "true": true, "text": "x"})
	_check(Confront.changeling_fits(x.w, x.n, 1, x.blk), "nor one the town hasn't heard")
	var good = x.w.living_good()[1]
	_tell(x, "gainsayer", said, 0)
	_check(Confront.changeling_fits(x.w, good, 1, x.blk), "a good person's honest guess isn't affected")

	# A Gravedigger who found the Changeling, from the night of the hanging on.
	x = _fresh(sd)
	x.w.day = 3
	_tell(x, "gravedigger", {"executed": x.w.living_good()[2].id, "role": "changeling"}, 2)
	_check(Confront.changeling_fits(x.w, x.n, 1, x.blk) and not Confront.changeling_fits(x.w, x.n, 2, x.blk), "the Changeling was hanged on day 2: no excuse for the second night, but one for the first")

	# The Town Hall's record: the Confessor or the Veteran, not both, and someone claims the Veteran.
	x = _fresh(sd)
	x.n.work = "tavern"
	var tb: String = C.loc_block("tavern")
	var had: String = Excuse.excuse_place(x.w, x.n, 1, tb)
	var card: Dictionary = {"kind": "town_hall", "subject": [], "roles": ["confessor", "veteran"], "source": "player", "day": 1, "phase": C.MORNING, "text": "x"}
	var mind = x.n.shadow if x.n.shadow != null else x.n
	mind.ledger["test_record"] = {"eid": "test_record", "meta": {"workshop_card": load("res://workshop/live_evidence.gd").normalize_card(card)}}
	var alone: String = Excuse.excuse_place(x.w, x.n, 1, tb)
	FixtureSeeds.inject_claim(x.by, "veteran", true, "only the claim matters here")
	x.w.public_claims.append({"who": x.by.id, "role": "veteran", "day": 1})
	_check(had == "tavern" and alone == "tavern" and Excuse.excuse_place(x.w, x.n, 1, tb) == "", "shown a record with the Confessor or the Veteran, once someone claims the Veteran it doesn't blame a Confessor (%s, %s)" % [had, alone])


## A Monitor on the script, then one claimed (Michael, Dec 29).
func _beside_monitor(sd: int) -> void:
	var on := func(bluff: bool) -> Dictionary:
		var x: Dictionary = _fresh(sd)
		if not "monitor" in x.w.case_script.town:
			x.w.case_script.town.append("monitor")   # injected: on the script, dealt to nobody evil knows of
		x.w.bluffs = x.w.bluffs.filter(func(r): return r != "monitor") + (["monitor"] if bluff else [])
		return x
	var claim := func(x: Dictionary, who) -> void:
		FixtureSeeds.inject_claim(who, "monitor", true, "only the claim matters here")
		x.w.public_claims.append({"who": who.id, "role": "monitor", "day": 1})
	var x: Dictionary = on.call(false)
	var alone: Dictionary = Denied._monitor_risk(x.w, x.n, 1)
	draw_to = 0.0
	_check(alone.chance > 0.0 and alone.chance < 1.0 and not Confront.changeling_fits(x.w, x.n, 1, x.blk) and not OwnFace.fake_pays(x.w, x.n, 1), "with a Monitor on the script, it may think better of blaming a Changeling, or its own face (%.2f)" % alone.chance)
	_check(Denied._monitor_risk(x.w, x.n, 0).is_empty(), "not over the night before you arrived, of which a Monitor learns nothing")
	x = on.call(true)
	_check(Denied._monitor_risk(x.w, x.n, 1).is_empty() and Confront.changeling_fits(x.w, x.n, 1, x.blk), "nor when the Monitor is evil's own bluff, so nobody good has it")
	# One draw between the two chances: it takes the risk until somebody claims the Monitor.
	x = on.call(false)
	var later: Dictionary = on.call(false)
	claim.call(later, later.by)
	var claimed: Dictionary = Denied._monitor_risk(later.w, later.n, 1)
	_check(claimed.chance > alone.chance, "a claimed Monitor is the greater risk (%.2f, from %.2f)" % [claimed.chance, alone.chance])
	draw_to = 0.8 * (alone.chance + claimed.chance) / 2.0   # its Insight is 0.8
	var before: bool = Confront.changeling_fits(x.w, x.n, 1, x.blk)
	claim.call(x, x.by)
	_check(before and not Confront.changeling_fits(x.w, x.n, 1, x.blk), "so on one draw it uses the excuse beforehand, and not once there's a claim")
	x = on.call(false)
	claim.call(x, x.w.evil_team().filter(func(m): return m != x.n)[0])
	_check(Denied._monitor_risk(x.w, x.n, 1).get("who", "") == "script", "a teammate's claim worries it no more than none")
	x = on.call(false)
	claim.call(x, x.by)
	x.by.alive = false
	x.by.death_day = 2
	for cause in ["executed", "demon"]:   # hanged before the second night's readings, or murdered in that night
		x.by.death_cause = cause
		_check(not Denied._monitor_risk(x.w, x.n, 1).is_empty() and Denied._monitor_risk(x.w, x.n, 2).is_empty(), "a claimed Monitor who has died (%s) could speak only of the nights before" % cause)
	draw_to = 0.0


static func _with_gainsayer():
	var s = ScriptDef.default_script()
	s.name = "Denied excuse test"
	s.town = s.town.map(func(r): return "gainsayer" if r == "surveyor" else r)
	s.forced = ["gainsayer"]
	return s


## A real Gainsayer who kept the burden back, told the town the first two facts, and only later tells the third (Bailiff and Codex on #1564).
func _kept_fact() -> void:
	var found: Dictionary = FixtureSeeds.search(1, func(g):
		var gs = g.w.living_with_role("gainsayer")
		return {"gs": gs} if gs != null and gs.secret_mod == "" and not gs.gift_broken() and gs.info_log.size() == 1 \
			and g.w.evil_team().any(func(m): return m.id != g.w.demon_id) else {}, 10, FixtureSeeds.SEEDS_FROM, 40, _with_gainsayer)
	_check(not found.is_empty(), "a real ten-person deal with a sound Gainsayer")
	if found.is_empty():
		return
	var w = found.g.w
	var gs = found.gs
	var n = w.evil_team().filter(func(m): return m.id != w.demon_id)[0]
	n.traits["insight"] = 0.8
	# Its first night's reading, given again with the keeping-back draw set by hand: the gift reads only on the first night.
	w.decision_draw_override = func(_d, _p, _w, topic, _t, _e, draw, _n): return 0.0 if topic in ["gainsayer_hold_back", "denied_excuse"] else draw
	var day: int = w.day
	w.day = 0
	gs.info_log[0] = C.role_def("gainsayer").generate_reading(w, gs, {}, load("res://sim/mind.gd"))
	w.day = day
	gs.info_log[0].merge({"day": 0, "role": "gainsayer", "shared": false}, true)
	var kept: String = str(gs.dialogue_memory.get(Gainsayer.HELD, {}).get("secret", ""))
	FixtureSeeds.inject_claim(gs, "gainsayer")
	MindMeeting._public_disclosure(w, gs, [], [])
	_check(kept != "" and gs.info_log[0].get("shared", false) and Evil.told_town(w, gs.id, 0, "gainsayer") and Gainsayer.holding(gs), "it tells the town two facts and keeps the burden back (%s)" % kept)
	Gainsayer.release_held(w, gs, "it told the player")
	var late: Dictionary = gs.info_log[-1]
	_check(late.get("late", false) and str(late.data.secret) == kept and not Denied.avoids(w, n, kept), "the third fact, not yet told to the town, denies nothing")
	MindMeeting._public_disclosure(w, gs, [], [])
	_check(late.get("shared", false) and Denied.avoids(w, n, kept), "told to the town, it does")
