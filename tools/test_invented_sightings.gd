## When evil tells a sighting it made up (sim/invented_sightings.gd; Michael, Dec 29, after playtest 90566):
##   - not once the town is nearly sure of the liar, unless it's cornered;
##   - less often, by the share of a hanging that the vote of whoever is named would be; that costs nothing where they're nearly sure of it already;
##   - not where a teammate the town is nearly sure of has told the same;
##   - a careless liar may not stop to think of it, and a bluffed Night Watch's report is left alone.
## The town is a real deal, found by its cast. What people think of the liars, and the draws, are placed.
##   godot --headless --path . --script res://tools/test_invented_sightings.gd
extends SceneTree

const Seeds = preload("res://tools/fixture_seeds.gd")
const Evil = preload("res://sim/evil.gd")
const Invented = preload("res://sim/invented_sightings.gd")
const Social = preload("res://sim/social.gd")
const Mind = preload("res://sim/mind.gd")
const Tuning = preload("res://sim/tuning.gd")
const Doubt = preload("res://workshop/own_gift_doubt.gd")

var checks := 0
var fails := 0
var notice := 0.0   # stops to think
var cost := 0.99    # the cost doesn't stop it

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		fails += 1

func _init() -> void:
	var f: Dictionary = Seeds.search_deal(func(g):
		var team: Array = g.w.evil_team().filter(func(m): return m.alive and m.id != g.w.demon_id and str(g.w.evil_plan.bluffs.get(m.id, "")) != "nightwatch")
		return {"l": team[0], "mate": team[1], "t": g.w.living_good()[0]} if team.size() >= 2 else {}, 10)
	check(not f.is_empty(), "a town with two Minions (setup only)")
	if not f.is_empty():
		_run(f)
	print("Invented sightings: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

func _think(w, id: String, of: float) -> void:
	for m in w.living_good():
		_sure(m, id, of)

## Placed where a mind keeps the chances it last gave (OwnGiftDoubt.stage).
func _sure(m, id: String, of: float) -> void:
	if not m.has_meta(Doubt.META):
		Doubt.stage(m, {}, {}, [], {})
	m.get_meta(Doubt.META).posterior[id] = of

func _run(f: Dictionary) -> void:
	var w = f.g.w
	var l = f.l
	var t = f.t
	w.day = 3
	w.decision_draw_override = func(_d, _p, _who, topic, _target, _event, draw, _n): return {"sighting_notice": notice, "sighting_cost": cost, "direct_night_sightings": 0.0}.get(topic, draw)
	_think(w, l.id, 0.3)
	_think(w, f.mate.id, 0.3)
	var s: Dictionary = {"kind": "saw", "who": t.id, "loc": "", "block": l.home_block, "day": 2, "phase": 3, "how": "window", "detail": "street"}
	# Prepared, as the day's planter would have it.
	w.evil_plan["fake_sightings"]["%s:2" % l.id] = s
	var tells := func() -> bool: return Invented.tells(w, l, s)
	var said := func() -> bool: return Evil._bluff_reason_options(w, l, t).any(func(o): return "I saw them out" in o)
	check(tells.call() and said.call() and Evil.fake_night_sighting(w, l, 2, l.home_block) != null, "an ordinary liar tells it")
	# What it costs.
	var share: float = 1.0 / float(w.vote_threshold())
	cost = share - 0.01
	check(not tells.call() and not said.call() and Evil.fake_night_sighting(w, l, 2, l.home_block) == null, "it falls by one vote's share of a hanging (%.2f): held on every route" % share)
	cost = share + 0.01
	check(tells.call(), "and no more")
	cost = 0.0
	_sure(t, l.id, Tuning.Evil.TOWN_NEARLY_SURE)
	check(tells.call(), "it costs nothing where they're nearly sure of the liar already")
	_sure(t, l.id, 0.3)
	notice = 0.99
	check(tells.call(), "a careless liar doesn't stop to think of it")
	notice = 0.0
	cost = 0.99
	# A teammate's lost story.
	f.mate.told_to["town|sighting:%s:%s:2:3:docks" % [f.mate.id, t.id]] = true
	check(tells.call(), "a teammate the town still believes has said the same: it may join in")
	_think(w, f.mate.id, Tuning.Evil.TOWN_NEARLY_SURE)
	check(not tells.call() and not said.call(), "not one the town is nearly sure of (playtest 90566: Howell, after Greta)")
	f.mate.told_to.clear()
	check(tells.call(), "another night or another name would be no matter")
	_think(w, f.mate.id, 0.3)
	# Nobody would believe it.
	_think(w, l.id, Tuning.Evil.TOWN_NEARLY_SURE)
	check(not Evil.badly_exposed(w, l) and not tells.call(), "the town nearly sure of it: nobody would believe it")
	for i in range(6):
		w.public_log.append({"day": w.day, "kind": "nomination", "subjects": [l.id], "by": "player"})
	l.pressure = 1.0
	cost = 0.0
	check(Evil.badly_exposed(w, l) and tells.call(), "cornered, it tries it whatever the cost")
	_think(w, l.id, 0.3)
	check(not tells.call(), "badly exposed but not yet nearly caught isn't cornered")
	cost = 0.0
	# Left alone: what the town has already heard, and a bluffed Night Watch's report.
	l.told_to["town|sighting:%s:%s:2:3:%s" % [l.id, t.id, l.home_block]] = true
	check(tells.call(), "once told, it's told")
	l.told_to.clear()
	_asked_again(w, l, t)
	cost = 0.0
	l.info_log.append({"role": "nightwatch", "day": 2, "phase": 3, "fake": true, "shared": false, "data": {"block": l.home_block, "who": t.id, "out": true}, "text": "test"})
	check(tells.call(), "a bluffed Night Watch's report isn't held to this")
	l.info_log.pop_back()
	# A frame it would keep to itself is nothing to press a nomination with.
	var pocket := func() -> float: return Evil.scapegoat_readiness(w, l, t).pocket_ammo
	var kept: float = pocket.call()
	var omen_kept: float = Evil.omen_push_heat(w, l, t).heat
	cost = 0.99
	check(tells.call() and pocket.call() > kept and Evil.omen_push_heat(w, l, t).heat > omen_kept, "one it would tell makes it readier to nominate, one it would keep back doesn't (%.2f, %.2f)" % [pocket.call(), kept])
	cost = 0.0
	# Read as chances, not as the suspicion a vote goes by, which runs lower (90566: 60 where people were at 82 or more).
	for m in w.living_good():
		m.suspicion[l.id] = Tuning.Mind.MAX_SUSPICION
	check(not Invented.nearly_sure(w, l.id), "the town's chances are what's read")
	w.decision_draw_override = Callable()
	check(range(5).map(func(_i): return tells.call()).all(func(x): return x == tells.call()), "asked again, it answers the same")

## Asked about the night by the Demonologist, it tells; asked again when it wouldn't tell it now, it says the same (Bailiff's review, Dec 30).
func _asked_again(w, l, t) -> void:
	var saw := func() -> bool: return Mind.answer_night(w, l, 2).facts.any(func(x): return str(x.get("kind", "")) == "sighting" and t.id in x.get("subject", []))
	cost = 0.0
	check(not saw.call(), "asked about that night when it wouldn't tell, it keeps it back")
	cost = 0.99
	check(saw.call() and Invented.told_player(l, t.id, 2), "asked when it would, it tells the Demonologist")
	cost = 0.0
	check(saw.call(), "asked again when it wouldn't tell it now, it stands by what it said")
	check(not Evil._bluff_reason_options(w, l, t).any(func(o): return "I saw them out" in o), "but doesn't bring it before the town")
	# In private talk, among neighbours (Codex on #1706). It's the day's planter, so nothing else stops it.
	w.evil_plan["daily_planter"] = l.id
	w.evil_plan["planter_sighting"] = {}
	w.evil_plan["plants_today"] = 0
	var ear = w.living_good().filter(func(m): return m != t)[0]
	var gossips := func() -> bool:
		return range(200).any(func(_i):
			var item = Social._pick_item(w, l, ear)
			return item != null and str(item.get("kind", "")) == "sighting" and str(item.get("about", "")) == t.id)
	check(not gossips.call(), "nor pass it on to a neighbour")
	cost = 0.99
	check(gossips.call(), "which it would if it were worth telling")
	cost = 0.0
	l.told_to.clear()
