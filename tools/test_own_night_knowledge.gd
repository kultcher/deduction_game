## A listener's own nights at home, in its movement model (Nov 17, Lantern; the relay gap
## Beadle found). The workshop bridge passes the nights a good listener knows it spent at
## home as knowledge (view.own_home), and the movement model reads one soft alibi a night
## from them, so it weighs a sighting of the listener out against whoever told it. Before this the listener's home knowledge
## only reached the role check, and the sighting contests set their balance from the
## listener's own view, so a made-up sighting of the listener hardly moved it.
##   - each home night has its card; with the Sleepwalker on the script it carries that
##     secret's self-doubt, otherwise the tiny own-reading error;
##   - an evil planter's fake sighting of the listener away from home, told to it, raises the planter;
##   - so does an evil Medium's invented relay of the listener;
##   - a real Sleepwalker, honestly seen out, stays far from sure the sighter lied.
## Cases are searched for (tools/fixture_seeds.gd), on connections.
extends SceneTree
const Seeds = preload("res://tools/fixture_seeds.gd")
const Mind = preload("res://sim/mind.gd")
const Connections = preload("res://workshop/connections.gd")
const Jury = preload("res://workshop/jury.gd")
const Tuning = preload("res://sim/tuning.gd")
const LiveActivity = preload("res://workshop/live_activity.gd")

var fails: int = 0
var checks: int = 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
	print(("PASS: " if ok else "FAIL: ") + label)


## The listener's prepared view and the teller's chance of evil with every held card, and
## with the cards `drop` accepts left out. {} if the listener has no plan.
## `plain_self`: read the listener's own home nights with only the tiny own-reading error, as
## a town with no Sleepwalker on its script would (the Sleepwalker check's comparison).
func _effect(g, listener_id: String, teller_id: String, drop: Callable, plain_self: bool = false) -> Dictionary:
	var n = g.w.by_id[listener_id]
	var key: String = n.id + ":good"
	g._workshop_evaluations.erase(key)
	g.w.defer_beliefs = false
	Mind.refresh_beliefs(g.w, n, " (test)")
	var plan: Dictionary = g._workshop_plans.get(key, {})
	var cx: Dictionary = g._workshop_evaluations.get(key, {}).get("proposal", {}).get("connections", {})
	if plan.is_empty() or cx.is_empty():
		return {}
	var base: Dictionary = plan.prepared.listener
	var weigher: Dictionary = Jury._eval_listener(base, base.knowledge.get("own_reports", []))
	weigher["trust"] = base.get("trust", 0.5)
	for k in ["insight", "player_credibility"]:
		if base.has(k):
			weigher[k] = base[k]
	var held: Array = []
	for it in cx.get("items", []):
		for id in it.cards:
			if id not in held:
				held.append(id)
	var view: Dictionary = plan.prepared.view
	if plain_self:
		view = view.duplicate(true)
		for c in view.cards:
			if bool(c.get("known_self", false)):
				c["self_doubt"] = Tuning.Workshop.OWN_ERR
		if view.get("own_home") is Dictionary:
			for k in view.own_home.get("nights", {}):
				view.own_home.nights[k] = Tuning.Workshop.OWN_ERR
	var dropped: Array = view.cards.filter(drop).map(func(c): return c.id)
	var state: Dictionary = {} if plain_self else base.get("connections", {})
	var a: Dictionary = Connections.refresh(view, plan.prepared.case, weigher, held, state)
	var b: Dictionary = Connections.refresh(view, plan.prepared.case, weigher, held.filter(func(id): return id not in dropped), state)
	return {"with": float(a.posterior.get(teller_id, -1.0)), "without": float(b.posterior.get(teller_id, -1.0)),
		"dropped": dropped.size(), "view": view, "held": held}


func _logit(p: float) -> float:
	var q: float = clampf(p, 1e-9, 1.0 - 1e-9)
	return log(q / (1.0 - q))


func _own_cards(view: Dictionary, who: String) -> Array:
	return LiveActivity.own_home_cards(view).filter(func(c): return str(c.get("source", "")) == who)


func _missing(label: String) -> void:
	check(false, "%s (no seed in %d..%d has the case)" % [label, Seeds.SEEDS_FROM, Seeds.SEEDS_FROM + Seeds.SEEDS_COUNT - 1])


