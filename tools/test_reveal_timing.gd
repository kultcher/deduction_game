## When people come out with their gifts before the town (Michael, Dec 29; docs/design/reveal_timing.md, sim/reveal_timing.gd):
##   - each gift's usual day, sooner in a seven-person town, and sooner for the dull and easily rattled;
##   - what a gift waits for, and how pressure and a nomination wear that away;
##   - the readings that bring a gift out sooner;
##   - evil keeps to the timing of the gift it bluffs.
## The town is a real deal. The gift, the temper and the readings of one good person in it are placed, since only what they make of them matters here.
## Nothing is drawn: every check reads the weighing itself.
extends SceneTree

const Reveal = preload("res://sim/reveal_timing.gd")
const RevealT = preload("res://sim/tuning.gd").Reveal
const T = preload("res://sim/tuning.gd")

var _checks := 0
var _fails := 0

func check(ok: bool, label: String) -> void:
	_checks += 1
	if ok:
		print("PASS ", label)
	else:
		_fails += 1
		print("FAIL ", label)

func _init() -> void:
	_usual_days()
	_waits()
	_keys()
	_costs()
	_evil()
	_need()
	_need_player()
	_secrecy()
	_quiet()
	print("reveal timing: %d checks, %d failures" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)

func _town(npcs: int = 10):
	var g = preload("res://game/game.gd").new()
	g.detailed_logging = false
	g.new_case(preload("res://tools/fixture_seeds.gd").SEEDS_FROM, npcs)
	return g.w

func _holder(w, role: String, temper: float = 0.5):
	var n = w.living_good()[0]
	n.role = role
	n.info_log = []
	n.pressure = 0.0
	n.gift_used = false
	n.coroner_resolved = false
	for t in ["insight", "composure", "privacy"]:
		n.traits[t] = temper if t != "privacy" else 0.5
	return n

func _lean(w, n, role: String) -> float:
	var parts: Dictionary = {}
	Reveal.score(w, n, role, parts)
	return parts.values().reduce(func(a, b): return a + b, 0.0)

func _p(x: float) -> float:
	return 1.0 / (1.0 + exp(-4.0 * x))

## The chance of having claimed by `day`, with no pressure and nothing learned, asked twice at each meeting: in turn, and once more when something said
## stirs them.
func _by(w, n, role: String, day: int) -> float:
	var none := 1.0
	for d in range(1, day + 1):
		w.day = d
		none *= pow(1.0 - _p(_lean(w, n, role)), 2.0)
	return 1.0 - none

func _read(role: String, data: Dictionary, day: int = 1) -> Dictionary:
	return {"role": role, "day": day, "text": "test", "data": data}

func _usual_days() -> void:
	var w = _town()
	for c in [["surveyor", 1, 0.6, 0.85], ["archivist", 1, 0.45, 0.75], ["clerk", 1, 0.15, 0.45], ["clerk", 2, 0.65, 0.95], ["rumormonger", 2, 0.0, 0.2], ["rumormonger", 3, 0.35, 0.65], ["confessor", 2, 0.0, 0.2], ["confessor", 3, 0.35, 0.65], ["registrar", 3, 0.35, 0.65],
			["seer", 3, 0.05, 0.3], ["seer", 4, 0.6, 0.9], ["warden", 3, 0.0, 0.2], ["veteran", 4, 0.0, 0.1]]:
		var n = _holder(w, c[0])
		var by: float = _by(w, n, c[0], c[1])
		check(by >= c[2] and by <= c[3], "%s: %d%% have claimed by day %d" % [c[0], roundi(100 * by), c[1]])
	var mid: float = _by(w, _holder(w, "seer"), "seer", 3)
	check(_by(w, _holder(w, "seer", 0.2), "seer", 3) > mid and _by(w, _holder(w, "seer", 0.8), "seer", 3) < mid, "the dull and easily rattled speak sooner, the sharp and calm later")
	var small = _town(7)
	check(_by(small, _holder(small, "confessor"), "confessor", 2) > _by(w, _holder(w, "confessor"), "confessor", 2) + 0.2, "in a seven-person town it comes a day sooner")
	check(is_equal_approx(Reveal.usual_day(small, _holder(small, "surveyor"), "surveyor"), RevealT.USUAL_DAY.surveyor), "though a day 1 gift stays on day 1")
	var clerk = _holder(w, "clerk")
	clerk.info_log = [_read("clerk", {"role": "warden", "pair": [w.npcs[1].id, w.npcs[2].id]})]
	check(is_equal_approx(Reveal.usual_day(w, clerk, "clerk"), RevealT.USUAL_DAY.clerk + 1.0), "a Clerk shown a gift the Demon badly wants waits a day longer")

