## The Vindictus (Michael, Dec 24): a Demon that kills as the base one does, and on a night after a Minion's hanging can't be
## seen out itself (Michael, Dec 29: "let's hide only the demon"; before, nobody could). Checks, on real hangings and nights:
##   - dark: no window, street, lookout or Night Watch sees the Demon, and nobody takes it to have stayed in; everyone
##     else is seen as ever; the kill and its trace as usual, and the Lamplighter's count true;
##   - not dark: a good soul's hanging, one the curse turned, or another Demon on the script;
##   - a Marked soul's hanging brings it at the Storyteller's rate, and evil isn't told;
##   - evil frames nobody by a sighting of a night it knows was dark;
##   - whoever is the Demon later, it's the one of that night who was hidden.
##   godot --headless --path . --script res://tools/test_vindictus.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Evil = preload("res://sim/evil.gd")
const ScriptDef = preload("res://sim/script_def.gd")
const Tuning = preload("res://sim/tuning.gd")
const FixtureSeeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	# Whether a made-up sighting is worth telling has its own suite (test_invented_sightings); here evil tells what it has.
	preload("res://sim/invented_sightings.gd").enabled = false
	_dark()
	_not_dark()
	_marked()
	_scion()
	print("Vindictus: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## Nightfall on day 2 of a ten-person deal with this Demon, a good Night Watch, a good Lamplighter and two Minions.
func _deal(demon: String = "vindictus") -> Dictionary:
	var script := func():
		var sc = ScriptDef.default_script()
		sc.demons = [demon]
		sc.forced = ["nightwatch", "lamplighter", "poisoner"]
		return sc
	var f: Dictionary = FixtureSeeds.search_deal(func(g):
		var w = g.w
		var nw = w.living_with_role("nightwatch")
		var la = w.living_with_role("lamplighter")
		var mins: Array = w.evil_team().filter(func(m): return m.id != w.demon_id)
		if nw == null or la == null or nw.secret_mod == "delusional" or la.secret_mod == "delusional" or mins.size() < 2 or w.living_with_role("sexton") != null:
			return {}
		# The Minion to hang: not the Poisoner, whose walk is one to be seen, nor a Revenant or a Scion.
		for m in mins:
			if m.role in ["changeling", "maniac"]:
				return {"nw": nw, "la": la, "minion": m}
		return {}, 10, FixtureSeeds.SEEDS_FROM, 400, script)
	if f.is_empty():
		check(false, "a deal with a %s, a watch, a Lamplighter and a Minion to hang" % demon)
		return {}
	f["w"] = f.g.w
	f.w.day = 2
	f.w.phase = C.EVENING
	return f

func _night_beliefs(w) -> Array:
	var out: Array = []
	for m in w.npcs:
		out.append_array(m.beliefs.filter(func(b): return int(b.get("day", -1)) == 2 and int(b.get("phase", -1)) == C.NIGHT and str(b.get("kind", "")) in ["saw", "stayed_in", "own_face"]))
	return out

func _reading(n) -> Dictionary:
	for e in n.info_log:
		if str(e.get("role", "")) == n.role and int(e.get("day", -1)) == 2:
			return e
	return {}

func _dark() -> void:
	var f: Dictionary = _deal()
	if f.is_empty():
		return
	var w = f.w
	check(w.demon().role == "vindictus" and C.is_demon("vindictus") and not C.is_day_demon("vindictus"), "the Vindictus is dealt as the Demon, and walks")
	w.execute(f.minion.id, {"by": "player"})
	w.player_vigil = w.demon().home_block   # watching the Demon's own door
	var alive: int = w.living().size()
	w.resolve_night()
	check(w.is_dark(2) and not bool(w.dark_nights[2].marked), "a Minion hanged that day: the night is dark")
	check(w.night_walkers.any(func(wk): return wk.id == w.demon_id), "the Demon walked")
	var of_demon := func() -> Array: return _night_beliefs(w).filter(func(b): return str(b.get("who", "")) == w.demon_id and not b.get("fake", false))
	check(of_demon.call().is_empty(), "nobody saw it, or took it to have stayed in (%s)" % str(of_demon.call()))
	var leaving: Array = w.night_walkers.filter(func(wk): return C.vigil_sees_path(w.player_vigil, wk.path, w.by_id[wk.id].home_block)).map(func(wk): return wk.id)
	check(w.demon_id in leaving and not w.demon_id in w.player_vigil_seen, "nor did the player's lookout, on its own street")
	_seen_or_not(w, of_demon)
	var watch: Dictionary = _reading(f.nw)
	check(watch.is_empty() or f.nw.gift_broken() or not (watch.data.out and watch.data.who == w.demon_id), "the Night Watch didn't see it (%s)" % str(watch.get("text", "")))
	var lamp: Dictionary = _reading(f.la)
	var out: int = w.night_walkers.filter(func(wk): return wk.id != f.la.id).size()
	check(lamp.is_empty() or f.la.gift_broken() or (int(lamp.data.count) == out and out > 0), "the Lamplighter still counts who's out (%s, %d out)" % [str(lamp.get("data", {})), out])
	check(w.living().size() == alive - 1 or w.dlog.entries.any(func(e): return e.type == "kill_failed" and int(e.day) == 2), "and the kill went ahead")
	# Evil keeps to it.
	check(Evil.knows_dark(w, 2), "evil knows: it was its own Minion")
	w.day = 3
	w.phase = C.MORNING
	Evil.plan_daily_frame(w)
	check(w.evil_plan["planter_sighting"].is_empty(), "so it plants no sighting of that night")
	check(w.evil_team().filter(func(m): return m.alive).all(func(m): return Evil.fake_night_sighting(w, m, 2) == null), "and makes none up when asked")
	# The other ways it could make one up (the stand-in review of #1409), each draw set to yes. Injected: a frame to
	# aim at, and an outing it can't explain on a script with a Changeling that's dead.
	w.decision_draw_override = func(_d, _p, _who, _topic, _target, _event, _draw, _n): return 0.0
	var teller = w.evil_team().filter(func(m): return m.alive)[0]
	var OwnFace = load("res://sim/own_face.gd")
	var was_role: String = teller.claimed_role
	teller.claimed_role = "seer"
	teller.history[w.time_key(2, C.NIGHT)] = "night:docks"
	if not "changeling" in w.case_script.minions:
		w.case_script.minions.append("changeling")
	for m in w.npcs:
		if m.role == "changeling":
			m.alive = false
			m.death_day = 2
			m.death_cause = "executed"
	var frame: String = load("res://sim/evil_frames.gd").plant_target(w, true)
	# A Night Watch the Demon took on the dark night itself, so they'd have stood that watch (injected: someone good, as if killed then).
	var gone = w.living_good().filter(func(m): return m.id != frame)[0]
	var gone_was: Array = [gone.death_day, gone.death_cause]
	gone.death_day = 2
	gone.death_cause = "demon"
	var late := func() -> Dictionary: return Evil._fake_dead_reading(w, teller, gone, "nightwatch", frame, 2, true)
	check(Evil.fake_gossip(w, teller) == null and not OwnFace.fake_pays(w, teller, 2) and late.call().is_empty(), "nor by a tavern rumour, its own face met, or a dead Night Watch's word")
	var dark: Dictionary = w.dark_nights
	w.dark_nights = {}
	check(Evil.fake_gossip(w, teller) != null and OwnFace.fake_pays(w, teller, 2) and not late.call().is_empty(), "all three of which it could on another night")
	w.dark_nights = dark
	gone.death_day = gone_was[0]
	gone.death_cause = gone_was[1]
	w.decision_draw_override = Callable()
	teller.claimed_role = was_role
	w.day = 2
	w.phase = C.NIGHT
	var walk: Dictionary = w.night_walkers.filter(func(wk): return wk.id == w.demon_id)[0]
	check(not w.demon_id in w._evil_faces_on(walk.block), "and it doesn't take a watch that missed its Demon for a wrong one")
	w.dark_nights = {}
	check(w.demon_id in w._evil_faces_on(walk.block), "where on another night it would look for its Demon")
	w.dark_nights = dark
	var e = w.evil_team().filter(func(m): return m.alive)[0]
	var bluff: Dictionary = C.role_def("nightwatch").generate_bluff_reading(w, e, w.evil_plan, str(w.evil_plan.get("scapegoat", "")), null, [])
	check(not (bluff.entry.data.out and (w.by_id[bluff.entry.data.who].is_evil() or load("res://sim/evil_frames.gd").is_frame(w, bluff.entry.data.who))), "a Night Watch bluff names no frame of evil's as out, nor one of its own (%s)" % str(bluff.entry.text))
	# Whoever is the Demon later. Injected: a Scion's rise, as it leaves the two of them.
	var was_demon: String = w.demon_id
	w.demon_id = e.id if e.id != was_demon else w.living_good()[0].id
	check(w.hidden_on(2, was_demon) and not w.hidden_on(2, w.demon_id), "it's the Demon of that night who was hidden, whoever is now")
	w.demon_id = was_demon

## The same night's sightings drawn thirty times over: the Demon is never seen, though others are; with the rule lifted, it is.
func _seen_or_not(w, of_demon: Callable) -> void:
	var dark: Dictionary = w.dark_nights
	var vigil: String = w.player_vigil
	var clear := func(): 
		for m in w.npcs:
			m.beliefs = m.beliefs.filter(func(b): return not (int(b.get("day", -1)) == 2 and int(b.get("phase", -1)) == C.NIGHT))
	var kept: Dictionary = {}
	for m in w.npcs:
		kept[m.id] = m.beliefs.duplicate()
	var seen_vigil: Array = w.player_vigil_seen.duplicate()
	for lifted in [false, true]:
		w.dark_nights = {} if lifted else dark
		clear.call()
		for i in range(30):
			w._night_sightings()
		var saw: Array = _night_beliefs(w).filter(func(b): return b.kind == "saw")
		if lifted:
			check(saw.any(func(b): return b.who == w.demon_id) and w.demon_id in w.player_vigil_seen, "without the rule, the same walk is seen")
		else:
			check(of_demon.call().is_empty() and not saw.is_empty(), "thirty nights' chances: never the Demon, and others as ever (%d sightings)" % saw.size())
			check(_night_beliefs(w).any(func(b): return b.kind == "stayed_in"), "and neighbours are seen to stay in")
	w.dark_nights = dark
	w.player_vigil = vigil
	w.player_vigil_seen = seen_vigil
	for m in w.npcs:
		m.beliefs = kept[m.id]

func _not_dark() -> void:
	var f: Dictionary = _deal()
	if f.is_empty():
		return
	var w = f.w
	var good = w.living_good().filter(func(m): return m != f.nw and m != f.la and m.secret_mod == "" and not m.role in ["martyr", "veteran"])[0]
	w.execute(good.id, {"by": "player"})
	w.resolve_night()
	check(not w.is_dark(2), "a good soul hanged: an ordinary night")
	check(w.visible_walkers().size() == w.night_walkers.size() and not w.night_walkers.is_empty(), "whose walkers can be seen")
	var t: Dictionary = _deal()
	var turned = t.w.living_good().filter(func(m): return m != t.nw and m != t.la and m.secret_mod == "" and not m.role in ["martyr", "veteran"])[0]
	t.w.turn_evil(turned, "test")   # as the Revenant's curse does
	t.w.execute(turned.id, {"by": "player"})
	check(C.role_def("vindictus").dark_tonight(t.w, t.w.demon()).is_empty(), "nor does one the curse turned count as a Minion")
	var o: Dictionary = _deal("demon")
	o.w.execute(o.minion.id, {"by": "player"})
	o.w.resolve_night()
	check(o.w.dark_nights.is_empty(), "with the base Demon, a hanged Minion changes nothing")

## Seneschal's small calls (Dec 24): a Scion, before and after it rises, the Demon's own hanging, and the bell.
func _scion() -> void:
	var script := func():
		var sc = ScriptDef.default_script()
		sc.demons = ["vindictus"]
		sc.forced = ["scion", "sexton"]
		return sc
	var find := func(g):
		var sc = g.w.living_with_role("scion")
		var sx = g.w.living_with_role("sexton")
		return {} if sc == null or sx == null else {"scion": sc}
	var f: Dictionary = FixtureSeeds.search_deal(find, 10, FixtureSeeds.SEEDS_FROM, 400, script)
	if f.is_empty():
		check(false, "a deal with a Scion and a Sexton")
		return
	var w = f.g.w
	w.day = 2
	w.phase = C.EVENING
	w.execute(f.scion.id, {"by": "player"})
	w.sexton_suppression_night = 2   # as the bell tolled tonight leaves it
	w._settle_dark()
	check(w.is_dark(2), "a hanged Scion counts as a Minion, and the bell doesn't stop the dark")
	f = FixtureSeeds.search_deal(find, 10, FixtureSeeds.SEEDS_FROM, 400, script)
	w = f.g.w
	w.day = 2
	w.phase = C.EVENING
	w.execute(w.demon_id, {"by": "player"})
	check(w.demon_id == f.scion.id and f.scion.role == "vindictus" and f.scion.alive, "the Demon hanged, the Scion rises as the Vindictus")
	w._settle_dark()
	check(not w.is_dark(2), "and the Demon's hanging brings no dark")
	w.day = 3
	check(C.role_def("vindictus").dark_tonight(w, w.demon()).is_empty(), "nor does it the night after")
	var other: Array = w.evil_team().filter(func(m): return m.alive and m.id != w.demon_id and C.is_minion(m.role))
	check(not other.is_empty(), "another Minion lives")
	if not other.is_empty():
		w.phase = C.EVENING
		w.execute(other[0].id, {"by": "player"})
		w._settle_dark()
		check(w.is_dark(3), "and the risen Scion's own nights go dark, once a Minion hangs")

func _marked() -> void:
	var f: Dictionary = _deal()
	if f.is_empty():
		return
	var w = f.w
	var mk = w.living_good().filter(func(m): return m != f.nw and m != f.la and not m.role in ["martyr", "veteran"])[0]
	mk.secret_mod = "marked"   # injected: the deal has one burden, and not always this one
	w.execute(mk.id, {"by": "player"})
	w.storyteller.lean = "neutral"
	var n: int = 0
	for i in 400:
		var d: Dictionary = C.role_def("vindictus").dark_tonight(w, w.demon())
		n += int(not d.is_empty() and bool(d.marked))
	# 65% of 400, three standard deviations either way.
	check(absf(n / 400.0 - Tuning.Setup.MARKED_CHECK_CHANCE) < 0.075, "a Marked soul's hanging brings the dark at the Storyteller's neutral rate (%.2f)" % (n / 400.0))
	w.dark_nights[2] = {"hanged": mk.id, "marked": true}
	check(w.is_dark(2) and not Evil.knows_dark(w, 2), "and evil isn't told")