func _init() -> void:
	# 1. An evil planter's fake sighting of a good person who was home, out in the street away
	# from their block (one on their own block, "seen leaving home", barely clashes with being
	# home). Built at a real deal's meeting by Seeds.told_frame: searched for as it happened, the
	# case had all but gone under two frames (Lantern, Dec 12, on #955). No Changeling: the fear
	# of one wearing the subject's face takes most of the lift (see told_frame).
	var f: Dictionary = Seeds.told_frame(2, Seeds.SEEDS_FROM, true)
	var e: Dictionary = {}
	# A subject already all but sure the planter is evil (0.9 without the card) has no room left
	# for the lift checked below: skipped, as test_connections_pairings skips that ceiling
	# (seed 100443 on #955: Kiran at 0.94 on Odette without it).
	while not f.is_empty():
		e = _effect(f.g, f.subject, f.sighter, func(c): return str(c.get("kind", "")) == "sighting" and str(c.get("source", "")) == f.sighter and f.subject in c.get("subjects", [c.get("subject", "")]))
		if not e.is_empty() and float(e.without) < 0.9:
			break
		print("NOTE: seed %d skipped: %s already holds %s at %.2f without the fake sighting (the ceiling)" % [int(f.seed), f.subject, f.sighter, float(e.get("without", -1.0))])
		f = Seeds.told_frame(2, int(f.seed) + 1, true)
	if f.is_empty():
		_missing("a planter's fake sighting")
	else:
		var g = f.g
		var label: String = "seed %d: %s, sighted by %s" % [f.seed, f.subject, f.sighter]
		print("%s: %.3f with the sighting, %.3f without" % [label, e.with, e.without])
		var n = g.w.by_id[f.subject]
		var home_nights: Array = []
		for key in n.history:
			if str(key).ends_with(":3") and (str(n.secret_mod) == "sleepwalker" or str(n.history[key]).begins_with("home")):
				home_nights.append(int(str(key).trim_suffix(":3")))
		var own: Array = _own_cards(e.view, f.subject)
		var nights: Array = own.map(func(c): return int(c.get("night", c.get("observed_at", {}).get("day", -1))))
		nights.sort()
		home_nights.sort()
		check(nights == home_nights and not nights.is_empty(), "%s: one known-home card for each night at home (%s, home %s)" % [label, nights, home_nights])
		var expect: float = Tuning.Workshop.SLEEPWALK_SELF_DOUBT if "sleepwalker" in g.w.case_script.secrets else Tuning.Workshop.OWN_ERR
		check(own.all(func(c): return absf(float(c.get("self_doubt", -1.0)) - expect) < 1e-9), "%s: the cards carry the self-doubt the script calls for (%s)" % [label, expect])
		check(not e.view.cards.any(func(c): return c.get("known_self", false)), "%s: they're knowledge for the movement model, not cards in the shared view" % label)
		# In log-odds, as the relay check below: a planter the rest already holds near certain
		# has no 15 points left to gain (seed 100074 on #454: 0.894 without it, 0.993 with).
		var lift1: float = _logit(e.with) - _logit(e.without)
		# The strict check is back with the Burdens landing (#516): a wrong sighting no longer
		# seeds the listener's core (Michael, Nov 21, Connections.seed_wrong_sightings), so being
		# lied about raises the liar at least as much as 15 points from even.
		print("NOTE: %s: the fake sighting moves the planter %+.2f log-odds (%+.3f)" % [label, lift1, e.with - e.without])
		check(lift1 >= _logit(0.65) - _logit(0.5), "%s: the fake sighting raises the planter at least as much as 15 points from even (%+.2f log-odds, %+.3f)" % [label, lift1, e.with - e.without])
	# 2. An evil Medium's invented relay of the listener, out on a night they were home, built at a real deal's meeting
	# (Seeds.told_relay): searched for as it happened, it went missing when the Demon's choices changed (the Clerk's pair, Dec 29).
	# A relayer the rest already holds above 0.95 leaves no room to measure a lift: the search
	# moves on to the next deal (Lantern, Nov 28; #588 moved the seed onto such a deal, 100027).
	var r: Dictionary = Seeds.told_relay()
	var e2: Dictionary = {}
	for _try in 4:
		if r.is_empty():
			break
		e2 = _effect(r.g, r.listener, r.teller, func(c): return str(c.get("relay_source", "")) == r.teller)
		if e2.get("without", 1.0) < 0.95:
			break
		print("seed %d: the relayer is already at %.3f without the relay; no room to lift, next deal" % [r.seed, e2.without])
		r = Seeds.told_relay(int(r.seed) + 1)
	if r.is_empty():
		_missing("an evil relay of the listener")
	else:
		var label2: String = "seed %d: %s, relayed out by %s" % [r.seed, r.listener, r.teller]
		print("%s: %.3f with the relay, %.3f without" % [label2, e2.with, e2.without])
		check(e2.dropped > 0, "%s: the relay is held" % label2)
		# In log-odds, so a relayer the rest already makes nearly certain still has room: at
		# least what 15 points from even odds is (0.50 -> 0.65). Which seed the finder picks
		# moves with the game, and the search skips a relayer the rest already holds above 0.95
		# (it was 100031, at 0.71 without the relay, before #588; the earlier 100055 shows the
		# same +25 points either way).
		var lift: float = _logit(e2.with) - _logit(e2.without)
		check(lift >= _logit(0.65) - _logit(0.5), "%s: the invented relay raises the relayer at least as much as 15 points from even (%+.2f log-odds, %+.3f)" % [label2, lift, e2.with - e2.without])
	# 3. (The Sleepwalker case retired with the burdens prototype.)
	print("Own night knowledge: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)