func _waits() -> void:
	var w = _town()
	w.day = 3
	w.meeting = {"nominated": []}
	for role in RevealT.WAITS:
		var n = _holder(w, role)
		check(Reveal.waiting(w, n, role) and _p(_lean(w, n, role)) < 0.03, "%s: with nothing to tell yet, hardly ever" % role)
	var n = _holder(w, "gravedigger")
	var calm: float = _lean(w, n, "gravedigger")
	n.pressure = 1.0
	check(_lean(w, n, "gravedigger") > calm + 0.8, "pressure wears the waiting away")
	n.pressure = 0.0
	w.meeting = {"nominated": [n.id]}
	check(_lean(w, n, "gravedigger") > calm + 0.8, "and a nomination ends it")
	w.meeting = {"nominated": []}
	n.info_log = [_read("gravedigger", {"executed": "x", "role": "demon"}, 2)]
	check(not Reveal.waiting(w, n, "gravedigger"), "a hanging read: it waits no longer")
	var cor = _holder(w, "coroner")
	cor.info_log = [_read("coroner", {"assigned": true})]
	check(Reveal.waiting(w, cor, "coroner"), "a Coroner's choice isn't its reading")
	cor.coroner_resolved = true
	check(not Reveal.waiting(w, cor, "coroner") and _p(_lean(w, cor, "coroner")) > 0.9, "once its person has died, at once")
	var psy = _holder(w, "psychologist")
	psy.info_log = [_read("psychologist", {"mode": "none_false"})]
	check(Reveal.waiting(w, psy, "psychologist"), "a Psychologist who has caught nobody out still waits")

func _keys() -> void:
	var w = _town()
	w.day = 2
	var a: String = w.npcs[1].id
	var b: String = w.npcs[2].id
	var c: String = w.npcs[3].id
	for m in w.npcs:
		m.claim_public = false
		m.claimed_role = ""
	var n = _holder(w, "seer")
	n.info_log = [_read("seer", {"pair": [a, b], "yes": false})]
	check(Reveal.key_reading(w, n, "seer") == 0.0, "a Seer's no is nothing out of the ordinary")
	n.info_log.append(_read("seer", {"pair": [a, b], "yes": true}))
	var one: float = _lean(w, n, "seer")
	n.info_log.append(_read("seer", {"pair": [a, c], "yes": true}))
	check(Reveal.key_reading(w, n, "seer") > 1.0 and _lean(w, n, "seer") > one, "a yes brings it out sooner, and two that point at one person more so")
	n.info_log = [_read("seer", {"pair": [a, b], "yes": true})]
	n.info_log[0]["disowned"] = true
	check(Reveal.key_reading(w, n, "seer") == 0.0, "not one it no longer believes")
	n = _holder(w, "clerk")
	n.info_log = [_read("clerk", {"role": "seer", "pair": [a, b]})]
	check(Reveal.key_reading(w, n, "clerk") == 0.0, "a Clerk whose pair has said nothing")
	w.by_id[a].claim_public = true
	w.by_id[a].claimed_role = "augur"
	check(Reveal.key_reading(w, n, "clerk") == 0.0, "nor when one has claimed something else")
	w.by_id[a].claimed_role = "seer"
	check(_p(_lean(w, n, "clerk")) > 0.99, "always, once one claims the gift it was shown")
	w.by_id[a].claimed_role = "augur"
	w.by_id[b].claim_public = true
	w.by_id[b].claimed_role = "warden"
	check(_p(_lean(w, n, "clerk")) > 0.99, "or both have claimed something else")

