## Voting tactically (sim/tactical_vote.gd; docs/design/voting.md, section 6; approved to build by Michael, Jan 1):
##   - with enough votes without them, somebody who'd much rather hang someone not yet nominated takes their hand down; short of enough, they vote yes;
##   - Insight sets how much rather;
##   - not the nominator, nor for somebody already nominated, nor once nobody could nominate them; evil not for one of its own, nor with one of its own on the block;
##   - nobody who might drop out raises a hand early, and if a hand they counted on comes down they put theirs back up, so dropping out never saves the nominee;
##   - they say why, and name the other only if they've accused them before the town already; the nominee and the town owe them no thanks for it;
##   - the reveal credits the player with no change of theirs.
## The town is a real deal at its first meeting. Whom people suspect, and their Insight, are set by hand, so that what's tested is the rule and not how a seed's vote goes.
##   godot --headless --path . --script res://tools/test_tactical_votes.gd
extends SceneTree

const GameMeeting = preload("res://game/game_meeting.gd")
const Tactical = preload("res://sim/tactical_vote.gd")
const MindVote = preload("res://sim/mind_vote.gd")
const Mind = preload("res://sim/mind.gd")
const Attribution = preload("res://game/influence_attribution.gd")
const Tuning = preload("res://sim/tuning.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1


func _init() -> void:
	var at: Dictionary = _first()
	check(not at.is_empty(), "a vote that carries with a vote to spare")
	if not at.is_empty():
		_alone(at)
		_through(at)
		_let_down(at)
		_one_reason(at)
	_recount()
	print("tactical votes: %d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)


## The first meeting of a real deal, with a good person's nomination of another good person ready for the count, and the player still to vote. Every good voter is
## made sure of the nominee, and of nobody else, so that how the vote goes doesn't rest on the seed.
func _to_vote() -> Dictionary:
	var g = Seeds.search_deal(func(d): return {"ok": true} if d.w.living_good().size() >= 7 else {}, 10).g
	var w = g.w
	GameMeeting._start_meeting(g)
	var goods: Array = w.living_good()
	for v in goods:
		for x in w.living():
			if x != v:
				_suspects(v, x.id, 0.97 if x == goods[1] else 0.2)
	w.open_nomination(goods[0].id, goods[1].id)
	g.state = "nomination"
	w.meeting.pending["proceeded"] = true
	return {"g": g, "nominee": goods[1].id, "by": goods[0].id}


## How that vote goes with nobody voting tactically and the player voting yes, and the last good person to vote yes at it.
func _first() -> Dictionary:
	var t: Dictionary = _to_vote()
	var w = t.g.w
	t.g.command("vote yes")
	var res: Dictionary = w.meeting.results.back()
	var yes: Array = res.yes.filter(func(id): return id != "player" and id != t.by and not w.by_id[id].is_evil())
	print("  %d yes, %d needed" % [res.count, res.threshold])
	return {"res": res, "last": yes.back()} if int(res.count) > int(res.threshold) and res.dropped.is_empty() and not yes.is_empty() else {}


func _suspects(n, who: String, much: float) -> void:
	n.suspicion[who] = much


## What they weigh, on the town as it stands at the vote.
func _alone(at: Dictionary) -> void:
	var g = _to_vote().g
	var w = g.w
	var v = w.by_id[at.last]
	var nom: String = str(at.res.nominee)
	var by: String = str(at.res.by)
	var other: String = w.living().filter(func(x): return not x.id in [v.id, nom, by] + w.meeting.nominated)[0].id
	for x in w.living():
		if x != v:
			_suspects(v, x.id, 0.2)
	_suspects(v, nom, 0.6)
	_suspects(v, other, 0.72)
	v.traits["insight"] = 0.5
	check(str(Tactical.rather(w, v, nom, by).get("suspect", "")) == other, "12 points more on somebody who can still be nominated: an average person would rather hang them")
	v.traits["insight"] = 0.0
	check(Tactical.rather(w, v, nom, by).is_empty(), "a dull one wouldn't")
	v.traits["insight"] = 1.0
	_suspects(v, other, 0.66)
	check(not Tactical.rather(w, v, nom, by).is_empty(), "6 points is enough for a sharp one")
	_suspects(v, other, 0.9)
	var need: int = maxi(w.vote_threshold(), int(w.meeting.get("block_count", 0)) + 1)
	check(Tactical.weigh(w, v, nom, by, need, 0).drops and Tactical.weigh(w, v, nom, by, need - 1, 1).drops, "with enough in, or in and sure to come, they drop out")
	check(not Tactical.weigh(w, v, nom, by, need - 1, 0).drops, "one short, they vote yes")
	check(Tactical.rather(w, v, nom, v.id).is_empty(), "the nominator never drops out")
	w.meeting.nominated.append(other)
	check(Tactical.rather(w, v, nom, by).is_empty(), "nor anyone whose own choice has been nominated")
	w.meeting.nominated.erase(other)
	var was: Array = w.meeting.nominators
	w.meeting.nominators = w.living().map(func(x): return x.id) + ["player"]
	check(Tactical.rather(w, v, nom, by).is_empty(), "nor once nobody is left to nominate them")
	w.meeting.nominators = was
	# What they say.
	var said := func() -> String: return " ".join(PackedStringArray(Tactical.lines(w, {"nominee": nom, "outcome": "on_block", "dropped": {v.id: {"suspect": other}}, "filled": {}}, 3).map(func(l): return str(l.text if l is Dictionary else l))))
	w.public_log = w.public_log.filter(func(e): return str(e.by) != v.id)
	check(not w.by_id[other].name in said.call() and said.call() != "", "they say there's another, without naming them (%s)" % said.call())
	w.public_event("accusation", [other], v.id)
	# An accusation from the day before, set by hand: the town has since heard them accuse somebody else.
	w.public_log.back()["day"] = w.day - 1
	w.stances[v.id] = {"target": nom, "day": w.day, "hint": false}
	var hears = w.living_good().filter(func(x): return not x.id in [v.id, nom, other])[0]
	Mind.refresh_consensus(w, hears, other)
	var before: float = hears.consensus_pressure.get(other, 0.0)
	var named: String = said.call()
	check(w.by_id[other].name in named, "and name them once they've accused them before the town (%s)" % named)
	check(str(w.stances[v.id].target) == other and hears.consensus_pressure.get(other, 0.0) > before, "the town weighs it as an accusation")
	var logged := func() -> int: return w.public_log.filter(func(e): return str(e.kind) == "accusation" and str(e.by) == v.id and other in e.subjects).size()
	var once: int = logged.call()
	said.call()
	check(once == 2 and logged.call() == once, "once a meeting")
	# Evil, by its good self's suspicion.
	var evils: Array = w.evil_team().filter(func(m): return m.alive and not m.id in [nom, by])
	if evils.size() >= 2:
		Mind.shadow_eval(w, evils[0], func(_s): return null)
		for x in w.living():
			_suspects(evils[0].shadow, x.id, 0.1)
		_suspects(evils[0].shadow, evils[1].id, 0.95)
		check(Tactical.rather(w, evils[0], nom, by).is_empty(), "evil never saves its hand for one of its own")


## The same vote, as the game counts it.
func _through(at: Dictionary) -> void:
	var g = _to_vote().g
	var w = g.w
	var v = w.by_id[at.last]
	var nom: String = str(at.res.nominee)
	var other: String = w.living().filter(func(x): return not x.id in [v.id, nom, str(at.res.by)] + w.meeting.nominated)[0].id
	v.traits["insight"] = 1.0
	_suspects(v, nom, 0.85)   # still sure enough to vote yes
	_suspects(v, other, 0.99)
	check(not v.id in MindVote.early_hands(w), "somebody who might drop out doesn't raise a hand early")
	var liked: float = float(w.by_id[nom].npc_trust.get(v.id, 0.5))
	g.command("vote yes")
	var res: Dictionary = w.meeting.results.back()
	check(res.dropped.has(v.id) and v.id in res.no, "they take their hand down, and it counts as a no")
	check(str(res.outcome) == str(at.res.outcome) and int(res.count) == int(at.res.count) - 1, "the nominee goes up all the same, with one vote fewer (%d, then %d)" % [at.res.count, res.count])
	check(w.by_id[nom].npc_trust.get(v.id, 0.5) <= liked, "the nominee thinks no better of them for it")
	var ballot: Dictionary = g.influence.events.filter(func(e): return e.kind == "ballot").back().data
	check(v.id in ballot.dropped and not v.id in ballot.eligible and not ballot.comparisons.has(v.id), "and the reveal counts no change of theirs")


## Someone drops out counting on raised hands still to come, and those people think again when the count reaches them. That's set by hand, between two votes.
func _let_down(at: Dictionary) -> void:
	for thinks_again in [false, true]:
		var g = _to_vote().g
		var w = g.w
		var nom: String = str(at.res.nominee)
		var order: Array = w.vote_order(nom)
		var v = w.by_id[order.filter(func(id): return id in at.res.yes and id != at.res.by and not w.by_id[id].is_evil())[0]]
		var other: String = w.living().filter(func(x): return not x.id in [v.id, nom, str(at.res.by)] + w.meeting.nominated)[0].id
		v.traits["insight"] = 1.0
		_suspects(v, nom, 0.85)
		_suspects(v, other, 0.99)
		var hands: Array = MindVote.early_hands(w).filter(func(id): return order.find(id) > order.find(v.id))
		var res: Dictionary = w.vote_pending(true, func(n, _nominee, _by, _parts):
			if n == v and thinks_again:
				for id in hands:
					if not w.by_id[id].is_evil() and id != at.res.by:
						w.by_id[id].suspicion[nom] = 0.0)
		if not thinks_again:
			check(res.dropped.has(v.id) and int(res.dropped[v.id].ahead) > 0 and str(res.outcome) == "on_block", "counting on %d raised hands, they drop out" % hands.size())
			continue
		check(hands.any(func(id): return id in res.no), "(setup) some of those people vote no after all")
		check(not res.dropped.has(v.id) and v.id in res.yes and not v.id in res.no, "then whoever dropped out puts their hand back up")
	# Only as many as it takes, the last to drop first.
	var yes: Array = ["a", "b"]
	var no: Array = ["c", "d"]
	var dropped: Dictionary = {"c": {"enough": 4}, "d": {"enough": 4}}
	check(Tactical.put_back(yes, no, dropped, 1) == ["d"] and yes == ["a", "b", "d"] and no == ["c"] and dropped.keys() == ["c"], "only as many as it takes")


## Having dropped out and said why, someone who accepted the Demonologist's case against the nominee doesn't give another reason (Codex on #1810). The
## accepted case is set by hand.
func _one_reason(at: Dictionary) -> void:
	var g = _to_vote().g
	var w = g.w
	var v = w.by_id[at.last]
	var nom: String = str(at.res.nominee)
	var other: String = w.living().filter(func(x): return not x.id in [v.id, nom, str(at.res.by)] + w.meeting.nominated)[0].id
	v.dialogue_memory["accepted_cases"] = {nom: {"day": w.day, "key": "case"}}
	var res: Dictionary = {"nominee": nom, "by": at.res.by, "outcome": "on_block", "count": 5, "threshold": 5, "yes": [], "no": [v.id, nom], "dropped": {v.id: {"suspect": other}}, "filled": {},
		"voter_parts": {v.id: {"parts": {}, "margin": 1.0, "yes": true}}}
	var said: Array = MindVote.vote_resistance_lines(w, res).filter(func(l): return str(l.get("speaker", "")) == v.id)
	check(said.size() == 1, "someone who dropped out gives one reason, not two (%s)" % [said.map(func(l): return str(l.text))])


## The reveal's recount: without the player's influence the count falls short, and whoever dropped out would have made it up.
func _recount() -> void:
	var b := {"nominee": "x", "count": 5, "threshold": 5, "comparisons": {"a": {"known": true, "changed": true, "without": false}}, "dropped": []}
	check(Attribution.recount([b]) == "", "one vote fewer, and the nomination fails")
	b.dropped = ["d"]
	check(Attribution.recount([b]) == "x", "but somebody who dropped out would have kept their hand up")
