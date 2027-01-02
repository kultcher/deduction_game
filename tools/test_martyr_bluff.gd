## Evil's Martyr bluff chooses its moment (Michael, Dec 31; docs/roles/martyr.md; sim/martyr_declare.gd):
##   - always for one of its frames, else only a close vote: just enough hands, or one more;
##   - with a claimed Gravedigger alive, only on a roll of its Confidence, 1 in 5 at the average;
##   - a careless one doesn't stop to think: 3 in 10, whatever the vote and whoever has claimed;
##   - it counts hands as its turn comes, and stops holding its vote once its chance has gone;
##   - one that has heard it was seen out at night doesn't offer, unless it's careless; a sighting nobody has told it of doesn't count;
##   - evil takes the Martyr as a bluff only from its own pool, by any route.
##   godot --headless --path . --script res://tools/test_martyr_bluff.gd
extends SceneTree

const C = preload("res://sim/content.gd")
const Tuning = preload("res://sim/tuning.gd")
const Evil = preload("res://sim/evil.gd")
const EvilFrames = preload("res://sim/evil_frames.gd")
const Mind = preload("res://sim/mind.gd")
const MartyrDeclare = preload("res://sim/martyr_declare.gd")
const MindMeeting = preload("res://sim/mind_meeting.gd")
const TakeBack = preload("res://sim/take_back.gd")
const Seeds = preload("res://tools/fixture_seeds.gd")

var checks := 0
var fails := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		fails += 1
		push_error(label)

## A ten-person deal with the Martyr in evil's pool and someone good, `gd`, the Gravedigger. The Martyr is
## then given to evil `e` as its bluff, as the game might have (the wait is for one it was dealt to); `f` is one of evil's frames and `o` a good person who isn't, neither of them `gd`.
func _deal() -> Dictionary:
	var s: Dictionary = Seeds.search_deal(func(game):
		var w = game.w
		var es: Array = w.evil_team().filter(func(x): return "martyr" in w.bluffs and not x.turned)
		var gs: Array = w.living_good().filter(func(x): return x.role == "gravedigger")
		if es.is_empty() or gs.is_empty():
			return {}
		var goods: Array = w.living_good().filter(func(x): return x != gs[0] and not EvilFrames.is_frame(w, x.id))
		return {} if goods.size() < 2 else {"e": es[0], "gd": gs[0], "f": goods[0], "o": goods[1]}, 10, Seeds.SEEDS_FROM + 15, 100)
	if s.is_empty():
		return s
	var w = s.g.w
	for x in w.evil_team():
		if w.evil_plan["bluffs"][x.id] == "martyr":
			w.evil_plan["bluffs"][x.id] = w.evil_plan["bluffs"][s.e.id]
	w.evil_plan["bluffs"][s.e.id] = "martyr"
	w.evil_plan["scapegoat"] = s.f.id
	w.day = 2
	w.phase = C.EVENING
	w.meeting = {"block": "", "block_count": 0, "results": [], "nominated": [], "nominators": [], "pending": {}}
	return s

## Fixes the rolls by topic: `rolls` maps a topic to its draw; any other keeps its own.
func _rolls(w, rolls: Dictionary) -> void:
	w.decision_draw_override = func(_d, _p, _who, topic, _target, _event, draw, _n): return rolls.get(topic, draw)
	w.evil_plan["martyr_intent"] = {}
	w.evil_plan["martyr_bluffed"] = false

const THINKS = {"martyr_bluff_thinks": 0.0}

## Who declares when `c` is to hang by `count` votes, `e` having voted no; the hanging itself isn't played.
func _declares(s: Dictionary, c, count: int) -> String:
	var w = s.g.w
	var e = s.e
	w.evil_plan["martyr_bluffed"] = false
	var yes: Array = w.living().filter(func(x): return x != c and x != e).map(func(x): return x.id).slice(0, count)
	var was: Dictionary = {"used": e.gift_used, "claimed": e.claimed_role, "public": e.claim_public}
	var rec: Dictionary = MartyrDeclare.decide(w, c, {"nominee": c.id, "by": "", "yes": yes, "no": [e.id], "player_yes": false})
	e.gift_used = was.used
	e.claimed_role = was.claimed
	e.claim_public = was.public
	return str(rec.get("by", ""))