func _costs() -> void:
	var w = _town()
	w.meeting = {"nominated": []}
	w.day = 1
	var n = _holder(w, "seer")
	check(is_equal_approx(Reveal.cost(w, n, "seer"), RevealT.COST_MAX), "days before its time, coming out costs the most")
	w.day = 5
	check(Reveal.cost(w, n, "seer") == 0.0, "past it, nothing")
	w.day = 1
	w.meeting = {"nominated": [n.id]}
	check(Reveal.cost(w, n, "seer") == 0.0, "nor to someone nominated")
	check(Reveal.silence_share("clerk") == 1.0 and Reveal.silence_share("seer") < 1.0 and Reveal.silence_share("warden") < Reveal.silence_share("seer") and Reveal.silence_share("coroner") == Reveal.silence_share("warden"),
		"a quiet meeting hurries first-night gifts most, and hardly moves those that wait or hide")

func _evil() -> void:
	var w = _town()
	w.day = 2
	var e = w.evil_team()[0]
	w.evil_plan["bluffs"] = {e.id: "gravedigger"}
	e.info_log = []
	e.pressure = 0.0
	check(Reveal.role_of(w, e) == "gravedigger" and Reveal.waiting(w, e, "gravedigger"), "evil bluffing the Gravedigger waits as one would")
	e.info_log = [_read("gravedigger", {"executed": "x", "role": "clerk"})]
	e.info_log[0]["fake"] = true
	check(not Reveal.waiting(w, e, "gravedigger"), "until its made-up reading")

## "The longer someone goes without revealing in public, the more they look for one person to tell in private" (Michael, Dec 29).
func _need() -> void:
	var w = _town()
	var n = _holder(w, "seer")
	n.confided = false
	n.claim_public = false
	var need: Array = [1, 2, 3, 6].map(func(d):
		w.day = d
		return Reveal.need_to_tell(w, n))
	check(need[0] > 0.0 and need[1] > need[0] and need[2] > need[1] and need[3] == need[2], "the need to tell one person grows each day, up to a point (%s)" % str(need))
	check(need.map(func(x): return snappedf(x, 0.01)) == [0.15, 0.2, 0.3, 0.3], "0.15 on the first day, then 0.2 and 0.3 (Michael, Dec 31)")
	n.confided = true
	check(Reveal.need_to_tell(w, n) == 0.0, "until it has told one")
	n.confided = false
	n.max_tier = 2
	check(Reveal.need_to_tell(w, n) > 0.0, "a hint to the Demonologist doesn't meet it (Michael, Dec 31)")
	n.max_tier = 3
	check(Reveal.need_to_tell(w, n) == 0.0, "telling the Demonologist its gift does")

## The need counts with the Demonologist too, asked outright about the gift (Michael, Dec 31). How private and trusting it is are placed, so that
## it's just short of naming its gift by itself.
func _need_player() -> void:
	var MD = load("res://sim/mind.gd").MindDialogue
	for evil in [false, true]:
		var w = _town()
		w.day = 3
		var n = w.evil_team()[0] if evil else _holder(w, "seer")
		if evil:
			w.evil_plan["bluffs"][n.id] = "seer"
		var who: String = "evil, with its bluff" if evil else "a Seer"
		n.confided = false
		n.claim_public = false
		n.max_tier = 0
		n.pressure = 0.0
		var set_open := func(to: float) -> void:   # its openness today, by its trust in the Demonologist
			n.trust = 0.0
			n.trust = (to - MD._sum(MD._openness_parts(w, n))) / T.Dialogue.OPENNESS_TRUST_WEIGHT
		set_open.call(T.Dialogue.TIER_PARTIAL - 0.1)
		check(MD._target_tier(w, n) == 2 and MD.disclosure_gate(w, n).target == 2 and MD.disclosure_gate(w, n, 1).target == 2, "%s: other questions find it no readier" % who)
		var gate: Dictionary = MD.disclosure_gate(w, n, 0, 0, true)
		check(gate.target == 3 and not gate.readings_open, "%s: asked its gift, the need brings it to name it" % who)
		set_open.call(T.Dialogue.TIER_FULL - 0.1)
		check(MD.disclosure_gate(w, n, 0, 0, true).target == 3, "%s: never as far as its readings" % who)
		set_open.call(T.Dialogue.TIER_PARTIAL - 0.1)
		n.confided = true
		check(MD.disclosure_gate(w, n, 0, 0, true).target == 2, "%s: not once it has told a neighbour" % who)
		n.confided = false
		var said: Dictionary = load("res://sim/mind.gd").answer_gift(w, n)
		check(n.max_tier == 3 and said.facts.any(func(f): return str(f.get("kind", "")) == "claim" and str(f.get("role", "")) == "seer"), "%s: and it tells the Demonologist" % who)
		check(Reveal.need_to_tell(w, n) == 0.0, "%s: which ends the need" % who)
		set_open.call(T.Dialogue.TIER_PARTIAL - 0.1)
		gate = MD.disclosure_gate(w, n, 0, 0, true)
		check(gate.target == 2 and gate.tier == 3 and not gate.withholding, "%s: the need passing isn't trust lost" % who)
		set_open.call(T.Dialogue.TIER_VAGUE - 0.05)
		check(MD.disclosure_gate(w, n, 0, 0, true).withholding, "%s: trust really lost still is" % who)

## A quiet first day brings more people out (Michael, Dec 30). That it has gone quiet, and who has claimed, are placed.
func _quiet() -> void:
	var w = _town()
	w.day = 1
	for m in w.npcs:
		m.claim_public = false
	var talking := {"second_pass": false, "done": false}
	var quiet := {"second_pass": true, "done": false}
	var on := func(role: String, st: Dictionary) -> float:
		w.meeting = {"nominated": [], "testimony": st}
		return _p(_lean(w, _holder(w, role), role))
	check(on.call("lamplighter", talking) < 0.01 and on.call("lamplighter", quiet) > 0.08, "a day 3 gift hardly ever comes out on day 1, unless the meeting goes quiet (%.3f, %.3f)" % [on.call("lamplighter", talking), on.call("lamplighter", quiet)])
	check(is_equal_approx(on.call("warden", quiet), on.call("warden", talking)) and is_equal_approx(on.call("gravedigger", quiet), on.call("gravedigger", talking)), "not a gift that hides, nor one with nothing to tell yet")
	for role in ["confessor", "augur", "monitor"]:
		check(is_equal_approx(on.call(role, quiet), on.call(role, talking)), "nor a %s's, whose first reading is a night away (Michael's rule 6; Jan 1)" % role)
	# A Dowser reads by day, and only a "yes" brings it out: "nudge only on a positive reading" (Michael, Jan 1).
	var crowd := func(yes: bool) -> Dictionary: return _read("dowser", {"group": [w.npcs[6].id, w.npcs[7].id], "block": "market", "yes": yes})
	var dowser := func(m, log: Array, st: Dictionary) -> float:
		m.info_log = log
		w.meeting = {"nominated": [], "testimony": st}
		return _lean(w, m, "dowser")
	var dw = _holder(w, "dowser")
	check(dowser.call(dw, [crowd.call(true)], quiet) > dowser.call(dw, [crowd.call(true)], talking), "a Dowser with a \"yes\" is brought out by a quiet first day")
	check(is_equal_approx(dowser.call(dw, [crowd.call(false)], quiet), dowser.call(dw, [crowd.call(false)], talking)) and is_equal_approx(dowser.call(dw, [], quiet), dowser.call(dw, [], talking)), "not one with a \"no\", or no reading yet")
	var e = w.evil_team()[0]
	w.evil_plan["bluffs"] = {e.id: "dowser"}
	check(dowser.call(e, [crowd.call(true)], quiet) > dowser.call(e, [crowd.call(true)], talking) and is_equal_approx(dowser.call(e, [crowd.call(false)], quiet), dowser.call(e, [crowd.call(false)], talking)), "evil bluffing one the same, by its made-up reading")
	w.evil_plan["bluffs"] = {e.id: "lamplighter"}
	e.info_log = []
	w.meeting = {"nominated": [], "testimony": quiet}
	var evil_quiet: float = _lean(w, e, "lamplighter")
	w.meeting = {"nominated": [], "testimony": talking}
	check(evil_quiet > _lean(w, e, "lamplighter"), "evil feels it too")
	w.evil_plan["bluffs"] = {e.id: "confessor"}
	var evil_waits: float = _lean(w, e, "confessor")
	w.meeting = {"nominated": [], "testimony": quiet}
	check(is_equal_approx(_lean(w, e, "confessor"), evil_waits), "but not bluffing a gift that can't have read yet")
	w.npcs[3].claim_public = true
	check(on.call("lamplighter", quiet) > 0.08, "with one gift claimed, still")
	w.npcs[4].claim_public = true
	check(on.call("lamplighter", quiet) > 0.08, "with two, still (Michael, Dec 31)")
	w.npcs[5].claim_public = true
	check(on.call("lamplighter", quiet) < 0.01, "with three, no longer")
	w.npcs[5].claim_public = false
	w.npcs[3].claim_public = false
	w.npcs[4].claim_public = false
	w.day = 2
	var later: float = on.call("lamplighter", quiet)
	check(is_equal_approx(later, on.call("lamplighter", talking)), "nor on any later day")