func _init() -> void:
	var s: Dictionary = _deal()
	check(not s.is_empty(), "a deal with a Martyr bluffer and a real Gravedigger")
	if not s.is_empty():
		_moment(s)
		_careless(s)
		_gravedigger(s)
		_hands(s)
		_routes(s)
		_spotted(s)
	print("Martyr bluff: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)

func _moment(s: Dictionary) -> void:
	var w = s.g.w
	var need: int = w.vote_threshold()
	var got: Array = []
	for count in range(need, need + 3):
		_rolls(w, THINKS)
		MartyrDeclare.holds_vote(w, s.e, s.f.id)
		var frame_by: String = _declares(s, s.f, count)
		_rolls(w, THINKS)
		MartyrDeclare.holds_vote(w, s.e, s.o.id)
		got.append([frame_by == s.e.id, _declares(s, s.o, count) == s.e.id])
	check(got == [[true, true], [true, true], [true, false]], "a frame's hanging always; anyone else's only by exactly enough votes or one more (%s)" % [got])
	# Its bluff changed since the vote.
	_rolls(w, THINKS)
	MartyrDeclare.holds_vote(w, s.e, s.f.id)
	w.evil_plan["bluffs"][s.e.id] = "clerk"
	check(_declares(s, s.f, need) == "", "not once its bluff is another gift")
	w.evil_plan["bluffs"][s.e.id] = "martyr"
	# Once a game for the team.
	_rolls(w, THINKS)
	w.evil_plan["martyr_bluffed"] = true
	check(MartyrDeclare.holds_vote(w, s.e, s.f.id) == "", "never twice in a game")

## Somebody good really saw the bluffer out on the first night, and tells it by different routes.
func _spotted(s: Dictionary) -> void:
	var w = s.g.w
	var e = s.e
	var need: int = w.vote_threshold()
	var block: String = C.BLOCKS.keys().filter(func(b): return b != e.home_block)[0]
	e.history[w.time_key(1, C.NIGHT)] = "night:" + block
	s.o.beliefs.append({"kind": "saw", "who": e.id, "loc": "", "block": block, "day": 1, "phase": C.NIGHT, "how": "window", "detail": "street"})
	var offers: Callable = func(thinks: float) -> bool:
		_rolls(w, {"martyr_bluff_thinks": thinks, "martyr_bluff_intent": 0.0})
		return MartyrDeclare.holds_vote(w, e, s.f.id) == "bluff" and _declares(s, s.f, need) == e.id
	check(not MartyrDeclare.spotted(w, e) and offers.call(0.0), "seen out, but nobody has said so: it offers")
	var fact: Dictionary = {"kind": "sighting", "subject": [e.id], "source": s.o.id, "block": block, "day": 1, "phase": C.NIGHT, "how": "window",
		"text": "%s says they saw %s on %s on night 1." % [s.o.name, e.name, C.block_name(block)]}
	# Said to somebody else in private: still unknown to it.
	var Social = load("res://sim/social.gd")
	var item: Dictionary = {"kind": "sighting", "about": e.id, "block": block, "day": 1, "from": s.o.id, "key": "sighting:%s:1" % e.id}
	Social._deliver(w, s.o, s.gd, item, false, fact)
	check(not MartyrDeclare.spotted(w, e) and offers.call(0.0), "told to somebody else in private: it still offers")
	# Said to its face, and shown to it by the Demonologist. Each is undone after.
	var was: Array = [s.o.told_to.duplicate(), e.dialogue_memory.duplicate(true)]
	var reset: Callable = func() -> void:
		s.o.told_to = was[0].duplicate()
		e.dialogue_memory = was[1].duplicate(true)
	Social._deliver(w, s.o, e, item, false, fact)
	check(MartyrDeclare.spotted(w, e) and not offers.call(0.0), "told to its face: it doesn't offer")
	reset.call()
	load("res://sim/caught_out.gd").note_shown(w, e, fact)
	check(MartyrDeclare.spotted(w, e) and not offers.call(0.0), "shown the sighting: it doesn't offer")
	reset.call()
	check(not MartyrDeclare.spotted(w, e), "(setup) both undone")
	# It comes out after the vote, before the hanging.
	_rolls(w, THINKS)
	var held: bool = MartyrDeclare.holds_vote(w, e, s.f.id) == "bluff"
	Social.deliver_public_sighting(w, s.o, fact)
	check(held and MartyrDeclare.spotted(w, e) and _declares(s, s.f, need) == "", "said before the town after its vote: it lets the hanging go")
	check(not offers.call(0.0) and not offers.call(0.0), "nor does it offer after that")
	check(w.dlog.entries.any(func(x): return x["type"] == "think" and x["actor"] == e.id and str(x["data"].get("gate", "")) == "martyr_bluff_spotted"), "and its reason is logged")
	check(offers.call(1.0), "a careless one still does")

func _careless(s: Dictionary) -> void:
	var w = s.g.w
	var need: int = w.vote_threshold()
	var chance: float = float(Tuning.Roles.MARTYR.bluff_chance)
	Seeds.inject_claim(s.gd, "gravedigger")
	_rolls(w, {"martyr_bluff_thinks": 1.0, "martyr_bluff_intent": chance - 0.01, "martyr_bluff_gravedigger": 1.0})
	check(MartyrDeclare.holds_vote(w, s.e, s.o.id, "", 0) == "bluff" and _declares(s, s.o, need + 2) == s.e.id, "a careless one goes ahead whatever the vote, Gravedigger or not")
	_rolls(w, {"martyr_bluff_thinks": 1.0, "martyr_bluff_intent": chance + 0.01})
	check(MartyrDeclare.holds_vote(w, s.e, s.f.id, "", 0) == "" and _declares(s, s.f, need) == "", "and leaves a frame when its own roll says no")
	Seeds.inject_claim(s.gd, "", false, "back to having claimed nothing")
	# It thinks as often as evil checks its other lies.
	var ins: float = float(s.e.traits["insight"])
	var p: float = Tuning.Evil.FABRICATION_NOTICE_BASE + Tuning.Evil.FABRICATION_NOTICE_INSIGHT * ins
	var whens: Array = []
	for d in [p - 0.01, p + 0.01]:
		_rolls(w, {"martyr_bluff_thinks": d})
		MartyrDeclare.holds_vote(w, s.e, s.f.id)
		whens.append(str(w.evil_plan["martyr_intent"].values()[0]["when"]))
	check(whens == ["frame", ""], "whether it thinks goes by its Insight (%s)" % [whens])

func _gravedigger(s: Dictionary) -> void:
	var w = s.g.w
	var e = s.e
	var conf: float = float(e.traits["confidence"])
	e.traits["confidence"] = float(Tuning.Roles.MARTYR.average_confidence)
	check(is_equal_approx(MartyrDeclare.gravedigger_chance(e), 0.2), "one of average Confidence risks a claimed Gravedigger 1 time in 5")
	e.traits["confidence"] = 0.1
	var low: float = MartyrDeclare.gravedigger_chance(e)
	e.traits["confidence"] = 0.9
	var high: float = MartyrDeclare.gravedigger_chance(e)
	check(low >= 0.0 and low < 0.03 and high > 0.3 and high < 0.35, "from hardly ever to about 1 in 3, by its Confidence (%.2f to %.2f)" % [low, high])
	e.traits["confidence"] = conf
	var p: float = MartyrDeclare.gravedigger_chance(e)
	var plan: Callable = func(target: String, draw: float) -> String:
		_rolls(w, {"martyr_bluff_thinks": 0.0, "martyr_bluff_gravedigger": draw})
		return MartyrDeclare.holds_vote(w, e, target)
	check(plan.call(s.f.id, 1.0) == "bluff", "an unclaimed Gravedigger doesn't stop it")
	Seeds.inject_claim(s.gd, "gravedigger")
	check(plan.call(s.f.id, p + 0.01) == "" and plan.call(s.o.id, p + 0.01) == "", "a claimed one does, for a frame or a close vote")
	check(plan.call(s.f.id, p - 0.01) == "bluff" and plan.call(s.o.id, p - 0.01) == "bluff", "unless its roll goes its way")
	check(plan.call(s.gd.id, 1.0) == "bluff", "the Gravedigger's own hanging leaves nobody to read it")
	Seeds.inject_claim(s.gd, "", false, "back to having claimed nothing")
	var mates: Array = w.evil_team().filter(func(x): return x != e)
	Seeds.inject_claim(mates[0], "gravedigger")
	check(plan.call(s.f.id, 1.0) == "bluff", "nor does a teammate's claim to the gift")
	Seeds.inject_claim(mates[0], "", false)

func _hands(s: Dictionary) -> void:
	var w = s.g.w
	var need: int = w.vote_threshold()
	var hold: Callable = func(target, yes: int) -> bool:
		_rolls(w, THINKS)
		return MartyrDeclare.holds_vote(w, s.e, target.id, "", yes) == "bluff"
	check(hold.call(s.o, need + 1) and not hold.call(s.o, need + 2), "waiting for a close vote, it lets go once too many hands are up")
	check(hold.call(s.f, need + 2), "for a frame it doesn't")
	# The seats after its own, once the hand has passed: with none left to come, too few up is a hanging that fails.
	var after: Callable = func(target) -> int:
		var o: Array = w.vote_order(target.id)
		return o.slice(o.find(s.e.id) + 1).filter(func(id): return id != "player" and id != target.id).size()
	var least: int = need - after.call(s.f)
	check(hold.call(s.f, maxi(0, least)) and (least <= 0 or not hold.call(s.f, least - 1)), "it doesn't hold back when they can't be hanged without its yes (%d still to vote)" % after.call(s.f))
	# At the vote itself, the player's hand counts.
	_rolls(w, THINKS)
	var said: Array = []
	for up in [need, need + 1]:
		_rolls(w, THINKS)
		var from: int = w.dlog.entries.size()
		Mind.vote(w, s.e, s.o.id, "", true, "", up)
		said.append(w.dlog.entries.slice(from).any(func(x): return x["data"].get("martyr_holds", "") == "bluff"))
	check(said == [true, false], "the player's yes is one of the hands it counts (%s)" % [said])

func _routes(s: Dictionary) -> void:
	var w = s.g.w
	check(MartyrDeclare.may_bluff(w, "martyr") and MartyrDeclare.may_bluff(w, "clerk"), "the Martyr is open to evil when it's in its pool")
	# A deal with a real Martyr, so it isn't in evil's pool.
	var d: Dictionary = Seeds.search_deal(func(g):
		var ms: Array = g.w.living_good().filter(func(x): return x.role == "martyr")
		var l = g.w.minion()
		if ms.is_empty() or l == null or l.role == "scion":
			return {}
		var os: Array = g.w.living_good().filter(func(x): return x.role in ["clerk", "seer", "dowser", "veteran", "warden", "archivist"])
		return {} if os.is_empty() else {"m": ms[0], "l": l, "o": os[0]}, 10, Seeds.SEEDS_FROM + 15, 100)
	check(not d.is_empty(), "a deal with a real Martyr and a Minion")
	if d.is_empty():
		return
	var v = d.g.w
	# A Minion that is looking to double-claim.
	v.decision_draw_override = func(_d, _p, _who, topic, _target, _event, draw, _n): return 0.0 if topic == "minion_double_claim_intent" else draw
	check(not ("martyr" in v.bluffs) and not MartyrDeclare.may_bluff(v, "martyr"), "a real Martyr's gift is never in evil's pool")
	Seeds.inject_claim(d.m, "martyr")
	v.day = 2
	check(not TakeBack._fits(v, d.l, "martyr"), "caught out, it won't fall back on the Martyr")
	check(not MindMeeting.choose_double_claim(v, d.l, d.m, "martyr"), "nor double-claim it")
	Seeds.inject_claim(d.o, d.o.role)
	check(MindMeeting.choose_double_claim(v, d.l, d.o, d.o.role), "though the same Minion would another gift")