## "A high-priority role should lean toward asking the player for secrecy" (Michael, Dec 31). Trust and calm are placed, and the decision draw is set.
func _secrecy() -> void:
	var Mind = load("res://sim/mind.gd")
	var w = _town()
	w.day = 2
	var share := func(role: String) -> float:
		return Reveal.secrecy(w, _holder(w, role), role)
	check(share.call("seer") == 1.0 and share.call("nightwatch") == 1.0 and share.call("confessor") == 1.0, "the gifts the Demon wants most ask for secrecy most")
	check(share.call("gravedigger") < 1.0 and share.call("gravedigger") > share.call("lamplighter") and share.call("lamplighter") > 0.0, "the middling ones less")
	check(share.call("archivist") == 0.0 and share.call("rumormonger") == 0.0, "a spent gift, or one it hardly wants, never by itself")
	for evil in [false, true]:
		w = _town()
		w.day = 2
		var n = w.evil_team()[0] if evil else _holder(w, "seer")
		if evil:
			w.evil_plan["bluffs"][n.id] = "seer"
		var who: String = "evil bluffing the Seer" if evil else "a Seer"
		n.claim_public = false
		n.max_tier = 0
		n.pressure = 0.0
		n.trust = 1.0
		n.traits["privacy"] = 0.0
		n.request_day = -1
		w.decision_draw_override = func(_day, _phase, _who, topic, _target, _event, draw, _size): return 0.0 if topic == "secrecy_request" else draw
		var first: Dictionary = Mind.answer_gift(w, n)
		check(str(first.get("request", {}).get("kind", "")) == "confidence" and first.facts.is_empty() and n.max_tier < 3, "%s ready to tell asks for a promise first" % who)
		var again: Dictionary = Mind.answer_gift(w, n)
		check(not again.has("request") and again.facts.all(func(f): return str(f.kind) == "refusal") and n.max_tier < 3, "%s, asked again without one, keeps it back" % who)
		var kept: Dictionary = Mind.keep_request(w, n, int(first.request.tier))
		check(kept.facts.any(func(f): return str(f.kind) == "claim" and str(f.role) == "seer"), "%s tells once promised" % who)
		n.max_tier = 0
		n.dialogue_memory.erase("secrecy_day")
		n.request_day = -1
		n.pressure = 1.0
		check(not Mind.answer_gift(w, n).has("request"), "%s under full pressure doesn't haggle" % who)
